USE db_badminton_mgr;

DROP VIEW IF EXISTS v_system_daily_income;
DROP VIEW IF EXISTS v_daily_revenue;
DROP VIEW IF EXISTS v_payment_channel;
DROP VIEW IF EXISTS v_finance;
DROP VIEW IF EXISTS v_registerMinInfo;
DROP VIEW IF EXISTS v_query_reservation_info;
DROP VIEW IF EXISTS v_court_day_schedule;
DROP VIEW IF EXISTS v_guest_consumption;
DROP VIEW IF EXISTS v_level_distribution;
DROP VIEW IF EXISTS v_pending_bill;
DROP VIEW IF EXISTS v_refund_summary;
DROP VIEW IF EXISTS v_court_daily_utilization;

CREATE VIEW v_registerMinInfo
AS
SELECT g_id, g_name, g_tel, g_pswd_hash, lv_id FROM guest
WITH CHECK OPTION;

-- select * from v_registerMinInfo;

CREATE VIEW v_finance
AS
SELECT 'outcome'     AS direction,
       b.bill_id     AS doc_id,
       b.res_id      AS ref_id,
       r.g_id        AS g_id,
       b.bill_paid   AS amount,
       b.bill_refund_amt AS refund_amt,
       b.bill_refund_p   AS refund_ratio,
       b.bill_status  AS status,
       b.bill_payment AS payment,
       b.bill_paytime AS occurred_at,
       b.bill_admin_cancel AS admin_cancel,
       CASE WHEN b.bill_payment = 'balance' THEN 0 ELSE 1 END AS is_cash
FROM bill b
JOIN reservation r ON r.res_id = b.res_id
WHERE b.bill_status IN ('paid','completed','refunded','to_refund')
UNION ALL
SELECT 'income',
       rc.recharge_id,
       NULL,
       rc.g_id,
       rc.recharge_amount,
       CASE WHEN rc.recharge_status = 'refunded' THEN rc.recharge_credit ELSE 0 END,
       0,
       rc.recharge_status,
       rc.recharge_payment,
       IFNULL(rc.recharge_paytime, rc.recharge_time),
       0,
       1
FROM recharge rc
WHERE rc.recharge_status IN ('paid','refunded','to_refund');

-- select * from v_finance;

CREATE VIEW v_query_reservation_info
AS
SELECT r.res_id,
       r.res_generate_time,
       g.g_tel,
       g.g_name,
       g.lv_id,
       c.court_name,
       c.court_loc,
       c.court_basic_p,
       r.res_time,
       r.res_duration,
       ADDTIME(r.res_time, r.res_duration) AS res_end_time,
       r.res_status,
       r.res_total_costumers,
       r.res_msg,
       b.bill_id,
       b.bill_ori_cost,
       b.bill_feex_ss,
       b.bill_disc_ss,
       b.bill_needpay,
       b.bill_paid,
       b.bill_status,
       b.bill_refund_amt,
       b.bill_refund_t,
       b.bill_payment,
       b.bill_paytime
FROM reservation r
JOIN guest g  ON g.g_id = r.g_id
JOIN court c  ON c.court_id = r.court_id
LEFT JOIN bill b ON b.res_id = r.res_id;

-- select * from v_query_reservation_info;

CREATE VIEW v_court_day_schedule
AS
SELECT DATE(r.res_time) AS res_date,
       r.court_id,
       c.court_name,
       c.court_loc,
       r.res_time,
       ADDTIME(r.res_time, r.res_duration) AS res_end_time,
       r.res_duration,
       r.res_status,
       CASE WHEN r.res_status IN ('reserved','completed') THEN 'occupied'
            WHEN r.res_status = 'await' THEN 'held'
            ELSE 'free' END AS slot_state,
       r.res_id,
       r.g_id,
       g.g_name
FROM reservation r
JOIN court c ON c.court_id = r.court_id
JOIN guest g ON g.g_id = r.g_id;

-- select * from v_court_day_schedule where res_date = CURDATE();

