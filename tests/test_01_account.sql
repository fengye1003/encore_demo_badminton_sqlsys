USE db_badminton_mgr;
SET NAMES utf8mb4 COLLATE utf8mb4_0900_ai_ci;

-- 跑完建议：CALL setup_reset_demo(@c,@m); 复原

CALL proc_register('测试甲','+8613900000001',REPEAT('a',32),@c,@m);
SELECT '01 注册' AS case_name, IF(@c=201,'PASS','FAIL') AS result, @c AS code, @m AS msg;

CALL proc_register('测试乙','+8613900000001',REPEAT('a',32),@c,@m);
SELECT '02 重复手机号' AS case_name, IF(@c=409,'PASS','FAIL') AS result, @c AS code;

CALL proc_login('+8613900000001',REPEAT('a',32),'TK_TEST',@c,@m);
SELECT '03 登录' AS case_name, IF(@c=200,'PASS','FAIL') AS result, @c AS code;

CALL proc_update_profile('+8613900000001',NULL,REPEAT('b',32),@c,@m);
SELECT '04 改密码清 token' AS case_name,
       IF((SELECT g_api_token IS NULL FROM guest WHERE g_tel='+8613900000001'),'PASS','FAIL') AS result;

CALL proc_set_user_status('+8613900000001','suspend',@c,@m);
SELECT '05 封禁' AS case_name, IF(@c=200,'PASS','FAIL') AS result, @c AS code;

CALL proc_login('+8613900000001',REPEAT('b',32),'TK2',@c,@m);
SELECT '06 封禁后登录被拒' AS case_name, IF(@c=403,'PASS','FAIL') AS result, @m AS msg;

CALL proc_set_user_status('+8613900000001','normal',@c,@m);
DELETE FROM guest WHERE g_tel='+8613900000001';
SELECT '07 清理' AS case_name, 'DONE' AS result;
