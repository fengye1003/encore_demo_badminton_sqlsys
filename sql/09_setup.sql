USE db_badminton_mgr;

DROP PROCEDURE IF EXISTS setup_install_config;
DROP PROCEDURE IF EXISTS setup_install_seed;
DROP PROCEDURE IF EXISTS setup_reset_demo;

DELIMITER $$

CREATE PROCEDURE setup_install_config()  -- review requested
BEGIN
	DELETE FROM systemconfig;
	
	INSERT INTO systemconfig (sconfig_key, sconfig_value) VALUES
	('sys_ver',         'v1.0'),
	('enable_reg',      'true'),   -- 会员注册
	('enable_reserve',  'true'),   -- 预约下单
	('enable_discount', 'true'),   -- 会员等级折扣
	('enable_ratio',    'true'),   -- 场地倍率（峰谷定价）
	('enable_level_down' , 'true'),
	('enable_tel_change' , 'true'),
	('enable_sms_code_expire' , 'true'),
	('sms_expire_after_sec' , '900'),
	('delay_leveldown' , 'false');
END$$

CREATE PROCEDURE setup_install_seed()  -- review requested
BEGIN
	DELETE FROM bill;
	DELETE FROM recharge;
	DELETE FROM reservation;
	DELETE FROM apply_disablerule;
	DELETE FROM apply_costrule;
	DELETE FROM court;
	DELETE FROM costrule;
	DELETE FROM disablerule;
	DELETE FROM refundrule;
	DELETE FROM guest;
	DELETE FROM guestlevel;
	INSERT INTO guestlevel (lv_id,lv_name,lv_order,lv_discount,lv_min_cost,lv_min_ratio) VALUES
	('L1','普通会员',1,0.00,0,0.000),('L2','银卡会员',2,0.05,200,0.700),
	('L3','金卡会员',3,0.10,600,0.850),('L4','钻石会员',4,0.15,1500,0.950);
	
	INSERT INTO refundrule (rf_rule_id,rf_rule_hour,rf_rule_ratio,rf_rule_msg) VALUES
	('RF48',48,1.00,'提前48小时以上，全额退款'),('RF24',24,0.80,'提前24至48小时，退80%'),
	('RF02',2,0.50,'提前2至24小时，退50%'),('RF00',0,0.00,'不足2小时，不予退款');
	
	INSERT INTO costrule (cost_rule_id,cost_rule_loop,cost_wkmask,cost_startdate,cost_enddate,cost_starttime,cost_endtime,cost_msg,cost_ratio) VALUES
	('K1','daily',NULL,NULL,NULL,'08:00:00','18:00:00','平日白天 基础价',1.00),
	('K2','daily',NULL,NULL,NULL,'18:00:00','22:00:00','平日晚间黄金时段',1.50),
	('K3','weekly',96,'2026-01-01 00:00:00','2026-12-31 23:59:59','08:00:00','22:00:00','周末全天',1.20);
	
	INSERT INTO disablerule (dis_rule_id,dis_rule_loop,dis_wkmask,dis_startdate,dis_enddate,dis_starttime,dis_endtime,dis_reason) VALUES
	('D1','weekly',1,'2026-01-01 00:00:00','2026-12-31 23:59:59','08:00:00','12:00:00','周一上午场地维护'),
	('D2','once',NULL,'2027-02-15 00:00:00','2027-02-21 23:59:59','00:00:00','23:59:59','春节闭馆');
	
	INSERT INTO court (court_id,court_name,court_loc,court_basic_p,court_adv_day,court_mgr) VALUES
	('C01','1号场','体育馆一层东区',40.00,7,'王师傅'),('C02','2号场','体育馆一层东区',40.00,7,'王师傅'),
	('C03','3号场','体育馆二层',30.00,5,'李师傅'),('C04','4号场','体育馆二层',30.00,5,'李师傅'),
	('C05','5号场','VIP馆',45.00,10,'王师傅'),('C06','6号场','体育馆三层',25.00,3,'赵师傅');
	
	INSERT INTO apply_costrule (court_id,cost_rule_id) VALUES
	('C01','K1'),('C01','K2'),('C01','K3'),('C02','K1'),('C02','K2'),('C02','K3'),
	('C03','K1'),('C03','K2'),('C03','K3'),('C04','K1'),('C04','K2'),('C04','K3'),
	('C05','K1'),('C05','K2'),('C05','K3'),('C06','K1'),('C06','K2'),('C06','K3');
	
	INSERT INTO apply_disablerule (court_id,dis_rule_id) VALUES
	('C01','D1'),('C02','D1'),('C03','D1'),
	('C01','D2'),('C02','D2'),('C03','D2'),('C04','D2'),('C05','D2'),('C06','D2');
	
	INSERT INTO guest (g_id,g_name,g_pswd_hash,g_tel,g_balance,g_reg_time,g_status,g_total_cost,g_total_res,g_refund_res,lv_id) VALUES
	(1,'张伟','e10adc3949ba59abbe56e057f20f883e','+8613800000001',500.00,'2026-09-12 10:20:00','normal',0,0,0,'L1'),
	(2,'李娜','e10adc3949ba59abbe56e057f20f883e','+8613800000002',300.00,'2026-09-20 15:30:00','normal',0,0,0,'L1'),
	(3,'王强','e10adc3949ba59abbe56e057f20f883e','+8613800000003',0.00,'2026-10-02 09:10:00','normal',0,0,0,'L1'),
	(4,'赵敏','e10adc3949ba59abbe56e057f20f883e','+8613800000004',1200.00,'2026-08-15 19:40:00','normal',0,0,0,'L1'),
	(5,'陈晨','e10adc3949ba59abbe56e057f20f883e','+8613800000005',80.00,'2026-10-18 14:00:00','suspend',0,0,0,'L1'),
	(6,'刘洋','e10adc3949ba59abbe56e057f20f883e','+8613800000006',2000.00,'2026-07-30 11:00:00','normal',0,0,0,'L1'),
	(7,'孙悦','e10adc3949ba59abbe56e057f20f883e','+8613800000007',0.00,'2026-11-25 20:15:00','normal',0,0,0,'L1'),
	(8,'周涛','e10adc3949ba59abbe56e057f20f883e','+8613800000008',350.00,'2026-10-28 08:50:00','normal',0,0,0,'L1');
	
	INSERT INTO reservation (res_id,res_generate_time,res_time,res_duration,res_status,res_total_costumers,res_msg,g_id,court_id) VALUES
	('R01','2026-11-09 20:00:00','2026-11-10 18:00:00','01:00:00','completed',4,'常规晚间',1,'C01'),
	('R02','2026-11-13 09:00:00','2026-11-15 10:00:00','02:00:00','completed',3,'周末上午',1,'C03'),
	('R03','2026-11-11 21:00:00','2026-11-12 19:00:00','01:00:00','completed',2,'',2,'C02'),
	('R04','2026-11-07 21:00:00','2026-11-08 20:00:00','02:00:00','completed',6,'VIP馆',4,'C05'),
	('R05','2026-11-17 21:00:00','2026-11-18 20:00:00','02:00:00','completed',6,'VIP馆',4,'C05'),
	('R06','2026-11-04 19:00:00','2026-11-05 18:00:00','01:00:00','completed',4,'',6,'C01'),
	('R07','2026-11-19 19:00:00','2026-11-20 18:00:00','01:00:00','completed',4,'',6,'C02'),
	('R08','2026-11-21 10:00:00','2026-11-22 09:00:00','01:00:00','completed',2,'',8,'C04'),
	('R09','2026-11-24 21:00:00','2026-11-25 20:00:00','02:00:00','completed',6,'VIP馆',4,'C05'),
	('R10','2026-11-27 21:00:00','2026-11-28 20:00:00','02:00:00','completed',6,'VIP馆',4,'C05'),
	('R11','2026-11-26 20:00:00','2026-11-27 19:00:00','02:00:00','completed',4,'',6,'C01'),
	('R12','2026-12-01 19:30:00','2026-12-03 19:00:00','01:00:00','reserved',4,'',1,'C01'),
	('R13','2026-12-02 10:00:00','2026-12-04 10:00:00','02:00:00','reserved',3,'',2,'C03'),
	('R14','2026-12-02 20:00:00','2026-12-05 20:00:00','01:00:00','reserved',4,'',6,'C01'),
	('R15','2026-12-02 15:30:00','2026-12-06 15:00:00','02:00:00','reserved',6,'',4,'C02'),
	('R16','2026-11-27 18:30:00','2026-12-08 18:00:00','01:00:00','canceled',4,'临时出差',1,'C02'),
	('R17','2026-11-28 19:10:00','2026-12-09 19:00:00','01:00:00','canceled',2,'预约错场地',2,'C04'),
	('R18','2026-12-10 17:10:00','2026-12-10 18:00:00','01:00:00','canceled',4,'临时有事',6,'C01'),
	('R19','2026-12-02 16:00:00','2026-12-07 16:00:00','01:00:00','await',2,'待支付',7,'C06');
	
	INSERT INTO bill (bill_id,bill_ori_cost,bill_feex_ss,bill_disc_ss,bill_needpay,bill_paid,bill_status,bill_refund_t,bill_refund_p,rf_rule_id,bill_payment,bill_paytime,bill_msg,res_id) VALUES
	('B01',40.00,1.50,0.00,60.00,60.00,'paid',NULL,0.00,NULL,'wechat','2026-11-09 20:05:00','','R01'),
	('B02',60.00,1.20,0.00,72.00,72.00,'paid',NULL,0.00,NULL,'alipay','2026-11-13 09:06:00','','R02'),
	('B03',40.00,1.50,0.00,60.00,60.00,'paid',NULL,0.00,NULL,'wechat','2026-11-11 21:03:00','','R03'),
	('B04',90.00,1.50,0.05,128.25,128.25,'paid',NULL,0.00,NULL,'balance','2026-11-07 21:02:00','','R04'),
	('B05',90.00,1.50,0.05,128.25,128.25,'paid',NULL,0.00,NULL,'balance','2026-11-17 21:02:00','','R05'),
	('B06',40.00,1.50,0.05,57.00,57.00,'paid',NULL,0.00,NULL,'wechat','2026-11-04 19:04:00','','R06'),
	('B07',40.00,1.50,0.05,57.00,57.00,'paid',NULL,0.00,NULL,'wechat','2026-11-19 19:02:00','','R07'),
	('B08',30.00,1.20,0.00,36.00,36.00,'paid',NULL,0.00,NULL,'alipay','2026-11-21 10:03:00','','R08'),
	('B09',90.00,1.50,0.05,128.25,128.25,'paid',NULL,0.00,NULL,'balance','2026-11-24 21:02:00','','R09'),
	('B10',90.00,1.50,0.05,128.25,128.25,'paid',NULL,0.00,NULL,'balance','2026-11-27 21:02:00','','R10'),
	('B11',80.00,1.50,0.05,114.00,114.00,'paid',NULL,0.00,NULL,'wechat','2026-11-26 20:04:00','','R11'),
	('B12',40.00,1.50,0.00,60.00,60.00,'paid',NULL,0.00,NULL,'wechat','2026-12-01 19:32:00','','R12'),
	('B13',60.00,1.00,0.00,60.00,60.00,'paid',NULL,0.00,NULL,'alipay','2026-12-02 10:02:00','','R13'),
	('B14',40.00,1.50,0.05,57.00,57.00,'paid',NULL,0.00,NULL,'wechat','2026-12-02 20:03:00','','R14'),
	('B15',80.00,1.20,0.05,91.20,91.20,'paid',NULL,0.00,NULL,'balance','2026-12-02 15:33:00','','R15'),
	('B16',40.00,1.50,0.00,60.00,60.00,'refunded','2026-12-01 10:00:00',1.00,'RF48','wechat','2026-11-27 18:35:00','提前7天取消，全额退','R16'),
	('B17',30.00,1.50,0.00,45.00,45.00,'refunded','2026-12-09 07:00:00',0.50,'RF02','alipay','2026-11-28 19:12:00','提前12小时取消，退50%','R17'),
	('B18',40.00,1.50,0.05,57.00,57.00,'paid','2026-12-10 17:10:00',0.00,'RF00','wechat','2026-12-10 17:12:00','开场前50分钟取消，不退款','R18'),
	('B19',25.00,1.00,0.00,25.00,0.00,'await',NULL,0.00,NULL,NULL,NULL,'待支付','R19');
	
	UPDATE bill SET bill_refund_amt = ROUND(bill_paid * bill_refund_p, 2);
	
	UPDATE guest g
	SET g_total_res = (SELECT COUNT(*) FROM bill b JOIN reservation r ON b.res_id = r.res_id
	                   WHERE r.g_id = g.g_id AND b.bill_status IN ('paid','refunded')),
	    g_refund_res = (SELECT COUNT(*) FROM bill b JOIN reservation r ON b.res_id = r.res_id
	                    WHERE r.g_id = g.g_id AND b.bill_status IN ('paid','refunded')
	                      AND b.bill_refund_p > 0),
	    g_total_cost = (SELECT IFNULL(SUM(b.bill_paid * (1 - b.bill_refund_p)),0)
	                    FROM bill b JOIN reservation r ON b.res_id = r.res_id
	                    WHERE r.g_id = g.g_id AND b.bill_status IN ('paid','refunded'));
	
	CREATE TEMPORARY TABLE tmp_lv AS
	SELECT g.g_id,
	       (SELECT l.lv_id FROM guestlevel l
	         WHERE l.lv_min_cost <= g.g_total_cost
	           AND l.lv_min_ratio <= IF(g.g_total_res = 0, 1, (g.g_total_res - g.g_refund_res) / g.g_total_res)
	         ORDER BY l.lv_order DESC LIMIT 1) AS lv_id
	FROM guest g;
	UPDATE guest g JOIN tmp_lv t ON t.g_id = g.g_id SET g.lv_id = t.lv_id;
	DROP TEMPORARY TABLE tmp_lv;
END$$

CREATE PROCEDURE setup_reset_demo(  -- review requested
	OUT p_code INT,
	OUT p_msg  VARCHAR(128))
BEGIN
	SET FOREIGN_KEY_CHECKS = 0;
	TRUNCATE TABLE bill;
	TRUNCATE TABLE recharge;
	TRUNCATE TABLE reservation;
	TRUNCATE TABLE apply_costrule;
	TRUNCATE TABLE apply_disablerule;
	TRUNCATE TABLE court;
	TRUNCATE TABLE costrule;
	TRUNCATE TABLE disablerule;
	TRUNCATE TABLE refundrule;
	TRUNCATE TABLE guest;
	TRUNCATE TABLE guestlevel;
	SET FOREIGN_KEY_CHECKS = 1;
	CALL setup_install_config();
	CALL setup_install_seed();
	SET p_code = 200;
	SET p_msg  = CONCAT('reset done, guests=', (SELECT COUNT(*) FROM guest),
	                    ', reservations=', (SELECT COUNT(*) FROM reservation));
END$$

DELIMITER ;