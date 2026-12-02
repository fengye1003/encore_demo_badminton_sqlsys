USE db_badminton_mgr;

-- 旧名清理
DROP VIEW IF EXISTS v_registerMinInfo;
DROP VIEW IF EXISTS v_finance;

-- 注册/登录用的最小信息视图（可插入：guest.lv_id 已有 DEFAULT 'L1'）
CREATE VIEW v_registerMinInfo
AS
SELECT g_id, g_name, g_tel, g_pswd_hash, lv_id FROM guest
WITH CHECK OPTION;

-- 资金流水：只收「已发生资金流动」的单据（await 尚未到账，不进财务口径）
CREATE VIEW v_finance
AS
SELECT 'outcome'  AS direction,
       b.bill_id  AS doc_id,
       b.res_id   AS ref_id,
       r.g_id     AS g_id,
       b.bill_paid          AS amount,
       b.bill_refund_p      AS refund_ratio,
       b.bill_status        AS status,
       b.bill_payment       AS payment,
       b.bill_paytime       AS occurred_at,
       b.bill_admin_cancel  AS admin_cancel
FROM bill b
JOIN reservation r ON r.res_id = b.res_id
WHERE b.bill_status IN ('paid','refunded','to_refund')
UNION ALL
SELECT 'income',
       rc.recharge_id,
       NULL,
       rc.g_id,
       rc.recharge_credit,
       0,
       rc.recharge_status,
       rc.recharge_payment,
       IFNULL(rc.recharge_paytime, rc.recharge_time),
       0
FROM recharge rc
WHERE rc.recharge_status IN ('paid','refunded','to_refund');