CREATE VIEW v_daily_revenue
AS
SELECT DATE(f.occurred_at) AS pay_date,
       SUM(CASE WHEN f.direction = 'outcome' THEN f.amount ELSE 0 END) AS bill_amount,
       SUM(CASE WHEN f.direction = 'income'  THEN f.amount ELSE 0 END) AS recharge_amount,
       SUM(CASE WHEN f.direction = 'outcome' AND f.status = 'refunded'
                THEN f.refund_amt ELSE 0 END) AS refund_amount,
       SUM(CASE WHEN f.direction = 'outcome'
                THEN f.amount - IF(f.status = 'refunded', f.refund_amt, 0)
                ELSE f.amount END) AS net_amount,
       COUNT(*) AS doc_cnt
FROM v_finance f
WHERE f.is_cash = 1
  AND f.occurred_at IS NOT NULL
GROUP BY DATE(f.occurred_at);

-- select * from v_daily_revenue order by pay_date desc;

CREATE VIEW v_system_daily_income
AS
SELECT pay_date AS 'Date',
       net_amount AS 'Amount'
FROM v_daily_revenue;

-- select * from v_system_daily_income order by Date desc;

CREATE VIEW v_payment_channel
AS
SELECT f.payment,
       SUM(CASE WHEN f.direction = 'outcome' THEN f.amount ELSE 0 END) AS bill_amount,
       SUM(CASE WHEN f.direction = 'income'  THEN f.amount ELSE 0 END) AS recharge_amount,
       SUM(CASE WHEN f.direction = 'outcome' AND f.status = 'refunded'
                THEN f.refund_amt ELSE 0 END) AS refund_amount,
       SUM(CASE WHEN f.direction = 'outcome'
                THEN f.amount - IF(f.status = 'refunded', f.refund_amt, 0)
                ELSE f.amount END) AS net_amount,
       COUNT(*) AS doc_cnt
FROM v_finance f
WHERE f.is_cash = 1
GROUP BY f.payment;

-- select * from v_payment_channel;

CREATE VIEW v_guest_consumption
AS
SELECT g.g_id,
       g.g_name,
       g.g_tel,
       g.lv_id,
       l.lv_name,
       l.lv_discount,
       g.g_total_cost,
       g.g_total_res,
       g.g_refund_res,
       CASE WHEN g.g_total_res = 0 THEN 1.00
            ELSE ROUND((g.g_total_res - g.g_refund_res) / g.g_total_res, 2)
       END AS keep_ratio,
       g.g_balance,
       g.g_status,
       g.g_reg_time
FROM guest g
JOIN guestlevel l ON l.lv_id = g.lv_id;

-- select * from v_guest_consumption order by g_total_cost desc;

CREATE VIEW v_level_distribution
AS
SELECT l.lv_id,
       l.lv_name,
       l.lv_order,
       l.lv_discount,
       COUNT(g.g_id) AS member_cnt,
       IFNULL(SUM(g.g_total_cost), 0.00) AS total_cost,
       IFNULL(ROUND(AVG(g.g_total_cost), 2), 0.00) AS avg_cost
FROM guestlevel l
LEFT JOIN guest g ON g.lv_id = l.lv_id
GROUP BY l.lv_id, l.lv_name, l.lv_order, l.lv_discount;

-- select * from v_level_distribution order by lv_order;

CREATE VIEW v_pending_bill
AS
SELECT b.bill_id,
       b.res_id,
       r.g_id,
       g.g_name,
       g.g_tel,
       r.court_id,
       c.court_name,
       r.res_time,
       b.bill_needpay,
       b.bill_status,
       r.res_generate_time,
       TIMESTAMPDIFF(MINUTE, r.res_generate_time, NOW()) AS age_min
FROM bill b
JOIN reservation r ON r.res_id = b.res_id
JOIN guest g       ON g.g_id = r.g_id
JOIN court c       ON c.court_id = r.court_id
WHERE b.bill_status = 'await';

-- select * from v_pending_bill where age_min > 30;

CREATE VIEW v_refund_summary
AS
SELECT b.rf_rule_id,
       rr.rf_rule_hour,
       rr.rf_rule_ratio,
       COUNT(*) AS refund_cnt,
       SUM(b.bill_refund_amt) AS refund_amt,
       SUM(b.bill_paid - b.bill_refund_amt) AS retained_amt
