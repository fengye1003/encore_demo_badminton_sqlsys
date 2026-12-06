USE db_badminton_mgr;

DROP PROCEDURE IF EXISTS proc_register;
DROP PROCEDURE IF EXISTS proc_login;
DROP PROCEDURE IF EXISTS proc_update_profile;
DROP PROCEDURE IF EXISTS proc_set_sms_token;
DROP PROCEDURE IF EXISTS proc_validate_sms_token;
DROP PROCEDURE IF EXISTS proc_tel_change;
DROP PROCEDURE IF EXISTS proc_get_tel_by_token;
DROP PROCEDURE IF EXISTS proc_sms_login;
DROP PROCEDURE IF EXISTS proc_set_user_status;
DROP PROCEDURE IF EXISTS proc_recharge;
DROP PROCEDURE IF EXISTS proc_pay_recharge;
DROP PROCEDURE IF EXISTS proc_mark_recharge_status;
DROP PROCEDURE IF EXISTS proc_create_reservation;
DROP PROCEDURE IF EXISTS proc_quote_price;
DROP PROCEDURE IF EXISTS proc_pay_bill;

DELIMITER $$

DROP PROCEDURE IF EXISTS proc_timeout_bills;
DROP PROCEDURE IF EXISTS proc_timeout_recharges;
DROP PROCEDURE IF EXISTS proc_timeout_warn;
DROP PROCEDURE IF EXISTS proc_buy_level;
DROP PROCEDURE IF EXISTS proc_confirm_complete;
DROP PROCEDURE IF EXISTS proc_confirm_refund;

CREATE PROCEDURE proc_register(
    IN  p_name   VARCHAR(256),
    IN  p_tel    VARCHAR(32),
    IN  p_hash   VARCHAR(256),
    OUT p_code   INT,
    OUT p_msg    VARCHAR(128))
BEGIN
    DECLARE v_enable VARCHAR(256);
    DECLARE v_cnt    INT DEFAULT 0;
    DECLARE v_gid    INT;
		DECLARE v_default_lv VARCHAR(64);
		DECLARE v_lv_configued TINYINT(1);

    -- 电话重复：并发下由 uk_guest_tel 兜底
    DECLARE EXIT HANDLER FOR 1062
    BEGIN
        ROLLBACK;
        SET p_code = 409, p_msg = 'tel already registered';
    END;

    -- 其他异常统一兜底，避免事务悬空
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_code = 500, p_msg = 'internal error';
    END;

    SET p_code = 0, p_msg = '';

    -- 配置缺失视为关闭（fail-closed）
    SET v_enable = COALESCE(
        (SELECT sconfig_value FROM systemconfig WHERE sconfig_key = 'enable_reg'), 'false');
				
		SET v_lv_configued = 0;
		SET v_default_lv = '_';
		IF EXISTS(
			SELECT * FROM guestlevel WHERE lv_min_cost = 0 AND lv_min_ratio = 0
		)
		THEN
			SET v_lv_configued = 1;
			SET v_default_lv = (SELECT lv_id FROM guestlevel WHERE lv_min_cost = 0 AND lv_min_ratio = 0
				ORDER BY lv_order ASC LIMIT 1);
		END IF;

    IF v_enable <> 'true' THEN
        SET p_code = 403, p_msg = 'register disabled';

    ELSEIF p_name IS NULL OR CHAR_LENGTH(TRIM(p_name)) = 0 THEN
        SET p_code = 400, p_msg = 'name required';

    ELSEIF p_tel IS NULL OR CHAR_LENGTH(TRIM(p_tel)) < 6 THEN
        SET p_code = 400, p_msg = 'invalid tel';

    ELSEIF p_hash IS NULL OR CHAR_LENGTH(TRIM(p_hash)) < 32 THEN
        SET p_code = 400, p_msg = 'invalid password hash';
				
		ELSEIF v_lv_configued = 0 THEN
				SET p_code = 500, p_msg = 'not configued default guest level';

    ELSE
        START TRANSACTION;

        SELECT COUNT(*) INTO v_cnt FROM guest WHERE g_tel = TRIM(p_tel);

        IF v_cnt > 0 THEN
            ROLLBACK;
            SET p_code = 409, p_msg = 'tel already registered';
        ELSE
						 
            -- 走最小信息视图写入；g_id 自增、lv_id 取默认值 'L1'
            INSERT INTO v_registerMinInfo (g_name, g_tel, g_pswd_hash, lv_id)
            VALUES (TRIM(p_name), TRIM(p_tel), p_hash, v_default_lv);

            SET v_gid = LAST_INSERT_ID();
            COMMIT;

            SET p_code = 201, p_msg = CONCAT('ok, g_id=', v_gid);
        END IF;
    END IF;
