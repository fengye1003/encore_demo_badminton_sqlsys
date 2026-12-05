USE db_badminton_mgr;

DROP TRIGGER IF EXISTS trg_recharge_au_paid;
DROP TRIGGER IF EXISTS trg_recharge_bu_status;
DROP TRIGGER IF EXISTS trg_guest_bu_logout;
DROP TRIGGER IF EXISTS trg_res_bi_balance;
DROP TRIGGER IF EXISTS trg_res_bi_conflict;
DROP TRIGGER IF EXISTS trg_dis_au_refund;
DROP TRIGGER IF EXISTS trg_apply_dis_ai_refund;
DROP TRIGGER IF EXISTS trg_apply_dis_au_refund;
DROP TRIGGER IF EXISTS trg_auto_accu_guest_rec;
DROP TRIGGER IF EXISTS trg_auto_update_lv;
DROP TRIGGER IF EXISTS trg_sync_reserve_status;

DELIMITER $$

CREATE TRIGGER trg_recharge_au_paid
AFTER UPDATE ON recharge
FOR EACH ROW
BEGIN
	IF NEW.recharge_status = 'paid' AND OLD.recharge_status <> 'paid' THEN
		UPDATE guest
		SET g_balance = g_balance + NEW.recharge_credit
		WHERE g_id = NEW.g_id;
	ELSEIF NEW.recharge_status = 'refunded' AND OLD.recharge_status <> 'refunded' THEN
		UPDATE guest
		SET g_balance = g_balance - NEW.recharge_credit
		WHERE g_id = NEW.g_id;
	END IF;
END$$

CREATE TRIGGER trg_recharge_bu_status
BEFORE UPDATE ON recharge
FOR EACH ROW
BEGIN
	IF NEW.recharge_status <> OLD.recharge_status THEN
		IF NOT (   (OLD.recharge_status = 'await'     AND NEW.recharge_status = 'paid')
		        OR (OLD.recharge_status = 'paid'      AND NEW.recharge_status = 'to_refund')
		        OR (OLD.recharge_status = 'to_refund' AND NEW.recharge_status = 'refunded')
		        OR (OLD.recharge_status = 'await'     AND NEW.recharge_status = 'canceled') ) THEN
			SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'illegal recharge status transition';
		END IF;
	END IF;
END$$

CREATE TRIGGER trg_guest_bu_logout
BEFORE UPDATE ON guest
FOR EACH ROW
BEGIN
	IF (NEW.g_pswd_hash <> OLD.g_pswd_hash)
	   OR (NEW.g_tel <> OLD.g_tel)
	   OR (NEW.g_status = 'suspend' AND OLD.g_status <> 'suspend')
	THEN
		SET NEW.g_api_token = NULL;
	END IF;
END$$

CREATE TRIGGER trg_res_bi_balance
BEFORE INSERT ON reservation
FOR EACH ROW
BEGIN
	DECLARE v_bal DECIMAL(12,2);
	SELECT g_balance INTO v_bal FROM guest WHERE g_id = NEW.g_id;
	IF v_bal IS NULL THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'guest not found';
	ELSEIF v_bal < 0 THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'negative balance, reservation denied';
	END IF;
END$$

CREATE TRIGGER trg_res_bi_conflict
BEFORE INSERT ON reservation
FOR EACH ROW
BEGIN
	IF private_func_is_conflict(NEW.court_id, NEW.res_time, NEW.res_duration) = 1 THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'slot already booked';
	END IF;
END$$

CREATE TRIGGER trg_auto_accu_guest_rec
AFTER UPDATE ON bill
FOR EACH ROW
BEGIN
	IF NEW.bill_status = 'paid' AND OLD.bill_status = 'await' THEN
		UPDATE guest g
		JOIN reservation r ON r.g_id = g.g_id
		SET g.g_total_res  = g.g_total_res + 1,
		    g.g_total_cost = g.g_total_cost + NEW.bill_paid
		WHERE r.res_id = NEW.res_id;
	END IF;

	IF NEW.bill_status = 'refunded' AND OLD.bill_status <> 'refunded' AND NEW.bill_admin_cancel = 0 THEN
		UPDATE guest g
		JOIN reservation r ON r.g_id = g.g_id
		SET g.g_refund_res  = g.g_refund_res + 1,
		    g.g_total_cost  = g.g_total_cost - NEW.bill_refund_amt
		WHERE r.res_id = NEW.res_id;
	END IF;
END$$

