USE db_badminton_mgr;

DROP PROCEDURE IF EXISTS proc_timeout_bills;
DROP PROCEDURE IF EXISTS proc_timeout_recharges;
DROP PROCEDURE IF EXISTS proc_timeout_warn;
DROP PROCEDURE IF EXISTS proc_buy_level;
DROP PROCEDURE IF EXISTS proc_confirm_complete;
DROP VIEW IF EXISTS v_admin_alert;
DROP EVENT IF EXISTS ev_bill_timeout;
DROP EVENT IF EXISTS ev_recharge_timeout;
DROP EVENT IF EXISTS ev_timeout_warn;
DROP EVENT IF EXISTS ev_daily_level;

DELIMITER $$

CREATE PROCEDURE proc_timeout_bills(
	IN  p_minutes INT,
	OUT p_cnt     INT,
	OUT p_code    INT,
	OUT p_msg     VARCHAR(128))
BEGIN
	DECLARE v_min INT;
	DECLARE v_row INT DEFAULT 0;

	SET v_min = IFNULL(p_minutes,
	              (SELECT CAST(sconfig_value AS SIGNED) FROM systemconfig
	                WHERE sconfig_key = 'bill_timeout_min'));
	SET v_min = IFNULL(v_min, 30);

	SET p_cnt = 0, p_code = 0, p_msg = '';

	START TRANSACTION;

	UPDATE bill b
	JOIN reservation r ON r.res_id = b.res_id
	SET b.bill_status = 'canceled'
	WHERE b.bill_status = 'await'
	  AND r.res_status = 'await'
	  AND r.res_generate_time < NOW() - INTERVAL v_min MINUTE;

	SET v_row = ROW_COUNT();

	UPDATE reservation r
	JOIN bill b ON b.res_id = r.res_id
	SET r.res_status = 'canceled'
	WHERE r.res_status = 'await'
	  AND b.bill_status = 'canceled';

	COMMIT;

	SET p_cnt = v_row;
	SET p_code = 200;
	SET p_msg = CONCAT('canceled ', v_row, ' bills');
END$$

CREATE PROCEDURE proc_timeout_recharges(
	IN  p_minutes INT,
	OUT p_cnt     INT,
	OUT p_code    INT,
	OUT p_msg     VARCHAR(128))
BEGIN
	DECLARE v_min INT;

	SET v_min = IFNULL(p_minutes,
	              (SELECT CAST(sconfig_value AS SIGNED) FROM systemconfig
	                WHERE sconfig_key = 'recharge_timeout_min'));
	SET v_min = IFNULL(v_min, 30);

	UPDATE recharge
	SET recharge_status = 'canceled'
	WHERE recharge_status = 'await'
	  AND recharge_time < NOW() - INTERVAL v_min MINUTE;

	SET p_cnt = ROW_COUNT();
	SET p_code = 200;
	SET p_msg = CONCAT('canceled ', p_cnt, ' recharges');
END$$

CREATE PROCEDURE proc_timeout_warn(OUT p_cnt INT, OUT p_code INT, OUT p_msg VARCHAR(128))
BEGIN
	DECLARE v_min  INT;
	DECLARE v_lead INT;

	SET v_min = IFNULL((SELECT CAST(sconfig_value AS SIGNED) FROM systemconfig
	                     WHERE sconfig_key = 'bill_timeout_min'), 30);
	SET v_lead = IFNULL((SELECT CAST(sconfig_value AS SIGNED) FROM systemconfig
	                      WHERE sconfig_key = 'bill_warn_lead_min'), 10);

	INSERT IGNORE INTO bill_alert(bill_id, alert_msg)
	SELECT b.bill_id,
	       CONCAT('待支付账单已等待 ', TIMESTAMPDIFF(MINUTE, r.res_generate_time, NOW()), ' 分钟')
	  FROM bill b
	  JOIN reservation r ON r.res_id = b.res_id
	 WHERE b.bill_status = 'await'
	   AND r.res_status = 'await'
	   AND r.res_generate_time < NOW() - INTERVAL (v_min - v_lead) MINUTE
	   AND r.res_generate_time >= NOW() - INTERVAL v_min MINUTE;

	INSERT IGNORE INTO recharge_alert(recharge_id, alert_msg)
	SELECT rc.recharge_id,
	       CONCAT('待支付充值单已等待 ', TIMESTAMPDIFF(MINUTE, rc.recharge_time, NOW()), ' 分钟')
	  FROM recharge rc
	 WHERE rc.recharge_status = 'await'
	   AND rc.recharge_time < NOW() - INTERVAL (v_min - v_lead) MINUTE
	   AND rc.recharge_time >= NOW() - INTERVAL v_min MINUTE;

	INSERT IGNORE INTO resv_alert(res_id, alert_msg)
	SELECT r.res_id,
	       CONCAT('预约已结束 ', TIMESTAMPDIFF(MINUTE, ADDTIME(r.res_time, r.res_duration), NOW()), ' 分钟，待确认离场')
	  FROM reservation r
	 WHERE r.res_status = 'reserved'
	   AND ADDTIME(r.res_time, r.res_duration) < NOW();

	SET p_cnt = (SELECT (SELECT COUNT(*) FROM bill_alert     WHERE created_at >= NOW() - INTERVAL 5 MINUTE)
	                  + (SELECT COUNT(*) FROM recharge_alert WHERE created_at >= NOW() - INTERVAL 5 MINUTE)
	                  + (SELECT COUNT(*) FROM resv_alert     WHERE created_at >= NOW() - INTERVAL 5 MINUTE));
	SET p_code = 200;
	SET p_msg = CONCAT('alerts in window: ', p_cnt);