END$$

CREATE PROCEDURE proc_login(
	IN	p_tel				VARCHAR(32),
	IN	p_hash			VARCHAR(256),
	IN	p_rq_token	VARCHAR(64),
	OUT	p_code			INT,
	OUT	p_msg				VARCHAR(128))
BEGIN
	-- declare
	DECLARE tmp VARCHAR(32);
	DECLARE v_status ENUM('normal', 'suspend');
	-- codes
	
	DECLARE EXIT HANDLER FOR 1062
    BEGIN
        ROLLBACK;
        SET p_code = 409, p_msg = 'token already used';
    END;

    -- 其他异常统一兜底，避免事务悬空
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_code = 500, p_msg = 'internal error';
    END;
	
	SET p_code = 0, p_msg = '';
	
	IF p_tel IS NULL OR p_hash IS NULL OR p_rq_token IS NULL THEN
		SET p_code = 400;
		SET p_msg = 'tel, hash, rq_token required';
	ELSE
		SELECT g_tel INTO tmp
		FROM guest
		WHERE g_tel = p_tel AND g_pswd_hash = p_hash;
		IF tmp IS NULL THEN
			SET p_code = 403;
			SET p_msg = 'incorrect login information';
		ELSE
			START TRANSACTION;
			IF EXISTS(
				SELECT * FROM guest
				WHERE g_api_token = p_rq_token)
			THEN
				SET p_code = 409, p_msg = 'token already used';
				ROLLBACK;
			ELSE
				SELECT g_status INTO v_status 
				FROM guest WHERE g_tel = tmp;
				IF v_status <> 'normal'
				THEN
					SET p_code = 403, p_msg = 'account was suspended';
					ROLLBACK;
				ELSE
					UPDATE guest
					SET g_api_token = p_rq_token
					WHERE g_tel = tmp;
					SET p_code = 200;
					SET p_msg = 'ok';
					COMMIT;
				END IF;
			END IF;
		END IF;
	END IF;
	
END$$

CREATE PROCEDURE proc_update_profile(
	IN p_tel VARCHAR(32),
	IN p_name VARCHAR(256),
	IN p_hash VARCHAR(256),
	OUT p_code INT,
	OUT p_msg VARCHAR(128)
)
BEGIN

	-- declare
	DECLARE v_gid INT;
	DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_code = 500, p_msg = 'internal error';
    END;
	-- code
	SET p_code = 500;
	SET p_msg = 'internal error';
	
	
		IF p_tel IS NULL OR CHAR_LENGTH(TRIM(p_tel)) < 6 THEN
        SET p_code = 400, p_msg = 'invalid tel';

    ELSEIF p_name IS NOT NULL AND CHAR_LENGTH(TRIM(p_name)) = 0 THEN
        SET p_code = 400, p_msg = 'name cannot be empty';

    ELSEIF p_name IS NULL AND p_hash IS NULL THEN
        SET p_code = 400, p_msg = 'nothing to update';
		ELSE
        SELECT g_id INTO v_gid FROM guest WHERE g_tel = p_tel LIMIT 1;

        IF v_gid IS NULL THEN
            SET p_code = 404, p_msg = 'not found user';
        ELSE
            
            START TRANSACTION;

            UPDATE guest
               SET g_name      = COALESCE(TRIM(p_name), g_name),
                   g_pswd_hash = COALESCE(p_hash,      g_pswd_hash)
             WHERE g_id = v_gid;

            COMMIT;
            SET p_code = 200, p_msg = 'done';
        END IF;
    END IF;
	
END$$


