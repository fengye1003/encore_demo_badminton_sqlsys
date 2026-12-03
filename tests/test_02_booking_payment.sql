USE db_badminton_mgr;
SET NAMES utf8mb4 COLLATE utf8mb4_0900_ai_ci;

-- 跑完建议：CALL setup_reset_demo(@c,@m); 复原

SET @t = TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 1 DAY), '10:00:00');

CALL proc_create_reservation('+8613800000001','C06',@t,'01:00:00',1,'test02',@r,@b,@c,@m);
SELECT '01 正常下单' AS case_name, IF(@c=201,'PASS','FAIL') AS result, @c AS code, @r AS res_id;

CALL proc_create_reservation('+8613800000002','C06',@t,'01:00:00',1,'dup',@r2,@b2,@c,@m);
SELECT '02 时段冲突' AS case_name, IF(@c=409,'PASS','FAIL') AS result, @c AS code;

CALL proc_create_reservation('+8613800000001','C06',@t,'03:00:00',1,'cross',@r3,@b3,@c,@m);
SELECT '03 跨计价时段' AS case_name, IF(@c=409,'PASS','FAIL') AS result, @c AS code, @m AS msg;

CALL proc_pay_bill(@b,'wechat',@c,@m);
SELECT '04 支付' AS case_name, IF(@c=200,'PASS','FAIL') AS result, @c AS code;

SELECT '05 预约变 reserved' AS case_name,
       IF((SELECT res_status FROM reservation WHERE res_id=@r)='reserved','PASS','FAIL') AS result;

SELECT '06 账单变 paid' AS case_name,
       IF((SELECT bill_status FROM bill WHERE bill_id=@b)='paid','PASS','FAIL') AS result;

CALL proc_pay_bill(@b,'wechat',@c,@m);
SELECT '07 重复支付幂等' AS case_name, IF(@c=200 AND @m='already paid','PASS','FAIL') AS result, @m AS msg;

DELETE FROM bill WHERE res_id=@r;
DELETE FROM reservation WHERE res_id=@r;
SELECT '08 清理' AS case_name, 'DONE' AS result;
