USE db_badminton_mgr;
SET NAMES utf8mb4 COLLATE utf8mb4_0900_ai_ci;

-- 跑完建议：CALL setup_reset_demo(@c,@m); 复原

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

SELECT '03 账单变 refunded' AS case_name,
       IF((SELECT bill_status FROM bill WHERE bill_id=@b)='refunded','PASS','FAIL') AS result;

SELECT '04 退款金额 = 实付 × 档位' AS case_name,
       IF((SELECT bill_refund_amt FROM bill WHERE bill_id=@b) =
          ROUND(@paid_before * (SELECT bill_refund_p FROM bill WHERE bill_id=@b), 2),'PASS','FAIL') AS result,
       (SELECT bill_refund_amt FROM bill WHERE bill_id=@b) AS refund_amt;

SELECT '05 余额已回冲' AS case_name,
       IF((SELECT g_balance FROM guest WHERE g_id=1) = @bal_before + (SELECT bill_refund_amt FROM bill WHERE bill_id=@b),'PASS','FAIL') AS result;

SELECT '06 预约已取消' AS case_name,
       IF((SELECT res_status FROM reservation WHERE res_id=@r)='canceled','PASS','FAIL') AS result;

CALL proc_cancel_reservation(@r,0,@c,@m);
SELECT '07 重复取消被拒' AS case_name, IF(@c=409,'PASS','FAIL') AS result, @m AS msg;

DELETE FROM bill WHERE res_id=@r;
DELETE FROM reservation WHERE res_id=@r;
SELECT '08 清理' AS case_name, 'DONE' AS result;