CREATE PROCEDURE proc_set_sms_token(
	IN	p_tel				VARCHAR(32),
	IN	p_sms_token	VARCHAR(64),
	OUT	p_code			INT,
	OUT	p_msg				VARCHAR(128))
BEGIN
	-- declare
	DECLARE v_gid INT;
	DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_code = 500, p_msg = 'internal error';
    END;
	-- code
	SET p_code = 0, p_msg = '';
	SELECT g_id INTO v_gid
	FROM guest WHERE p_tel = g_tel;
	IF p_tel IS NULL THEN
		SET p_code = 400, p_msg = 'invalid tel';
	ELSEIF v_gid IS NULL THEN
		SET p_code = 404, p_msg = 'not found user';
	ELSEIF p_sms_token IS NULL THEN
		SET p_code = 400, p_msg = 'invalid code';
	ELSE
		START TRANSACTION;
			UPDATE guest
			SET g_sms_token = p_sms_token,
					g_sms_req_t = CURRENT_TIMESTAMP
			WHERE g_id = v_gid;
		COMMIT;
		SET p_code = 200, p_msg = 'success';
	END IF;
	
END$$

CREATE PROCEDURE proc_validate_sms_token(
	IN	p_tel				VARCHAR(32),
	IN	p_sms_token	VARCHAR(64),
	OUT	p_code			INT,
	OUT	p_msg				VARCHAR(128))
BEGIN
	-- declare
	DECLARE v_gid INT;
	DECLARE v_sms_token VARCHAR(64);
	DECLARE v_expireAt TIMESTAMP;
	DECLARE v_enable_expire VARCHAR(64);
	DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_code = 500, p_msg = 'internal error';
    END;
	-- code
	SET p_code = 0, p_msg = '';
	SELECT g_id, g_sms_token, g_sms_req_t
  INTO v_gid, v_sms_token, v_expireAt
  FROM guest WHERE g_tel = p_tel LIMIT 1;
	SET v_enable_expire = COALESCE((SELECT sconfig_value
	FROM systemconfig WHERE
			sconfig_key = 'enable_sms_code_expire'), 'true');
	SET v_expireAt = TIMESTAMPADD(
		SECOND,
		CAST((SELECT sconfig_value FROM systemconfig WHERE
			sconfig_key = 'sms_expire_after_sec') AS SIGNED),
		v_expireAt);
	IF p_tel IS NULL THEN
		SET p_code = 400, p_msg = 'invalid tel';
	ELSEIF v_gid IS NULL THEN
		SET p_code = 404, p_msg = 'not found user';
	ELSEIF v_sms_token IS NULL OR v_sms_token <> p_sms_token OR(
		v_expireAt < CURRENT_TIMESTAMP AND
		v_enable_expire = 'true') 
		THEN
			SET p_code = 403, p_msg = 'not correct';
	ELSE
		START TRANSACTION;
			UPDATE guest
			SET g_sms_token = NULL,
					g_sms_req_t = CURRENT_TIMESTAMP
			WHERE g_id = v_gid;
		COMMIT;
		SET p_code = 200, p_msg = 'pass';
	END IF;
	
END$$


CREATE PROCEDURE proc_sms_login(
	IN	p_tel				VARCHAR(32),
	IN	p_sms_token	VARCHAR(256),
	IN	p_rq_token	VARCHAR(64),
	OUT	p_code			INT,
	OUT	p_msg				VARCHAR(128))