CREATE TRIGGER trg_auto_update_lv
AFTER UPDATE ON bill
FOR EACH ROW
BEGIN
	DECLARE v_gid    INT;
	DECLARE v_cost   DECIMAL(10,2);
	DECLARE v_total  INT;
	DECLARE v_refund INT;
	DECLARE v_ratio  DECIMAL(4,2);
	DECLARE v_old_lv VARCHAR(64);
	DECLARE v_new_lv VARCHAR(64);
	DECLARE v_down   VARCHAR(16);
	DECLARE v_delay  VARCHAR(16);
	DECLARE v_oldord INT;
	DECLARE v_neword INT;
	DECLARE v_floor  INT;

	IF (NEW.bill_status = 'paid'     AND OLD.bill_status = 'await')
	OR (NEW.bill_status = 'refunded' AND OLD.bill_status <> 'refunded') THEN

		SELECT g.g_id, g.g_total_cost, g.g_total_res, g.g_refund_res, g.lv_id, g.g_lv_floor
		  INTO v_gid, v_cost, v_total, v_refund, v_old_lv, v_floor
		  FROM guest g
		  JOIN reservation r ON r.g_id = g.g_id
		 WHERE r.res_id = NEW.res_id;

		SET v_ratio = IF(v_total = 0, 1.00, ROUND((v_total - v_refund) / v_total, 2));

		SELECT lv_id INTO v_new_lv
		  FROM guestlevel
		 WHERE lv_type = 'auto'
		   AND lv_min_cost <= v_cost
		   AND lv_min_ratio <= v_ratio
		 ORDER BY lv_order DESC
		 LIMIT 1;

		IF v_floor > 0 THEN
			IF v_new_lv IS NULL
			OR (SELECT lv_order FROM guestlevel WHERE lv_id = v_new_lv) < v_floor THEN
				SET v_new_lv = (SELECT lv_id FROM guestlevel WHERE lv_order = v_floor);
			END IF;
		END IF;

		SET v_down = COALESCE((SELECT sconfig_value FROM systemconfig
		                        WHERE sconfig_key = 'enable_level_down'), 'true');
		SET v_delay = COALESCE((SELECT sconfig_value FROM systemconfig
		                         WHERE sconfig_key = 'delay_leveldown'), 'false');

		IF v_new_lv IS NOT NULL AND v_new_lv <> v_old_lv THEN
			SELECT lv_order INTO v_oldord FROM guestlevel WHERE lv_id = v_old_lv;
			SELECT lv_order INTO v_neword FROM guestlevel WHERE lv_id = v_new_lv;
			IF v_neword > v_oldord THEN
				UPDATE guest SET lv_id = v_new_lv WHERE g_id = v_gid;
			ELSEIF v_down = 'true' AND v_delay <> 'true' THEN
				UPDATE guest SET lv_id = v_new_lv WHERE g_id = v_gid;
			END IF;
		END IF;
	END IF;
END$$

CREATE TRIGGER trg_sync_reserve_status
AFTER UPDATE ON bill
FOR EACH ROW
BEGIN
	IF NEW.bill_status = 'paid' AND OLD.bill_status = 'await' THEN
		UPDATE reservation
		SET res_status = 'reserved'
		WHERE res_id = NEW.res_id AND res_status = 'await';
	END IF;
END$$

CREATE TRIGGER trg_dis_au_refund  -- review requested
AFTER UPDATE ON disablerule
FOR EACH ROW
BEGIN
	DECLARE v_cnt INT DEFAULT 0;
	DECLARE v_c   INT DEFAULT 0;
	DECLARE v_m   VARCHAR(128);
	CALL proc_refund_after_dis_change(NEW.dis_rule_id, v_cnt, v_c, v_m);
END$$

CREATE TRIGGER trg_apply_dis_ai_refund  -- review requested
AFTER INSERT ON apply_disablerule
FOR EACH ROW
BEGIN
	DECLARE v_cnt INT DEFAULT 0;
	DECLARE v_c   INT DEFAULT 0;
	DECLARE v_m   VARCHAR(128);
	CALL proc_refund_after_dis_change(NEW.dis_rule_id, v_cnt, v_c, v_m);
END$$

CREATE TRIGGER trg_apply_dis_au_refund  -- review requested
AFTER UPDATE ON apply_disablerule
FOR EACH ROW
BEGIN
	DECLARE v_cnt INT DEFAULT 0;
	DECLARE v_c   INT DEFAULT 0;
	DECLARE v_m   VARCHAR(128);
	CALL proc_refund_after_dis_change(NEW.dis_rule_id, v_cnt, v_c, v_m);
	IF OLD.dis_rule_id <> NEW.dis_rule_id THEN
		CALL proc_refund_after_dis_change(OLD.dis_rule_id, v_cnt, v_c, v_m);
	END IF;
END$$
DELIMITER ;
