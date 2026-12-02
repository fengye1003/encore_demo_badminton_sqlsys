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

DELIMITER $$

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
                   g_pswd_hash = COALESCE(p_hash,      g_pswd_hash),
                   g_api_token = IF(p_hash IS NULL, g_api_token, NULL)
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
			UPDATE guest
			SET g_api_token = NULL
			WHERE g_tel = p_new_tel;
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
				SET g_status = 'suspend', g_api_token = NULL
				WHERE g_id = v_gid;
			COMMIT;
			SET p_code = 200, p_msg = 'ok';
		ELSE
			SET p_code = 400, p_msg = 'invalid status';
		END CASE;
	END IF;
END$$

DELIMITER ;