BEGIN
	-- declare
	DECLARE tmp VARCHAR(32);
	DECLARE t_msg VARCHAR(128);
	DECLARE v_status ENUM('normal', 'suspend');
	-- codes
	
	DECLARE EXIT HANDLER FOR 1062
    BEGIN
        ROLLBACK;
        SET p_code = 409, p_msg = 'token already used';
    END;

    -- 其他异常统一兜底，避免事务悬空
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_code = 500, p_msg = 'internal error';
    END;
	
	SET p_code = 0, p_msg = '';
	
	IF p_tel IS NULL OR p_sms_token IS NULL OR p_rq_token IS NULL THEN
		SET p_code = 400;
		SET p_msg = 'tel, sms_token, rq_token required';
	ELSE
		CALL proc_validate_sms_token(p_tel, p_sms_token, tmp, t_msg);
		IF tmp <> '200' THEN
			SET p_code = 403;
			SET p_msg = 'incorrect login information';
		ELSE
			START TRANSACTION;
			IF EXISTS(
				SELECT * FROM guest
				WHERE g_api_token = p_rq_token)
			THEN
				SET p_code = 409, p_msg = 'token already used';
				ROLLBACK;
			ELSE
				SELECT g_status INTO v_status 
				FROM guest WHERE g_tel = p_tel;
				IF v_status <> 'normal'
				THEN
					SET p_code = 403, p_msg = 'account was suspended';
					ROLLBACK;
				ELSE
					UPDATE guest
					SET g_api_token = p_rq_token
					WHERE g_tel = p_tel;
					SET p_code = 200;
					SET p_msg = 'ok';
					COMMIT;
				END IF;
			END IF;
		END IF;
	END IF;
	
END$$

CREATE PROCEDURE proc_tel_change(
	IN	p_tel				VARCHAR(32),
	IN	p_new_tel		VARCHAR(32),
	OUT	p_code			INT,
	OUT	p_msg				VARCHAR(128))
BEGIN
	-- declare
	DECLARE v_gid INT;
	DECLARE v_enable_change VARCHAR(64);
	DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_code = 500, p_msg = 'internal error';
    END;
	-- code
	SET p_code = 0, p_msg = '';
	SELECT g_id INTO v_gid
	FROM guest
	WHERE p_tel = g_tel LIMIT 1;
	SET v_enable_change = COALESCE((SELECT sconfig_value
	FROM systemconfig
	WHERE sconfig_key = 'enable_tel_change'), 'true');
	IF p_tel IS NULL OR p_new_tel IS NULL THEN
		SET p_code = 400, p_msg = 'invalid tel';
	ELSEIF v_gid IS NULL THEN
		SET p_code = 404, p_msg = 'not found user';
	ELSEIF v_enable_change <> 'true' THEN
		SET p_code = 403, p_msg = 'tel change not allowed by server config';
	ELSEIF EXISTS (
		SELECT * FROM guest WHERE g_tel = p_new_tel)
	THEN
			SET p_code = 400, p_msg = 'duplicate tel';
	ELSE
		START TRANSACTION;
			UPDATE guest
			SET g_tel = p_new_tel
			WHERE g_tel = p_tel;
		COMMIT;
		SET p_code = 200, p_msg = 'ok';
	END IF;
END$$

CREATE PROCEDURE proc_get_tel_by_token(
	IN	p_token			VARCHAR(64),
	OUT	p_tel				VARCHAR(32),
	OUT	p_code			INT,
	OUT	p_msg				VARCHAR(128))
BEGIN
-- declare
	DECLARE v_gtel VARCHAR(32);
	DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_code = 500, p_msg = 'internal error';
    END;
	-- code
	SET p_code = 0, p_msg = '', p_tel = '_';
	SELECT g_tel INTO v_gtel
	FROM guest
	WHERE p_token = g_api_token LIMIT 1;
	IF v_gtel IS NULL THEN
		SET p_code = 401, p_msg = 'not valid';
	ELSE
		SET p_tel = v_gtel, p_code = 200, p_msg = 'ok';
	END IF;
END$$

CREATE PROCEDURE proc_set_user_status(
	IN	p_tel				VARCHAR(32),
	IN	p_status		VARCHAR(64),
	OUT	p_code			INT,
	OUT	p_msg				VARCHAR(128))
BEGIN
	-- declare
	DECLARE v_gid INT;
	DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_code = 500, p_msg = 'internal error';
    END;
	-- code
	SET p_code = 0, p_msg = '';
	SELECT g_id INTO v_gid
	FROM guest
	WHERE p_tel = g_tel LIMIT 1;
	IF p_tel IS NULL THEN
		SET p_code = 400, p_msg = 'invalid tel';
	ELSEIF v_gid IS NULL THEN
		SET p_code = 404, p_msg = 'not found user';
	ELSE
		CASE p_status
		WHEN 'normal' THEN
			START TRANSACTION;
				UPDATE guest
				SET g_status = 'normal'
				WHERE g_id = v_gid;
			COMMIT;
			SET p_code = 200, p_msg = 'ok';
		WHEN 'suspend' THEN
			START TRANSACTION;
				UPDATE guest
				SET g_status = 'suspend'
				WHERE g_id = v_gid;
			COMMIT;
			SET p_code = 200, p_msg = 'ok';
		ELSE
			SET p_code = 400, p_msg = 'invalid status';
		END CASE;
	END IF;
