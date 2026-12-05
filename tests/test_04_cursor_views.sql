USE db_badminton_mgr;
SET NAMES utf8mb4 COLLATE utf8mb4_0900_ai_ci;

CALL proc_recalc_all_levels(@cnt,@c,@m);
SELECT '01 批量等级结算' AS case_name, IF(@c=200,'PASS','FAIL') AS result, @cnt AS guests, @m AS msg;

SELECT '02 视图数量' AS case_name,
       IF((SELECT COUNT(*) FROM information_schema.views WHERE table_schema='db_badminton_mgr')=16,'PASS','FAIL') AS result,
       (SELECT COUNT(*) FROM information_schema.views WHERE table_schema='db_badminton_mgr') AS view_cnt;

SELECT '03 v_finance 有数据' AS case_name, IF((SELECT COUNT(*) FROM v_finance)>0,'PASS','FAIL') AS result,
       (SELECT COUNT(*) FROM v_finance) AS rows_cnt;

SELECT '04 v_daily_revenue 合计' AS case_name,
       IF(ABS((SELECT IFNULL(SUM(net_amount),0) FROM v_daily_revenue) -
              (SELECT IFNULL(SUM(net_amount),0) FROM v_weekly_revenue)) < 0.01,'PASS','FAIL') AS result;

SELECT '05 周/月合计一致' AS case_name,
       IF(ABS((SELECT IFNULL(SUM(net_amount),0) FROM v_weekly_revenue) -
              (SELECT IFNULL(SUM(net_amount),0) FROM v_monthly_revenue)) < 0.01,'PASS','FAIL') AS result;

SELECT '06 v_court_rate 覆盖 6 场地' AS case_name,
       IF((SELECT COUNT(*) FROM v_court_rate)=6,'PASS','FAIL') AS result;

SELECT '07 v_guest_consumption 覆盖 8 人' AS case_name,
       IF((SELECT COUNT(*) FROM v_guest_consumption)=8,'PASS','FAIL') AS result;

SELECT '08 v_level_distribution 覆盖 4 级' AS case_name,
       IF((SELECT COUNT(*) FROM v_level_distribution)=4,'PASS','FAIL') AS result;

SELECT '09 触发器数量' AS case_name,
       IF((SELECT COUNT(*) FROM information_schema.triggers WHERE trigger_schema='db_badminton_mgr')=11,'PASS','FAIL') AS result,
       (SELECT COUNT(*) FROM information_schema.triggers WHERE trigger_schema='db_badminton_mgr') AS trigger_cnt;

SELECT '10 函数数量' AS case_name,
       IF((SELECT COUNT(*) FROM information_schema.routines WHERE routine_schema='db_badminton_mgr' AND routine_type='FUNCTION')=4,'PASS','FAIL') AS result;
