USE db_badminton_mgr;
SET NAMES utf8mb4 COLLATE utf8mb4_0900_ai_ci;

SET @t = TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 2 DAY), '10:00:00');

CALL proc_create_reservation('+8613800000001','C06',@t,'01:00:00',1,'cancel-test',@r,@b,@c,@m);
CALL proc_pay_bill(@b,'wechat',@c,@m);

SELECT '01 支付后会员统计' AS case_name,
       IF((SELECT g_total_res FROM guest WHERE g_id=1) >= 4,'PASS','FAIL') AS result,
       (SELECT g_total_cost FROM guest WHERE g_id=1) AS g_total_cost;

SET @paid_before = (SELECT bill_paid FROM bill WHERE bill_id=@b);
SET @bal_before  = (SELECT g_balance FROM guest WHERE g_id=1);

CALL proc_cancel_reservation(@r,0,@c,@m);
SELECT '02 取消成功' AS case_name, IF(@c=200,'PASS','FAIL') AS result, @m AS msg;

SELECT '03 账单进入待退款' AS case_name,
       IF((SELECT bill_status FROM bill WHERE bill_id=@b)='to_refund','PASS','FAIL') AS result;

SELECT '04 退款金额 = 实付 × 档位' AS case_name,
       IF((SELECT bill_refund_amt FROM bill WHERE bill_id=@b) =
          ROUND(@paid_before * (SELECT bill_refund_p FROM bill WHERE bill_id=@b), 2),'PASS','FAIL') AS result,
       (SELECT bill_refund_amt FROM bill WHERE bill_id=@b) AS refund_amt;

SELECT '05 取消时不动余额' AS case_name,
       IF((SELECT g_balance FROM guest WHERE g_id=1) = @bal_before,'PASS','FAIL') AS result;

SELECT '06 预约已取消' AS case_name,
       IF((SELECT res_status FROM reservation WHERE res_id=@r)='canceled','PASS','FAIL') AS result;

CALL proc_cancel_reservation(@r,0,@c,@m);
SELECT '07 重复取消被拒' AS case_name, IF(@c=409,'PASS','FAIL') AS result, @m AS msg;

CALL proc_confirm_refund(@b,@c,@m);
SELECT '08 确认退款' AS case_name, IF(@c=200,'PASS','FAIL') AS result, @m AS msg;

SELECT '09 账单退款完成' AS case_name,
       IF((SELECT bill_status FROM bill WHERE bill_id=@b)='refunded','PASS','FAIL') AS result;

SELECT '10 退款后余额仍不变' AS case_name,
       IF((SELECT g_balance FROM guest WHERE g_id=1) = @bal_before,'PASS','FAIL') AS result;

SELECT '11 确认后计入退订数' AS case_name,
       IF((SELECT g_refund_res FROM guest WHERE g_id=1) >= 2,'PASS','FAIL') AS result,
       (SELECT g_refund_res FROM guest WHERE g_id=1) AS g_refund_res;

CALL proc_confirm_refund(@b,@c,@m);
SELECT '12 重复确认幂等' AS case_name, IF(@c=200,'PASS','FAIL') AS result, @m AS msg;

DELETE FROM bill WHERE res_id=@r;
DELETE FROM reservation WHERE res_id=@r;
UPDATE guest SET g_balance=500.00, g_total_cost=192.00, g_total_res=4, g_refund_res=1, lv_id='L1' WHERE g_id=1;
SELECT '13 清理' AS case_name, 'DONE' AS result;
