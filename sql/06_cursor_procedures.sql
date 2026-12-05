USE db_badminton_mgr;

DROP PROCEDURE IF EXISTS proc_recalc_all_levels;
DROP PROCEDURE IF EXISTS proc_cancel_reservation;
DROP PROCEDURE IF EXISTS proc_refund_after_dis_change;

DELIMITER $$

CREATE PROCEDURE proc_recalc_all_levels(
	OUT p_cnt  INT,
	OUT p_code INT,
	OUT p_msg  VARCHAR(128))
BEGIN
	DECLARE v_done   TINYINT DEFAULT 0;
	DECLARE v_gid    INT;
	DECLARE v_lvid   VARCHAR(64);
	DECLARE v_ttres  INT;
	DECLARE v_ttcost DECIMAL(12,2);
	DECLARE v_rfres  INT;
	DECLARE v_floor  INT;
	DECLARE v_ratio  DECIMAL(4,2);
	DECLARE v_newlv  VARCHAR(64);
	DECLARE v_oldord INT;
	DECLARE v_neword INT;
	DECLARE v_down   VARCHAR(16);

	DECLARE cur CURSOR FOR
		SELECT g.g_id, g.lv_id, g.g_total_res, g.g_total_cost, g.g_refund_res, g.g_lv_floor
		FROM guest g
		JOIN guestlevel l ON l.lv_id = g.lv_id
		WHERE g.g_status = 'normal';

	DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

	SET p_cnt = 0, p_code = 0, p_msg = '';

	SET v_down = COALESCE((SELECT sconfig_value FROM systemconfig
	                        WHERE sconfig_key = 'enable_level_down'), 'true');

	OPEN cur;

	WHILE v_done <> 1 DO
		FETCH cur INTO v_gid, v_lvid, v_ttres, v_ttcost, v_rfres, v_floor;

		IF v_done <> 1 THEN
			SET v_ratio = IF(v_ttres = 0, 1.00, ROUND((v_ttres - v_rfres) / v_ttres, 2));

			SET v_newlv = (SELECT lv_id
			                 FROM guestlevel
			                WHERE lv_type = 'auto'
			                  AND lv_min_cost  <= v_ttcost
			                  AND lv_min_ratio <= v_ratio
			                ORDER BY lv_order DESC
			                LIMIT 1);

			IF v_floor > 0 AND (v_newlv IS NULL
			   OR (SELECT lv_order FROM guestlevel WHERE lv_id = v_newlv) < v_floor) THEN
				SET v_newlv = (SELECT lv_id FROM guestlevel WHERE lv_order = v_floor);
			END IF;

			IF v_newlv IS NOT NULL AND v_newlv <> v_lvid THEN
				SELECT lv_order INTO v_oldord FROM guestlevel WHERE lv_id = v_lvid;
				SELECT lv_order INTO v_neword FROM guestlevel WHERE lv_id = v_newlv;

				IF v_neword > v_oldord THEN
					UPDATE guest SET lv_id = v_newlv WHERE g_id = v_gid;
				ELSEIF v_down = 'true' THEN
					UPDATE guest SET lv_id = v_newlv WHERE g_id = v_gid;
				END IF;
			END IF;

			SET p_cnt = p_cnt + 1;
		END IF;
	END WHILE;

	CLOSE cur;

	SET p_code = 200;
	SET p_msg = CONCAT('recalc ', p_cnt, ' guests');
END$$

CREATE PROCEDURE proc_cancel_reservation(  -- review requested
	IN  p_res_id VARCHAR(64),
	IN  p_admin  TINYINT,
	OUT p_code   INT,
	OUT p_msg    VARCHAR(128))