END$$

CREATE PROCEDURE proc_recharge(
	IN	p_tel				VARCHAR(32),
	IN	p_amount		DECIMAL(10,2),
	IN	p_bonus			DECIMAL(10,2),
	OUT	p_rc_id			VARCHAR(64),
	OUT	p_code			INT,
	OUT	p_msg				VARCHAR(128))
BEGIN
	-- declare
	DECLARE v_gid INT;
	DECLARE v_status ENUM('normal','suspend');
	DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_code = 500, p_msg = 'internal error';
    END;
	-- code
	SET p_code = 0, p_msg = '', p_rc_id = NULL;
	IF p_tel IS NULL OR p_amount IS NULL OR p_amount <= 0 THEN
		SET p_code = 400, p_msg = 'invalid amount';
	ELSEIF p_bonus IS NOT NULL AND p_bonus < 0 THEN
		SET p_code = 400, p_msg = 'invalid bonus';
	ELSE
		SELECT g_id, g_status INTO v_gid, v_status FROM guest WHERE g_tel = p_tel LIMIT 1;
		IF v_gid IS NULL THEN
			SET p_code = 404, p_msg = 'not found user';
		ELSEIF v_status <> 'normal' THEN
			SET p_code = 403, p_msg = 'account was suspended';
		ELSE
			SET p_rc_id = CONCAT('RC', DATE_FORMAT(NOW(), '%Y%m%d%H%i%s'),
			                     LPAD(FLOOR(RAND() * 1000), 3, '0'));
			INSERT INTO recharge (recharge_id, g_id, recharge_amount, recharge_bonus, recharge_status)
			VALUES (p_rc_id, v_gid, p_amount, COALESCE(p_bonus, 0.00), 'await');
			SET p_code = 201, p_msg = 'created';
		END IF;
	END IF;
END$$

CREATE PROCEDURE proc_pay_recharge(
	IN	p_rc_id			VARCHAR(64),
	IN	p_payment		VARCHAR(128),
	OUT	p_code			INT,
	OUT	p_msg				VARCHAR(128))
BEGIN
	-- declare
	DECLARE v_status VARCHAR(16);
	DECLARE v_row INT DEFAULT 0;
	DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_code = 500, p_msg = 'internal error';
    END;
	-- code
	SET p_code = 0, p_msg = '';
	SELECT recharge_status INTO v_status FROM recharge WHERE recharge_id = p_rc_id;
	IF v_status IS NULL THEN
		SET p_code = 404, p_msg = 'not found';
	ELSEIF v_status = 'paid' THEN
		SET p_code = 200, p_msg = 'already paid';
	ELSEIF v_status <> 'await' THEN
		SET p_code = 409, p_msg = CONCAT('illegal state: ', v_status);

	ELSE
		START TRANSACTION;
			UPDATE recharge
			SET recharge_status = 'paid',
					recharge_payment = COALESCE(p_payment, 'mock'),
					recharge_paytime = NOW()
			WHERE recharge_id = p_rc_id AND recharge_status = 'await';
			SET v_row = ROW_COUNT();
			IF v_row = 0 THEN
				ROLLBACK;
				SET p_code = 409, p_msg = 'concurrent update';
			ELSE
				COMMIT;
				SET p_code = 200, p_msg = 'paid';
			END IF;
	END IF;
END$$

CREATE PROCEDURE proc_mark_recharge_status(
	IN	p_rc_id			VARCHAR(64),
	IN	p_status		VARCHAR(16),
	OUT	p_code			INT,
	OUT	p_msg				VARCHAR(128))
