USE db_badminton_mgr;

DROP FUNCTION IF EXISTS private_func_is_conflict;
DROP FUNCTION IF EXISTS private_func_is_disabled_dur;
DROP FUNCTION IF EXISTS private_func_is_cross_ratio;
DROP FUNCTION IF EXISTS private_func_get_fee_ratio;

DELIMITER $$

CREATE FUNCTION private_func_is_conflict(
	p_court    VARCHAR(64),
	p_time     DATETIME,
	p_duration TIME)
RETURNS TINYINT
READS SQL DATA
BEGIN
	DECLARE v_cnt INT DEFAULT 0;
	DECLARE v_end DATETIME;

	SET v_end = ADDTIME(p_time, p_duration);

	SELECT COUNT(*) INTO v_cnt
	FROM reservation
	WHERE court_id = p_court
		AND res_status IN ('await','reserved','completed')
		AND p_time < ADDTIME(res_time, res_duration)
		AND res_time < v_end;

	RETURN IF(v_cnt > 0, 1, 0);
END$$

CREATE FUNCTION private_func_is_disabled_dur(
	p_court    VARCHAR(64),
	p_time     DATETIME,
	p_duration TIME)
RETURNS TINYINT
READS SQL DATA
BEGIN
	DECLARE v_end DATETIME;
	DECLARE v_cnt INT DEFAULT 0;

	SET v_end = ADDTIME(p_time, p_duration);

	SELECT COUNT(*) INTO v_cnt
	FROM disablerule dr
	JOIN apply_disablerule ad ON ad.dis_rule_id = dr.dis_rule_id
	WHERE ad.court_id = p_court
		AND TIME(p_time) < dr.dis_endtime
		AND dr.dis_starttime < TIME(v_end)
		AND CASE dr.dis_rule_loop
			WHEN 'once' THEN
				p_time >= dr.dis_startdate AND p_time <= dr.dis_enddate
			WHEN 'daily' THEN
				p_time >= dr.dis_startdate AND p_time <= dr.dis_enddate
			WHEN 'weekly' THEN
				p_time >= dr.dis_startdate AND p_time <= dr.dis_enddate
				AND MOD(FLOOR(dr.dis_wkmask / POW(2, WEEKDAY(p_time))), 2) = 1
			WHEN 'monthly' THEN
				(DAYOFMONTH(dr.dis_startdate) <= DAYOFMONTH(dr.dis_enddate)
				 AND DAYOFMONTH(p_time) >= DAYOFMONTH(dr.dis_startdate)
				 AND DAYOFMONTH(p_time) <= DAYOFMONTH(dr.dis_enddate))
				OR
				(DAYOFMONTH(dr.dis_startdate) > DAYOFMONTH(dr.dis_enddate)
				 AND (DAYOFMONTH(p_time) >= DAYOFMONTH(dr.dis_startdate)
				      OR DAYOFMONTH(p_time) <= DAYOFMONTH(dr.dis_enddate)))
			WHEN 'yearly' THEN
				(MONTH(dr.dis_startdate) * 100 + DAYOFMONTH(dr.dis_startdate)
					<= MONTH(dr.dis_enddate) * 100 + DAYOFMONTH(dr.dis_enddate)
				 AND MONTH(p_time) * 100 + DAYOFMONTH(p_time)
					>= MONTH(dr.dis_startdate) * 100 + DAYOFMONTH(dr.dis_startdate)
				 AND MONTH(p_time) * 100 + DAYOFMONTH(p_time)
					<= MONTH(dr.dis_enddate) * 100 + DAYOFMONTH(dr.dis_enddate))
				OR
				(MONTH(dr.dis_startdate) * 100 + DAYOFMONTH(dr.dis_startdate)
					> MONTH(dr.dis_enddate) * 100 + DAYOFMONTH(dr.dis_enddate)
				 AND (MONTH(p_time) * 100 + DAYOFMONTH(p_time)
					>= MONTH(dr.dis_startdate) * 100 + DAYOFMONTH(dr.dis_startdate)
				      OR MONTH(p_time) * 100 + DAYOFMONTH(p_time)
					<= MONTH(dr.dis_enddate) * 100 + DAYOFMONTH(dr.dis_enddate)))
			ELSE FALSE
		END;

	RETURN IF(v_cnt > 0, 1, 0);
END$$

CREATE FUNCTION private_func_is_cross_ratio(
	p_court    VARCHAR(64),
	p_time     DATETIME,
	p_duration TIME)
RETURNS TINYINT
READS SQL DATA
BEGIN
	DECLARE v_end DATETIME;
	DECLARE v_cnt INT DEFAULT 0;

	SET v_end = ADDTIME(p_time, p_duration);

	SELECT COUNT(*) INTO v_cnt
	FROM costrule cr
	JOIN apply_costrule ac ON ac.cost_rule_id = cr.cost_rule_id
	WHERE ac.court_id = p_court
		AND (cr.cost_wkmask IS NULL
		     OR MOD(FLOOR(cr.cost_wkmask / POW(2, WEEKDAY(p_time))), 2) = 1)
		AND (cr.cost_startdate IS NULL OR p_time >= cr.cost_startdate)
		AND (cr.cost_enddate   IS NULL OR p_time <= cr.cost_enddate)
		AND (   (TIME(p_time) < cr.cost_starttime AND cr.cost_starttime < TIME(v_end))
		     OR (TIME(p_time) < cr.cost_endtime   AND cr.cost_endtime   < TIME(v_end)));

	RETURN IF(v_cnt > 0, 1, 0);
END$$

CREATE FUNCTION private_func_get_fee_ratio(
	p_court VARCHAR(64),
	p_time  DATETIME)
RETURNS DECIMAL(10,2)
READS SQL DATA
BEGIN
	DECLARE v_ratio DECIMAL(10,2) DEFAULT NULL;

	SELECT MAX(cr.cost_ratio) INTO v_ratio
	FROM costrule cr
	JOIN apply_costrule ac ON ac.cost_rule_id = cr.cost_rule_id
	WHERE ac.court_id = p_court
		AND (cr.cost_wkmask IS NULL
		     OR MOD(FLOOR(cr.cost_wkmask / POW(2, WEEKDAY(p_time))), 2) = 1)
		AND (cr.cost_startdate IS NULL OR p_time >= cr.cost_startdate)
		AND (cr.cost_enddate   IS NULL OR p_time <= cr.cost_enddate)
		AND TIME(p_time) >= cr.cost_starttime
		AND TIME(p_time) <  cr.cost_endtime;

	RETURN IFNULL(v_ratio, 1.00);
END$$

DELIMITER ;