BEGIN
	DECLARE v_gid     INT;
	DECLARE v_rstatus VARCHAR(16);
	DECLARE v_start   DATETIME;
	DECLARE v_bill    VARCHAR(64);
	DECLARE v_bstatus VARCHAR(16);
	DECLARE v_paid    DECIMAL(10,2);
	DECLARE v_hours   INT;
	DECLARE v_ratio   DECIMAL(10,2) DEFAULT 0.00;
	DECLARE v_amt     DECIMAL(10,2) DEFAULT 0.00;
	DECLARE v_rule    VARCHAR(64);
	DECLARE v_full    VARCHAR(16);
	DECLARE v_note    VARCHAR(128) DEFAULT NULL;

	SET p_code = 0, p_msg = '';

	SELECT r.g_id, r.res_status, r.res_time
	  INTO v_gid, v_rstatus, v_start
	  FROM reservation r
	 WHERE r.res_id = p_res_id;

	IF v_gid IS NULL THEN
		SET p_code = 404, p_msg = 'reservation not found';

	ELSEIF v_rstatus NOT IN ('await','reserved') THEN
		SET p_code = 409, p_msg = CONCAT('illegal state: ', v_rstatus);

	ELSE
		SELECT bill_id, bill_status, bill_paid
		  INTO v_bill, v_bstatus, v_paid
		  FROM bill WHERE res_id = p_res_id LIMIT 1;

		IF v_bstatus = 'paid' THEN
			SET v_hours = TIMESTAMPDIFF(HOUR, NOW(), v_start);

			SELECT rf_rule_id, rf_rule_ratio
			  INTO v_rule, v_ratio
			  FROM refundrule
			 WHERE rf_rule_hour <= v_hours
			 ORDER BY rf_rule_hour DESC
			 LIMIT 1;

			SET v_ratio = IFNULL(v_ratio, 0.00);

			-- 管理员退款默认全额：开关打开且由管理员发起时，忽略阶梯档位
			SET v_full = COALESCE((SELECT sconfig_value FROM systemconfig
			                        WHERE sconfig_key = 'admin_refund_full'), 'true');
			IF COALESCE(p_admin, 0) = 1 AND v_full = 'true' THEN
				SET v_ratio = 1.00;
				SET v_rule  = NULL;
				SET v_note  = 'admin full refund';
			END IF;
			SET v_amt   = ROUND(v_paid * v_ratio, 2);

			UPDATE bill
			   SET bill_status       = 'refunded',
			       bill_refund_p     = v_ratio,
			       bill_refund_amt   = v_amt,
			       bill_refund_t     = NOW(),
			       rf_rule_id        = v_rule,
			       bill_msg          = COALESCE(v_note, bill_msg),
			       bill_admin_cancel = IF(COALESCE(p_admin, 0) = 1, 1, bill_admin_cancel)
			 WHERE bill_id = v_bill;

			UPDATE guest SET g_balance = g_balance + v_amt WHERE g_id = v_gid;

		ELSE
			UPDATE bill
			   SET bill_status       = 'canceled',
			       bill_admin_cancel = IF(COALESCE(p_admin, 0) = 1, 1, bill_admin_cancel)
			 WHERE bill_id = v_bill AND bill_status = 'await';
		END IF;

		UPDATE reservation
		   SET res_status = 'canceled'
		 WHERE res_id = p_res_id;

		SET p_code = 200;
		SET p_msg  = CONCAT('canceled, ratio=', v_ratio, ', refund=', v_amt);
	END IF;
END$$

CREATE PROCEDURE proc_refund_after_dis_change(  -- review requested
	IN  p_rule_id VARCHAR(64),
	OUT p_cnt     INT,
	OUT p_code    INT,
	OUT p_msg     VARCHAR(128))
BEGIN
	DECLARE v_done   INT DEFAULT 0;
	DECLARE v_res    VARCHAR(64);
	DECLARE v_court  VARCHAR(64);
	DECLARE v_time   DATETIME;
	DECLARE v_dur    TIME;
	DECLARE v_rc     INT DEFAULT 0;
	DECLARE v_rm     VARCHAR(128);

	DECLARE cur CURSOR FOR
		SELECT r.res_id, r.court_id, r.res_time, r.res_duration
		  FROM reservation r
		  JOIN apply_disablerule ad ON ad.court_id = r.court_id
		 WHERE ad.dis_rule_id = p_rule_id
		   AND r.res_status IN ('await','reserved');

	DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

	SET p_cnt = 0, p_code = 0, p_msg = '';

	OPEN cur;

	WHILE v_done <> 1 DO
		FETCH cur INTO v_res, v_court, v_time, v_dur;

		IF v_done <> 1 THEN
			IF private_func_is_disabled_dur(v_court, v_time, v_dur) = 1 THEN
				SET v_rc = 0;
				CALL proc_cancel_reservation(v_res, 1, v_rc, v_rm);
				IF v_rc = 200 THEN
					SET p_cnt = p_cnt + 1;
				END IF;
			END IF;
		END IF;
	END WHILE;

	CLOSE cur;

	SET p_code = 200;
	SET p_msg  = CONCAT('affected ', p_cnt);
END$$

DELIMITER ;