BEGIN
	-- declare
	DECLARE v_cur VARCHAR(16);
	DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_code = 500, p_msg = 'internal error';
    END;
	-- code
	SET p_code = 0, p_msg = '';
	SELECT recharge_status INTO v_cur FROM recharge WHERE recharge_id = p_rc_id;
	IF v_cur IS NULL THEN
		SET p_code = 404, p_msg = 'not found';
	ELSEIF p_status = 'to_refund' THEN
		IF v_cur <> 'paid' THEN
			SET p_code = 409, p_msg = CONCAT('illegal state: ', v_cur);
		ELSE
			UPDATE recharge SET recharge_status = 'to_refund' WHERE recharge_id = p_rc_id;
			SET p_code = 200, p_msg = 'marked to_refund';
		END IF;
	ELSEIF p_status = 'refunded' THEN
		IF v_cur <> 'to_refund' THEN
			SET p_code = 409, p_msg = CONCAT('illegal state: ', v_cur);
		ELSE
			UPDATE recharge
			SET recharge_status = 'refunded', recharge_refund_t = NOW()
			WHERE recharge_id = p_rc_id;
			SET p_code = 200, p_msg = 'marked refunded';
		END IF;
	ELSE
		SET p_code = 400, p_msg = 'invalid target status';
	END IF;
END$$

CREATE PROCEDURE proc_create_reservation(
	IN	p_tel				VARCHAR(32),
	IN	p_court			VARCHAR(64),
	IN	p_time			DATETIME,
	IN	p_duration		TIME,
	IN	p_people			INT,
	IN	p_remark			VARCHAR(256),
	OUT	p_res_id			VARCHAR(64),
	OUT	p_bill_id			VARCHAR(64),
	OUT	p_code			INT,
	OUT	p_msg				VARCHAR(128))
BEGIN
	-- declare
	DECLARE v_gid INT;
	DECLARE v_status ENUM('normal','suspend');
	DECLARE v_balance DECIMAL(10,2);
	DECLARE v_adv INT;
	DECLARE v_days INT;
	DECLARE v_on VARCHAR(16);
	DECLARE v_maxdur INT DEFAULT 14400;
	DECLARE v_ori DECIMAL(10,2);
	DECLARE v_ratio DECIMAL(10,2);
	DECLARE v_disc DECIMAL(10,2);
	DECLARE v_need DECIMAL(10,2);
	DECLARE v_qcode INT DEFAULT 0;
	DECLARE v_qmsg VARCHAR(128);
	DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_code = 500, p_msg = 'internal error';
    END;
	-- code
	SET p_code = 0, p_msg = '', p_res_id = NULL, p_bill_id = NULL;

	IF p_tel IS NULL OR p_court IS NULL OR p_time IS NULL OR p_duration IS NULL THEN
		SET p_code = 400, p_msg = 'invalid params';
	ELSEIF TIME_TO_SEC(p_duration) <= 0 OR TIME_TO_SEC(p_duration) > v_maxdur THEN
		SET p_code = 400, p_msg = 'invalid duration';
	ELSE
		SET v_on = COALESCE((SELECT sconfig_value FROM systemconfig WHERE sconfig_key = 'enable_reserve'), 'false');
		SELECT g_id, g_status, g_balance INTO v_gid, v_status, v_balance
		FROM guest WHERE g_tel = p_tel LIMIT 1;
		SELECT court_adv_day INTO v_adv FROM court WHERE court_id = p_court;

		IF v_on <> 'true' THEN
			SET p_code = 403, p_msg = 'reserve disabled';
		ELSEIF v_gid IS NULL THEN
			SET p_code = 404, p_msg = 'not found user';
		ELSEIF v_adv IS NULL THEN
			SET p_code = 404, p_msg = 'not found court';
		ELSEIF v_status <> 'normal' THEN
			SET p_code = 403, p_msg = 'account was suspended';
		ELSEIF v_balance < 0 THEN
			SET p_code = 403, p_msg = 'negative balance, please recharge';
		ELSE
			SET v_days = DATEDIFF(DATE(p_time), CURDATE());
			IF p_time < NOW() THEN
				SET p_code = 400, p_msg = 'time is in the past';
			ELSEIF v_days > v_adv THEN
				SET p_code = 400, p_msg = CONCAT('out of window, advance ', v_adv, ' days');
			ELSEIF private_func_is_disabled_dur(p_court, p_time, p_duration) = 1 THEN
				SET p_code = 403, p_msg = 'court disabled at that time';
			ELSEIF private_func_is_cross_ratio(p_court, p_time, p_duration) = 1 THEN
				SET p_code = 409, p_msg = 'order crosses rate periods, please split';
			ELSEIF private_func_is_conflict(p_court, p_time, p_duration) = 1 THEN
				SET p_code = 409, p_msg = 'slot already booked';
			ELSE
				SET p_res_id = CONCAT('R', DATE_FORMAT(NOW(), '%Y%m%d%H%i%s'),
				                      LPAD(FLOOR(RAND() * 1000), 3, '0'));
				START TRANSACTION;
					INSERT INTO reservation (res_id, g_id, court_id, res_time, res_duration,
					                         res_status, res_total_costumers, res_msg)
					VALUES (p_res_id, v_gid, p_court, p_time, p_duration,
					        'await', COALESCE(p_people, 1), p_remark);

					CALL proc_quote_price(p_tel, p_court, p_time, p_duration,
					                      v_ori, v_ratio, v_disc, v_need, v_qcode, v_qmsg);
					SET p_bill_id = CONCAT('B', DATE_FORMAT(NOW(), '%Y%m%d%H%i%s'),
					                       LPAD(FLOOR(RAND() * 1000), 3, '0'));
					INSERT INTO bill (bill_id, res_id, bill_ori_cost, bill_feex_ss, bill_disc_ss,
					                  bill_needpay, bill_status)
					VALUES (p_bill_id, p_res_id, v_ori, v_ratio, v_disc, v_need, 'await');
				COMMIT;
				SET p_code = 201, p_msg = CONCAT('ok, res_id=', p_res_id, ', bill_id=', p_bill_id);
			END IF;
		END IF;
	END IF;