FROM bill b
LEFT JOIN refundrule rr ON rr.rf_rule_id = b.rf_rule_id
WHERE b.bill_status = 'refunded'
GROUP BY b.rf_rule_id, rr.rf_rule_hour, rr.rf_rule_ratio;

-- select * from v_refund_summary;

CREATE VIEW v_court_daily_utilization
AS
SELECT 
	res_date, court_id,
	SUM(TIME_TO_SEC(res_duration)) / (24 * 60 * 60) AS util_ratio
FROM v_court_day_schedule
WHERE res_status IN ('await','reserved','completed')
GROUP BY res_date, court_id;

-- select * from v_court_daily_utilization;

DROP VIEW IF EXISTS v_weekly_revenue;
DROP VIEW IF EXISTS v_monthly_revenue;

CREATE VIEW v_weekly_revenue
AS
SELECT DATE_SUB(d.pay_date, INTERVAL WEEKDAY(d.pay_date) DAY) AS week_start,
       SUM(d.bill_amount)     AS bill_amount,
       SUM(d.recharge_amount) AS recharge_amount,
       SUM(d.refund_amount)   AS refund_amount,
       SUM(d.net_amount)      AS net_amount,
       SUM(d.doc_cnt)         AS doc_cnt
FROM v_daily_revenue d
GROUP BY DATE_SUB(d.pay_date, INTERVAL WEEKDAY(d.pay_date) DAY);

-- select * from v_weekly_revenue order by week_start desc;

CREATE VIEW v_monthly_revenue
AS
SELECT DATE_FORMAT(d.pay_date, '%Y-%m') AS month,
       SUM(d.bill_amount)     AS bill_amount,
       SUM(d.recharge_amount) AS recharge_amount,
       SUM(d.refund_amount)   AS refund_amount,
       SUM(d.net_amount)      AS net_amount,
       SUM(d.doc_cnt)         AS doc_cnt
FROM v_daily_revenue d
GROUP BY DATE_FORMAT(d.pay_date, '%Y-%m');

-- select * from v_monthly_revenue order by month desc;

DROP VIEW IF EXISTS v_court_rate;
DROP VIEW IF EXISTS v_admin_alert;

CREATE VIEW v_court_rate  -- review requested
AS
SELECT c.court_id,
       c.court_name,
       c.court_loc,
       c.court_basic_p,
       c.court_adv_day,
       GROUP_CONCAT(DISTINCT CONCAT(cr.cost_rule_loop, ' ', cr.cost_starttime, '-', cr.cost_endtime, ' x', cr.cost_ratio)
                    ORDER BY cr.cost_starttime SEPARATOR '; ') AS rate_windows,
       GROUP_CONCAT(DISTINCT CONCAT(dr.dis_rule_loop, ' ', dr.dis_startdate, '~', dr.dis_enddate,
                                    ' ', dr.dis_starttime, '-', dr.dis_endtime)
                    ORDER BY dr.dis_startdate SEPARATOR '; ') AS closed_windows
FROM court c
LEFT JOIN apply_costrule ac    ON ac.court_id = c.court_id
LEFT JOIN costrule cr          ON cr.cost_rule_id = ac.cost_rule_id
LEFT JOIN apply_disablerule ad ON ad.court_id = c.court_id
LEFT JOIN disablerule dr       ON dr.dis_rule_id = ad.dis_rule_id
GROUP BY c.court_id, c.court_name, c.court_loc, c.court_basic_p, c.court_adv_day;

-- select * from v_court_rate;

CREATE VIEW v_admin_alert
AS
	SELECT 'bill_timeout' AS alert_type, alert_id, bill_id AS ref_id, alert_msg, created_at, handled
	  FROM bill_alert WHERE handled = 0
	UNION ALL
	SELECT 'recharge_timeout', alert_id, recharge_id, alert_msg, created_at, handled
	  FROM recharge_alert WHERE handled = 0
	UNION ALL
	SELECT 'reservation_end', alert_id, res_id, alert_msg, created_at, handled
	  FROM resv_alert WHERE handled = 0;

-- select * from v_admin_alert;