END$$

CREATE PROCEDURE proc_confirm_complete(
	IN  p_res_id VARCHAR(64),
	OUT p_code   INT,
	OUT p_msg    VARCHAR(128))
BEGIN
	DECLARE v_status VARCHAR(16);
	DECLARE v_end    DATETIME;

	SET p_code = 0, p_msg = '';

	SELECT res_status, ADDTIME(res_time, res_duration)
	  INTO v_status, v_end
	  FROM reservation
	 WHERE res_id = p_res_id;

	IF v_status IS NULL THEN
		SET p_code = 404, p_msg = 'reservation not found';
	ELSEIF v_status = 'completed' THEN
		SET p_code = 200, p_msg = 'already completed';
	ELSEIF v_status <> 'reserved' THEN
		SET p_code = 409, p_msg = CONCAT('illegal state: ', v_status);
	ELSEIF v_end > NOW() THEN
		SET p_code = 409, p_msg = 'not ended yet';
	ELSE
		UPDATE reservation SET res_status = 'completed' WHERE res_id = p_res_id;
		UPDATE bill SET bill_status = 'completed'
		 WHERE res_id = p_res_id AND bill_status = 'paid';
		UPDATE resv_alert SET handled = 1 WHERE res_id = p_res_id;

		SET p_code = 200, p_msg = 'completed';
	END IF;
END$$

CREATE PROCEDURE proc_buy_level(
	IN  p_gid   INT,
	IN  p_lv_id VARCHAR(64),
	OUT p_code  INT,
	OUT p_msg   VARCHAR(128))
BEGIN
	DECLARE v_type  VARCHAR(16);
	DECLARE v_order INT;
	DECLARE v_row   INT DEFAULT 0;

	SET p_code = 0, p_msg = '';

	SELECT lv_type, lv_order INTO v_type, v_order
	  FROM guestlevel WHERE lv_id = p_lv_id;

	IF v_type IS NULL THEN
		SET p_code = 404, p_msg = 'level not found';
	ELSEIF v_type <> 'buyout' THEN
		SET p_code = 409, p_msg = 'not a buyout level';
	ELSE
		UPDATE guest
		SET lv_id = p_lv_id, g_lv_floor = v_order
		WHERE g_id = p_gid;

		SET v_row = ROW_COUNT();

		IF v_row = 0 THEN
			SET p_code = 404, p_msg = 'guest not found';
		ELSE
			SET p_code = 200, p_msg = CONCAT('bought ', p_lv_id);
		END IF;
	END IF;
END$$

CREATE VIEW v_admin_alert
AS
	SELECT 'bill_timeout' AS alert_type, alert_id, bill_id AS ref_id, alert_msg, created_at, handled
	  FROM bill_alert WHERE handled = 0
	UNION ALL
	SELECT 'recharge_timeout', alert_id, recharge_id, alert_msg, created_at, handled
	  FROM recharge_alert WHERE handled = 0
	UNION ALL
	SELECT 'reservation_end', alert_id, res_id, alert_msg, created_at, handled
	  FROM resv_alert WHERE handled = 0$$

CREATE EVENT ev_bill_timeout
ON SCHEDULE EVERY 5 MINUTE
STARTS CURRENT_TIMESTAMP
DO
BEGIN
	DECLARE v_cnt  INT DEFAULT 0;
	DECLARE v_code INT DEFAULT 0;
	DECLARE v_msg  VARCHAR(128);
	CALL proc_timeout_bills(NULL, v_cnt, v_code, v_msg);
END$$

CREATE EVENT ev_recharge_timeout
ON SCHEDULE EVERY 10 MINUTE
STARTS CURRENT_TIMESTAMP
DO
BEGIN
	DECLARE v_cnt  INT DEFAULT 0;
	DECLARE v_code INT DEFAULT 0;
	DECLARE v_msg  VARCHAR(128);
	CALL proc_timeout_recharges(NULL, v_cnt, v_code, v_msg);
END$$

CREATE EVENT ev_timeout_warn
ON SCHEDULE EVERY 5 MINUTE
STARTS CURRENT_TIMESTAMP
DO
BEGIN
	DECLARE v_cnt  INT DEFAULT 0;
	DECLARE v_code INT DEFAULT 0;
	DECLARE v_msg  VARCHAR(128);
	CALL proc_timeout_warn(v_cnt, v_code, v_msg);
END$$

CREATE EVENT ev_daily_level
ON SCHEDULE EVERY 1 DAY
STARTS CURRENT_DATE + INTERVAL 1 DAY + INTERVAL 3 HOUR
DO
BEGIN
	DECLARE v_cnt  INT DEFAULT 0;
	DECLARE v_code INT DEFAULT 0;
	DECLARE v_msg  VARCHAR(128);
	CALL proc_recalc_all_levels(v_cnt, v_code, v_msg);
END$$

DELIMITER ;