END$$

CREATE PROCEDURE proc_quote_price(
	IN	p_tel				VARCHAR(32),
	IN	p_court			VARCHAR(64),
	IN	p_time			DATETIME,
	IN	p_duration		TIME,
	OUT	p_ori				DECIMAL(10,2),
	OUT	p_ratio			DECIMAL(10,2),
	OUT	p_disc			DECIMAL(10,2),
	OUT	p_need			DECIMAL(10,2),
	OUT	p_code			INT,
	OUT	p_msg				VARCHAR(128))
BEGIN
	-- declare
	DECLARE v_gid INT;
	DECLARE v_base DECIMAL(10,2);
	DECLARE v_on_ratio VARCHAR(16);
	DECLARE v_on_disc VARCHAR(16);
	DECLARE v_lv_disc DECIMAL(10,2) DEFAULT 0.00;
	DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_code = 500, p_msg = 'internal error';
    END;
	-- code
	SET p_code = 0, p_msg = '', p_ori = NULL, p_ratio = NULL, p_disc = NULL, p_need = NULL;

	IF p_tel IS NULL OR p_court IS NULL OR p_time IS NULL OR p_duration IS NULL THEN
		SET p_code = 400, p_msg = 'invalid params';
	ELSEIF TIME_TO_SEC(p_duration) <= 0 THEN
		SET p_code = 400, p_msg = 'invalid duration';
	ELSE
		SELECT g_id INTO v_gid FROM guest WHERE g_tel = p_tel LIMIT 1;
		SELECT court_basic_p INTO v_base FROM court WHERE court_id = p_court;

		IF v_gid IS NULL THEN
			SET p_code = 404, p_msg = 'not found user';
		ELSEIF v_base IS NULL THEN
			SET p_code = 404, p_msg = 'not found court';
		ELSEIF private_func_is_cross_ratio(p_court, p_time, p_duration) = 1 THEN
			SET p_code = 409, p_msg = 'order crosses rate periods, please split';
		ELSE
			SET p_ori = ROUND(v_base * (TIME_TO_SEC(p_duration) / 3600), 2);

			SET v_on_ratio = COALESCE((SELECT sconfig_value FROM systemconfig WHERE sconfig_key = 'enable_ratio'), 'false');
			IF v_on_ratio = 'true' THEN
				SET p_ratio = private_func_get_fee_ratio(p_court, p_time);
			ELSE
				SET p_ratio = 1.00;
			END IF;

			SET v_on_disc = COALESCE((SELECT sconfig_value FROM systemconfig WHERE sconfig_key = 'enable_discount'), 'false');
			IF v_on_disc = 'true' THEN
				SELECT COALESCE(l.lv_discount, 0.00) INTO v_lv_disc
				FROM guest g JOIN guestlevel l ON l.lv_id = g.lv_id
				WHERE g.g_id = v_gid;
			END IF;
			SET p_disc = v_lv_disc;

			SET p_need = ROUND(p_ori * p_ratio * (1 - p_disc), 2);
			SET p_code = 200, p_msg = 'ok';
		END IF;
	END IF;
