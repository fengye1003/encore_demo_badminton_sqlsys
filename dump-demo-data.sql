-- dump-demo-data.sql
-- 示例数据的纯数据快照，可对已建好结构的库重复执行。
-- 用法：mysql -h <host> -P <port> -u <user> -p <dump-demo-data.sql>

SET NAMES utf8mb4;
USE db_badminton_mgr;
SET FOREIGN_KEY_CHECKS = 0;

DELETE FROM bill_alert;
DELETE FROM recharge_alert;
DELETE FROM resv_alert;
DELETE FROM bill;
DELETE FROM recharge;
DELETE FROM reservation;
DELETE FROM apply_costrule;
DELETE FROM apply_disablerule;
DELETE FROM court;
DELETE FROM costrule;
DELETE FROM disablerule;
DELETE FROM refundrule;
DELETE FROM guest;
DELETE FROM guestlevel;
DELETE FROM systemconfig;
SET FOREIGN_KEY_CHECKS = 1;


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

LOCK TABLES `apply_costrule` WRITE;
/*!40000 ALTER TABLE `apply_costrule` DISABLE KEYS */;
INSERT INTO `apply_costrule` (`court_id`, `cost_rule_id`) VALUES ('C01','K1'),('C02','K1'),('C03','K1'),('C04','K1'),('C05','K1'),('C06','K1'),('C01','K2'),('C02','K2'),('C03','K2'),('C04','K2'),('C05','K2'),('C06','K2'),('C01','K3'),('C02','K3'),('C03','K3'),('C04','K3'),('C05','K3'),('C06','K3');
/*!40000 ALTER TABLE `apply_costrule` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `apply_disablerule` WRITE;
/*!40000 ALTER TABLE `apply_disablerule` DISABLE KEYS */;
INSERT INTO `apply_disablerule` (`court_id`, `dis_rule_id`) VALUES ('C01','D1'),('C02','D1'),('C03','D1'),('C01','D2'),('C02','D2'),('C03','D2'),('C04','D2'),('C05','D2'),('C06','D2');
/*!40000 ALTER TABLE `apply_disablerule` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `bill` WRITE;
/*!40000 ALTER TABLE `bill` DISABLE KEYS */;
INSERT INTO `bill` (`bill_id`, `bill_admin_cancel`, `bill_ori_cost`, `bill_feex_ss`, `bill_disc_ss`, `bill_needpay`, `bill_paid`, `bill_status`, `bill_refund_t`, `bill_refund_p`, `bill_refund_amt`, `rf_rule_id`, `bill_payment`, `bill_paytime`, `bill_msg`, `res_id`) VALUES ('B01',0,40.00,1.5,0,60.00,60.00,'paid',NULL,0.00,0.00,NULL,'wechat','2026-11-09 12:05:00','','R01'),('B02',0,60.00,1.2,0,72.00,72.00,'paid',NULL,0.00,0.00,NULL,'alipay','2026-11-13 01:06:00','','R02'),('B03',0,40.00,1.5,0,60.00,60.00,'paid',NULL,0.00,0.00,NULL,'wechat','2026-11-11 13:03:00','','R03'),('B04',0,90.00,1.5,0.05,128.25,128.25,'paid',NULL,0.00,0.00,NULL,'balance','2026-11-07 13:02:00','','R04'),('B05',0,90.00,1.5,0.05,128.25,128.25,'paid',NULL,0.00,0.00,NULL,'balance','2026-11-17 13:02:00','','R05'),('B06',0,40.00,1.5,0.05,57.00,57.00,'paid',NULL,0.00,0.00,NULL,'wechat','2026-11-04 11:04:00','','R06'),('B07',0,40.00,1.5,0.05,57.00,57.00,'paid',NULL,0.00,0.00,NULL,'wechat','2026-11-19 11:02:00','','R07'),('B08',0,30.00,1.2,0,36.00,36.00,'paid',NULL,0.00,0.00,NULL,'alipay','2026-11-21 02:03:00','','R08'),('B09',0,90.00,1.5,0.05,128.25,128.25,'paid',NULL,0.00,0.00,NULL,'balance','2026-11-24 13:02:00','','R09'),('B10',0,90.00,1.5,0.05,128.25,128.25,'paid',NULL,0.00,0.00,NULL,'balance','2026-11-27 13:02:00','','R10'),('B11',0,80.00,1.5,0.05,114.00,114.00,'paid',NULL,0.00,0.00,NULL,'wechat','2026-11-26 12:04:00','','R11'),('B12',0,40.00,1.5,0,60.00,60.00,'paid',NULL,0.00,0.00,NULL,'wechat','2026-12-01 11:32:00','','R12'),('B13',0,60.00,1,0,60.00,60.00,'paid',NULL,0.00,0.00,NULL,'alipay','2026-12-02 02:02:00','','R13'),('B14',0,40.00,1.5,0.05,57.00,57.00,'paid',NULL,0.00,0.00,NULL,'wechat','2026-12-02 12:03:00','','R14'),('B15',0,80.00,1.2,0.05,91.20,91.20,'paid',NULL,0.00,0.00,NULL,'balance','2026-12-02 07:33:00','','R15'),('B16',0,40.00,1.5,0,60.00,60.00,'refunded','2026-12-01 02:00:00',1.00,60.00,'RF48','wechat','2026-11-27 10:35:00','提前7天取消，全额退','R16'),('B17',0,30.00,1.5,0,45.00,45.00,'refunded','2026-12-08 23:00:00',0.50,22.50,'RF02','alipay','2026-11-28 11:12:00','提前12小时取消，退50%','R17'),('B18',0,40.00,1.5,0.05,57.00,57.00,'paid','2026-12-10 09:10:00',0.00,0.00,'RF00','wechat','2026-12-10 09:12:00','开场前50分钟取消，不退款','R18'),('B19',0,25.00,1,0,25.00,0.00,'canceled',NULL,0.00,0.00,NULL,NULL,NULL,'待支付','R19');
/*!40000 ALTER TABLE `bill` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `bill_alert` WRITE;
/*!40000 ALTER TABLE `bill_alert` DISABLE KEYS */;
/*!40000 ALTER TABLE `bill_alert` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `costrule` WRITE;
/*!40000 ALTER TABLE `costrule` DISABLE KEYS */;
INSERT INTO `costrule` (`cost_rule_id`, `cost_rule_loop`, `cost_wkmask`, `cost_startdate`, `cost_enddate`, `cost_starttime`, `cost_endtime`, `cost_msg`, `cost_ratio`) VALUES ('K1','daily',NULL,NULL,NULL,'08:00:00','18:00:00','平日白天 基础价',1),('K2','daily',NULL,NULL,NULL,'18:00:00','22:00:00','平日晚间黄金时段',1.5),('K3','weekly',96,'2026-01-01 00:00:00','2026-12-31 23:59:59','08:00:00','22:00:00','周末全天',1.2);
/*!40000 ALTER TABLE `costrule` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `court` WRITE;
/*!40000 ALTER TABLE `court` DISABLE KEYS */;
INSERT INTO `court` (`court_id`, `court_name`, `court_loc`, `court_basic_p`, `court_adv_day`, `court_mgr`) VALUES ('C01','1号场','体育馆一层东区',40.00,7,'王师傅'),('C02','2号场','体育馆一层东区',40.00,7,'王师傅'),('C03','3号场','体育馆二层',30.00,5,'李师傅'),('C04','4号场','体育馆二层',30.00,5,'李师傅'),('C05','5号场','VIP馆',45.00,10,'王师傅'),('C06','6号场','体育馆三层',25.00,3,'赵师傅');
/*!40000 ALTER TABLE `court` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `disablerule` WRITE;
/*!40000 ALTER TABLE `disablerule` DISABLE KEYS */;
INSERT INTO `disablerule` (`dis_rule_id`, `dis_rule_loop`, `dis_wkmask`, `dis_startdate`, `dis_enddate`, `dis_starttime`, `dis_endtime`, `dis_reason`) VALUES ('D1','weekly',1,'2026-01-01 00:00:00','2026-12-31 23:59:59','08:00:00','12:00:00','周一上午场地维护'),('D2','once',NULL,'2027-02-15 00:00:00','2027-02-21 23:59:59','00:00:00','23:59:59','春节闭馆');
/*!40000 ALTER TABLE `disablerule` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `guest` WRITE;
/*!40000 ALTER TABLE `guest` DISABLE KEYS */;
INSERT INTO `guest` (`g_id`, `g_name`, `g_pswd_hash`, `g_api_token`, `g_sms_token`, `g_sms_req_t`, `g_tel`, `g_balance`, `g_reg_time`, `g_status`, `g_total_cost`, `g_total_res`, `g_refund_res`, `lv_id`, `g_lv_floor`) VALUES (1,'张伟','e10adc3949ba59abbe56e057f20f883e',NULL,NULL,'2026-12-04 03:36:41','+8613800000001',541.80,'2026-09-12 02:20:00','normal',226.75,6,2,'L1',0),(2,'李娜','e10adc3949ba59abbe56e057f20f883e',NULL,NULL,'2026-12-04 03:36:41','+8613800000002',300.00,'2026-09-20 07:30:00','normal',142.50,3,1,'L1',0),(3,'王强','e10adc3949ba59abbe56e057f20f883e',NULL,NULL,'2026-12-04 03:36:41','+8613800000003',0.00,'2026-10-02 01:10:00','normal',0.00,0,0,'L1',0),(4,'赵敏','e10adc3949ba59abbe56e057f20f883e',NULL,NULL,'2026-12-04 03:36:41','+8613800000004',1200.00,'2026-08-15 11:40:00','normal',604.20,5,0,'L3',0),(5,'陈晨','e10adc3949ba59abbe56e057f20f883e',NULL,NULL,'2026-12-04 03:36:41','+8613800000005',80.00,'2026-10-18 06:00:00','suspend',0.00,0,0,'L1',0),(6,'刘洋','e10adc3949ba59abbe56e057f20f883e',NULL,NULL,'2026-12-04 03:36:41','+8613800000006',2000.00,'2026-07-30 03:00:00','normal',342.00,5,0,'L2',0),(7,'孙悦','e10adc3949ba59abbe56e057f20f883e',NULL,NULL,'2026-12-04 03:36:41','+8613800000007',0.00,'2026-11-25 12:15:00','normal',0.00,0,0,'L1',0),(8,'周涛','e10adc3949ba59abbe56e057f20f883e',NULL,NULL,'2026-12-04 03:36:41','+8613800000008',350.00,'2026-10-28 00:50:00','normal',36.00,1,0,'L1',0);
/*!40000 ALTER TABLE `guest` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `guestlevel` WRITE;
/*!40000 ALTER TABLE `guestlevel` DISABLE KEYS */;
INSERT INTO `guestlevel` (`lv_id`, `lv_name`, `lv_order`, `lv_type`, `lv_discount`, `lv_min_cost`, `lv_min_ratio`) VALUES ('L1','普通会员',1,'auto',0.00,0.00,0),('L2','银卡会员',2,'auto',0.05,200.00,0.7),('L3','金卡会员',3,'auto',0.10,600.00,0.85),('L4','钻石会员',4,'auto',0.15,1500.00,0.95);
/*!40000 ALTER TABLE `guestlevel` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `recharge` WRITE;
/*!40000 ALTER TABLE `recharge` DISABLE KEYS */;
/*!40000 ALTER TABLE `recharge` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `recharge_alert` WRITE;
/*!40000 ALTER TABLE `recharge_alert` DISABLE KEYS */;
/*!40000 ALTER TABLE `recharge_alert` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `refundrule` WRITE;
/*!40000 ALTER TABLE `refundrule` DISABLE KEYS */;
INSERT INTO `refundrule` (`rf_rule_id`, `rf_rule_hour`, `rf_rule_ratio`, `rf_rule_msg`) VALUES ('RF00',0,0,'不足2小时，不予退款'),('RF02',2,0.5,'提前2至24小时，退50%'),('RF24',24,0.8,'提前24至48小时，退80%'),('RF48',48,1,'提前48小时以上，全额退款');
/*!40000 ALTER TABLE `refundrule` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `reservation` WRITE;
/*!40000 ALTER TABLE `reservation` DISABLE KEYS */;
INSERT INTO `reservation` (`res_id`, `res_generate_time`, `res_time`, `res_duration`, `res_status`, `res_total_costumers`, `res_msg`, `g_id`, `court_id`) VALUES ('R01','2026-11-09 12:00:00','2026-11-10 10:00:00','01:00:00','completed',4,'常规晚间',1,'C01'),('R02','2026-11-13 01:00:00','2026-11-15 02:00:00','02:00:00','completed',3,'周末上午',1,'C03'),('R03','2026-11-11 13:00:00','2026-11-12 11:00:00','01:00:00','completed',2,'',2,'C02'),('R04','2026-11-07 13:00:00','2026-11-08 12:00:00','02:00:00','completed',6,'VIP馆',4,'C05'),('R05','2026-11-17 13:00:00','2026-11-18 12:00:00','02:00:00','completed',6,'VIP馆',4,'C05'),('R06','2026-11-04 11:00:00','2026-11-05 10:00:00','01:00:00','completed',4,'',6,'C01'),('R07','2026-11-19 11:00:00','2026-11-20 10:00:00','01:00:00','completed',4,'',6,'C02'),('R08','2026-11-21 02:00:00','2026-11-22 01:00:00','01:00:00','completed',2,'',8,'C04'),('R09','2026-11-24 13:00:00','2026-11-25 12:00:00','02:00:00','completed',6,'VIP馆',4,'C05'),('R10','2026-11-27 13:00:00','2026-11-28 12:00:00','02:00:00','completed',6,'VIP馆',4,'C05'),('R11','2026-11-26 12:00:00','2026-11-27 11:00:00','02:00:00','completed',4,'',6,'C01'),('R12','2026-12-01 11:30:00','2026-12-03 11:00:00','01:00:00','reserved',4,'',1,'C01'),('R13','2026-12-02 02:00:00','2026-12-04 02:00:00','02:00:00','reserved',3,'',2,'C03'),('R14','2026-12-02 12:00:00','2026-12-05 12:00:00','01:00:00','reserved',4,'',6,'C01'),('R15','2026-12-02 07:30:00','2026-12-06 07:00:00','02:00:00','reserved',6,'',4,'C02'),('R16','2026-11-27 10:30:00','2026-12-08 10:00:00','01:00:00','canceled',4,'临时出差',1,'C02'),('R17','2026-11-28 11:10:00','2026-12-09 11:00:00','01:00:00','canceled',2,'预约错场地',2,'C04'),('R18','2026-12-10 09:10:00','2026-12-10 10:00:00','01:00:00','canceled',4,'临时有事',6,'C01'),('R19','2026-12-02 08:00:00','2026-12-07 08:00:00','01:00:00','canceled',2,'待支付',7,'C06');
/*!40000 ALTER TABLE `reservation` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `resv_alert` WRITE;
/*!40000 ALTER TABLE `resv_alert` DISABLE KEYS */;
INSERT INTO `resv_alert` (`alert_id`, `res_id`, `alert_msg`, `created_at`, `handled`) VALUES (1,'R12','预约已结束 1672 分钟，待确认离场','2026-12-04 23:52:07',0),(2,'R13','预约已结束 712 分钟，待确认离场','2026-12-04 23:52:07',0);
/*!40000 ALTER TABLE `resv_alert` ENABLE KEYS */;
UNLOCK TABLES;

LOCK TABLES `systemconfig` WRITE;
/*!40000 ALTER TABLE `systemconfig` DISABLE KEYS */;
INSERT INTO `systemconfig` (`sconfig_key`, `sconfig_value`) VALUES ('bill_timeout_min','30'),('bill_warn_lead_min','10'),('delay_leveldown','false'),('enable_discount','true'),('enable_level_down','true'),('enable_ratio','true'),('enable_reg','true'),('enable_reserve','true'),('enable_sms_code_expire','true'),('enable_tel_change','true'),('recharge_timeout_min','30'),('sms_expire_after_sec','900'),('sys_ver','v1.0');
/*!40000 ALTER TABLE `systemconfig` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

