USE db_badminton_mgr;

DROP PROCEDURE IF EXISTS proc_recalc_all_levels;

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
	DECLARE v_type   VARCHAR(16);
	DECLARE v_ratio  DECIMAL(4,2);
	DECLARE v_newlv  VARCHAR(64);
	DECLARE v_oldord INT;
	DECLARE v_neword INT;
	DECLARE v_down   VARCHAR(16);

	DECLARE cur CURSOR FOR
		SELECT g.g_id, g.lv_id, g.g_total_res, g.g_total_cost, g.g_refund_res, l.lv_type
		FROM guest g
		JOIN guestlevel l ON l.lv_id = g.lv_id
		WHERE g.g_status = 'normal';

	DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

	SET p_cnt = 0, p_code = 0, p_msg = '';

	SET v_down = COALESCE((SELECT sconfig_value FROM systemconfig
	                        WHERE sconfig_key = 'enable_level_down'), 'true');

	OPEN cur;

	WHILE v_done <> 1 DO
		FETCH cur INTO v_gid, v_lvid, v_ttres, v_ttcost, v_rfres, v_type;

		IF v_done <> 1 THEN
			IF v_type <> 'buyout' THEN

				SET v_ratio = IF(v_ttres = 0, 1.00, ROUND((v_ttres - v_rfres) / v_ttres, 2));

				SET v_newlv = (SELECT lv_id
				                 FROM guestlevel
				                WHERE lv_type = 'auto'
				                  AND lv_min_cost  <= v_ttcost
				                  AND lv_min_ratio <= v_ratio
				                ORDER BY lv_order DESC
				                LIMIT 1);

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
		END IF;
	END WHILE;

	CLOSE cur;

	SET p_code = 200;
	SET p_msg = CONCAT('recalc ', p_cnt, ' guests');
END$$

CREATE PROCEDURE proc_refund_after_dis_change(
OUT p_code INT,
OUT p_msg VARCHAR(128))
BEGIN
	DECLARE v_resid VARCHAR(64);
	DECLARE v_cid VARCHAR(64);
	DECLARE v_resdate DATE;
	DECLARE v_restime TIMESTAMP;
	DECLARE v_resdura TIME;
	DECLARE v_done TINYINT DEFAULT 0;
	DECLARE cur CURSOR FOR
		SELECT res_id, court_id, res_date, res_time, res_duration FROM reservation;
		
	DECLARE CONTINUE HANDLER FOR NOT FOUND 
		SET v_done = 1;
	
	OPEN cur;
	
	WHILE v_done <> 1 DO
		FETCH cur INTO v_resid, v_cid, v_resdate, v_restime, v_resdura;
		IF v_done <> 1 THEN
			-- examine every res_id if it is disabled now and issue admin refund
			SELECT TRUE;
		END IF;
	END WHILE;

	
END$$

DELIMITER ;