END$$

CREATE PROCEDURE proc_pay_bill(
	IN	p_bill_id		VARCHAR(64),
	IN	p_payment		VARCHAR(128),
	OUT	p_code			INT,
	OUT	p_msg				VARCHAR(128))
BEGIN
	-- declare
	DECLARE v_status VARCHAR(16);
	DECLARE v_need DECIMAL(10,2);
	DECLARE v_resstatus VARCHAR(16);
	DECLARE v_row INT DEFAULT 0;
	DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_code = 500, p_msg = 'internal error';
    END;
	-- code
	SET p_code = 0, p_msg = '';
	SELECT b.bill_status, b.bill_needpay, r.res_status INTO v_status, v_need, v_resstatus
	FROM bill b LEFT JOIN reservation r ON r.res_id = b.res_id
	WHERE b.bill_id = p_bill_id;

	IF v_status IS NULL THEN
		SET p_code = 404, p_msg = 'not found';
	ELSEIF v_status = 'paid' THEN
		SET p_code = 200, p_msg = 'already paid';
	ELSEIF v_status <> 'await' THEN
		SET p_code = 409, p_msg = CONCAT('illegal state: ', v_status);
	ELSEIF v_resstatus NOT IN ('await','reserved') THEN
		SET p_code = 409, p_msg = CONCAT('reservation is ', v_resstatus);
	ELSE
		START TRANSACTION;
			UPDATE bill
			SET bill_status  = 'paid',
					bill_paid    = v_need,
					bill_payment = COALESCE(p_payment, 'mock'),
					bill_paytime = NOW()
			WHERE bill_id = p_bill_id AND bill_status = 'await';
			SET v_row = ROW_COUNT();
			IF v_row = 0 THEN
				ROLLBACK;
				SET p_code = 409, p_msg = 'concurrent update';
			ELSE
				COMMIT;
				SET p_code = 200, p_msg = 'paid';
			END IF;
	END IF;
END$$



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

CREATE PROCEDURE proc_confirm_refund(
	IN  p_bill_id VARCHAR(64),
	OUT p_code    INT,
	OUT p_msg     VARCHAR(128))
BEGIN
	DECLARE v_status VARCHAR(16);
	DECLARE v_row    INT DEFAULT 0;
	DECLARE EXIT HANDLER FOR SQLEXCEPTION
	BEGIN
		ROLLBACK;
		SET p_code = 500, p_msg = 'internal error';
	END;

	SET p_code = 0, p_msg = '';

	SELECT bill_status INTO v_status FROM bill WHERE bill_id = p_bill_id;

	IF v_status IS NULL THEN
		SET p_code = 404, p_msg = 'bill not found';
	ELSEIF v_status = 'refunded' THEN
		SET p_code = 200, p_msg = 'already refunded';
	ELSEIF v_status <> 'to_refund' THEN
		SET p_code = 409, p_msg = CONCAT('illegal state: ', v_status);
	ELSE
		START TRANSACTION;
			UPDATE bill
			   SET bill_status   = 'refunded',
			       bill_refund_t = NOW()
			 WHERE bill_id = p_bill_id AND bill_status = 'to_refund';
			SET v_row = ROW_COUNT();
			IF v_row = 0 THEN
				ROLLBACK;
				SET p_code = 409, p_msg = 'concurrent update';
			ELSE
				COMMIT;
				SET p_code = 200, p_msg = 'refunded';
			END IF;
	END IF;
END$$

DELIMITER ;