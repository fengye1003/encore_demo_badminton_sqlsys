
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

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `db_badminton_mgr` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;

USE `db_badminton_mgr`;
DROP TABLE IF EXISTS `apply_costrule`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `apply_costrule` (
  `court_id` varchar(64) NOT NULL,
  `cost_rule_id` varchar(64) NOT NULL,
  PRIMARY KEY (`court_id`,`cost_rule_id`),
  KEY `fk_ac_rule` (`cost_rule_id`),
  CONSTRAINT `fk_ac_court` FOREIGN KEY (`court_id`) REFERENCES `court` (`court_id`),
  CONSTRAINT `fk_ac_rule` FOREIGN KEY (`cost_rule_id`) REFERENCES `costrule` (`cost_rule_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `apply_costrule` WRITE;
/*!40000 ALTER TABLE `apply_costrule` DISABLE KEYS */;
INSERT INTO `apply_costrule` VALUES ('C01','K1'),('C02','K1'),('C03','K1'),('C04','K1'),('C05','K1'),('C06','K1'),('C01','K2'),('C02','K2'),('C03','K2'),('C04','K2'),('C05','K2'),('C06','K2'),('C01','K3'),('C02','K3'),('C03','K3'),('C04','K3'),('C05','K3'),('C06','K3');
/*!40000 ALTER TABLE `apply_costrule` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `apply_disablerule`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `apply_disablerule` (
  `court_id` varchar(64) NOT NULL,
  `dis_rule_id` varchar(64) NOT NULL,
  PRIMARY KEY (`court_id`,`dis_rule_id`),
  KEY `fk_ad_rule` (`dis_rule_id`),
  CONSTRAINT `fk_ad_court` FOREIGN KEY (`court_id`) REFERENCES `court` (`court_id`),
  CONSTRAINT `fk_ad_rule` FOREIGN KEY (`dis_rule_id`) REFERENCES `disablerule` (`dis_rule_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `apply_disablerule` WRITE;
/*!40000 ALTER TABLE `apply_disablerule` DISABLE KEYS */;
INSERT INTO `apply_disablerule` VALUES ('C01','D1'),('C02','D1'),('C03','D1'),('C01','D2'),('C02','D2'),('C03','D2'),('C04','D2'),('C05','D2'),('C06','D2');
/*!40000 ALTER TABLE `apply_disablerule` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `bill`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `bill` (
  `bill_id` varchar(64) NOT NULL,
  `bill_admin_cancel` tinyint(1) NOT NULL DEFAULT '0',
  `bill_ori_cost` decimal(10,2) NOT NULL,
  `bill_feex_ss` double NOT NULL DEFAULT '1',
  `bill_disc_ss` double NOT NULL DEFAULT '0',
  `bill_needpay` decimal(10,2) NOT NULL,
  `bill_paid` decimal(10,2) NOT NULL DEFAULT '0.00',
  `bill_status` enum('await','paid','refunded','to_refund') NOT NULL DEFAULT 'await',
  `bill_refund_t` timestamp NULL DEFAULT NULL,
  `bill_refund_p` decimal(10,2) NOT NULL DEFAULT '0.00',
  `bill_refund_amt` decimal(10,2) NOT NULL DEFAULT '0.00',
  `rf_rule_id` varchar(64) DEFAULT NULL,
  `bill_payment` varchar(128) DEFAULT NULL,
  `bill_paytime` timestamp NULL DEFAULT NULL,
  `bill_msg` varchar(256) DEFAULT NULL,
  `res_id` varchar(64) NOT NULL,
  PRIMARY KEY (`bill_id`),
  UNIQUE KEY `uk_bill_res` (`res_id`),
  KEY `idx_bill_status` (`bill_status`),
  KEY `fk_bill_rf` (`rf_rule_id`),
  KEY `idx_bill_paytime` (`bill_paytime`),
  CONSTRAINT `fk_bill_res` FOREIGN KEY (`res_id`) REFERENCES `reservation` (`res_id`),
  CONSTRAINT `fk_bill_rf` FOREIGN KEY (`rf_rule_id`) REFERENCES `refundrule` (`rf_rule_id`),
  CONSTRAINT `bill_chk_1` CHECK ((`bill_ori_cost` >= 0)),
  CONSTRAINT `bill_chk_2` CHECK ((`bill_feex_ss` > 0)),
  CONSTRAINT `bill_chk_3` CHECK (((`bill_disc_ss` >= 0) and (`bill_disc_ss` <= 1))),
  CONSTRAINT `bill_chk_4` CHECK ((`bill_needpay` >= 0)),
  CONSTRAINT `bill_chk_5` CHECK ((`bill_paid` >= 0)),
  CONSTRAINT `bill_chk_6` CHECK (((`bill_refund_p` >= 0) and (`bill_refund_p` <= 1))),
  CONSTRAINT `bill_chk_7` CHECK ((`bill_refund_amt` >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `bill` WRITE;
/*!40000 ALTER TABLE `bill` DISABLE KEYS */;
INSERT INTO `bill` VALUES ('B01',0,40.00,1.5,0,60.00,60.00,'paid',NULL,0.00,0.00,NULL,'wechat','2026-11-09 12:05:00','','R01'),('B02',0,60.00,1.2,0,72.00,72.00,'paid',NULL,0.00,0.00,NULL,'alipay','2026-11-13 01:06:00','','R02'),('B03',0,40.00,1.5,0,60.00,60.00,'paid',NULL,0.00,0.00,NULL,'wechat','2026-11-11 13:03:00','','R03'),('B04',0,90.00,1.5,0.05,128.25,128.25,'paid',NULL,0.00,0.00,NULL,'balance','2026-11-07 13:02:00','','R04'),('B05',0,90.00,1.5,0.05,128.25,128.25,'paid',NULL,0.00,0.00,NULL,'balance','2026-11-17 13:02:00','','R05'),('B06',0,40.00,1.5,0.05,57.00,57.00,'paid',NULL,0.00,0.00,NULL,'wechat','2026-11-04 11:04:00','','R06'),('B07',0,40.00,1.5,0.05,57.00,57.00,'paid',NULL,0.00,0.00,NULL,'wechat','2026-11-19 11:02:00','','R07'),('B08',0,30.00,1.2,0,36.00,36.00,'paid',NULL,0.00,0.00,NULL,'alipay','2026-11-21 02:03:00','','R08'),('B09',0,90.00,1.5,0.05,128.25,128.25,'paid',NULL,0.00,0.00,NULL,'balance','2026-11-24 13:02:00','','R09'),('B10',0,90.00,1.5,0.05,128.25,128.25,'paid',NULL,0.00,0.00,NULL,'balance','2026-11-27 13:02:00','','R10'),('B11',0,80.00,1.5,0.05,114.00,114.00,'paid',NULL,0.00,0.00,NULL,'wechat','2026-11-26 12:04:00','','R11'),('B12',0,40.00,1.5,0,60.00,60.00,'paid',NULL,0.00,0.00,NULL,'wechat','2026-12-01 11:32:00','','R12'),('B13',0,60.00,1,0,60.00,60.00,'paid',NULL,0.00,0.00,NULL,'alipay','2026-12-02 02:02:00','','R13'),('B14',0,40.00,1.5,0.05,57.00,57.00,'paid',NULL,0.00,0.00,NULL,'wechat','2026-12-02 12:03:00','','R14'),('B15',0,80.00,1.2,0.05,91.20,91.20,'paid',NULL,0.00,0.00,NULL,'balance','2026-12-02 07:33:00','','R15'),('B16',0,40.00,1.5,0,60.00,60.00,'refunded','2026-12-01 02:00:00',1.00,60.00,'RF48','wechat','2026-11-27 10:35:00','提前7天取消，全额退','R16'),('B17',0,30.00,1.5,0,45.00,45.00,'refunded','2026-12-08 23:00:00',0.50,22.50,'RF02','alipay','2026-11-28 11:12:00','提前12小时取消，退50%','R17'),('B18',0,40.00,1.5,0.05,57.00,57.00,'paid','2026-12-10 09:10:00',0.00,0.00,'RF00','wechat','2026-12-10 09:12:00','开场前50分钟取消，不退款','R18'),('B19',0,25.00,1,0,25.00,0.00,'await',NULL,0.00,0.00,NULL,NULL,NULL,'待支付','R19');
/*!40000 ALTER TABLE `bill` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `costrule`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `costrule` (
  `cost_rule_id` varchar(64) NOT NULL,
  `cost_rule_loop` enum('once','daily','weekly','monthly','yearly') NOT NULL DEFAULT 'daily',
  `cost_wkmask` int DEFAULT NULL,
  `cost_startdate` date DEFAULT NULL,
  `cost_enddate` date DEFAULT NULL,
  `cost_starttime` time DEFAULT NULL,
  `cost_endtime` time DEFAULT NULL,
  `cost_msg` varchar(256) DEFAULT NULL,
  `cost_ratio` double NOT NULL DEFAULT '1',
  PRIMARY KEY (`cost_rule_id`),
  CONSTRAINT `costrule_chk_1` CHECK ((`cost_wkmask` between 0 and 127)),
  CONSTRAINT `costrule_chk_2` CHECK ((`cost_ratio` > 0)),
  CONSTRAINT `costrule_chk_3` CHECK (((`cost_enddate` is null) or (`cost_startdate` is null) or (`cost_enddate` >= `cost_startdate`))),
  CONSTRAINT `costrule_chk_4` CHECK (((`cost_endtime` is null) or (`cost_starttime` is null) or (`cost_endtime` > `cost_starttime`)))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `costrule` WRITE;
/*!40000 ALTER TABLE `costrule` DISABLE KEYS */;
INSERT INTO `costrule` VALUES ('K1','daily',NULL,NULL,NULL,'08:00:00','18:00:00','平日白天 基础价',1),('K2','daily',NULL,NULL,NULL,'18:00:00','22:00:00','平日晚间黄金时段',1.5),('K3','weekly',96,'2026-01-01','2026-12-31','08:00:00','22:00:00','周末全天',1.2);
/*!40000 ALTER TABLE `costrule` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `court`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `court` (
  `court_id` varchar(64) NOT NULL,
  `court_name` varchar(256) NOT NULL,
  `court_loc` varchar(256) DEFAULT NULL,
  `court_basic_p` decimal(10,2) NOT NULL,
  `court_adv_day` int NOT NULL DEFAULT '7',
  `court_mgr` varchar(256) DEFAULT NULL,
  PRIMARY KEY (`court_id`),
  CONSTRAINT `court_chk_1` CHECK ((`court_basic_p` >= 0)),
  CONSTRAINT `court_chk_2` CHECK ((`court_adv_day` >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `court` WRITE;
/*!40000 ALTER TABLE `court` DISABLE KEYS */;
INSERT INTO `court` VALUES ('C01','1号场','体育馆一层东区',40.00,7,'王师傅'),('C02','2号场','体育馆一层东区',40.00,7,'王师傅'),('C03','3号场','体育馆二层',30.00,5,'李师傅'),('C04','4号场','体育馆二层',30.00,5,'李师傅'),('C05','5号场','VIP馆',45.00,10,'王师傅'),('C06','6号场','体育馆三层',25.00,3,'赵师傅');
/*!40000 ALTER TABLE `court` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `disablerule`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `disablerule` (
  `dis_rule_id` varchar(64) NOT NULL,
  `dis_rule_loop` enum('once','daily','weekly','monthly','yearly') NOT NULL DEFAULT 'once',
  `dis_wkmask` int DEFAULT NULL,
  `dis_startdate` date DEFAULT NULL,
  `dis_enddate` date DEFAULT NULL,
  `dis_starttime` time DEFAULT NULL,
  `dis_endtime` time DEFAULT NULL,
  `dis_reason` varchar(256) DEFAULT NULL,
  PRIMARY KEY (`dis_rule_id`),
  CONSTRAINT `disablerule_chk_1` CHECK ((`dis_wkmask` between 0 and 127)),
  CONSTRAINT `disablerule_chk_2` CHECK (((`dis_enddate` is null) or (`dis_startdate` is null) or (`dis_enddate` >= `dis_startdate`))),
  CONSTRAINT `disablerule_chk_3` CHECK (((`dis_endtime` is null) or (`dis_starttime` is null) or (`dis_endtime` > `dis_starttime`)))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `disablerule` WRITE;
/*!40000 ALTER TABLE `disablerule` DISABLE KEYS */;
INSERT INTO `disablerule` VALUES ('D1','weekly',1,'2026-01-01','2026-12-31','08:00:00','12:00:00','周一上午场地维护'),('D2','once',NULL,'2027-02-15','2027-02-21','00:00:00','23:59:59','春节闭馆');
/*!40000 ALTER TABLE `disablerule` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `guest`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `guest` (
  `g_id` int NOT NULL AUTO_INCREMENT,
  `g_name` varchar(256) NOT NULL,
  `g_pswd_hash` varchar(256) NOT NULL,
  `g_api_token` varchar(64) DEFAULT NULL,
  `g_sms_token` varchar(64) DEFAULT NULL,
  `g_sms_req_t` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `g_tel` varchar(32) NOT NULL,
  `g_balance` decimal(10,2) NOT NULL DEFAULT '0.00',
  `g_reg_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `g_status` enum('normal','suspend') NOT NULL DEFAULT 'normal',
  `g_total_cost` decimal(10,2) NOT NULL DEFAULT '0.00',
  `g_total_res` int NOT NULL DEFAULT '0',
  `g_refund_res` int NOT NULL DEFAULT '0',
  `lv_id` varchar(64) NOT NULL,
  PRIMARY KEY (`g_id`),
  UNIQUE KEY `uk_guest_tel` (`g_tel`),
  UNIQUE KEY `uk_guest_token` (`g_api_token`),
  KEY `fk_guest_lv` (`lv_id`),
  CONSTRAINT `fk_guest_lv` FOREIGN KEY (`lv_id`) REFERENCES `guestlevel` (`lv_id`),
  CONSTRAINT `guest_chk_1` CHECK ((`g_balance` >= 0)),
  CONSTRAINT `guest_chk_2` CHECK ((`g_total_cost` >= 0)),
  CONSTRAINT `guest_chk_3` CHECK ((`g_total_res` >= 0)),
  CONSTRAINT `guest_chk_4` CHECK ((`g_refund_res` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `guest` WRITE;
/*!40000 ALTER TABLE `guest` DISABLE KEYS */;
INSERT INTO `guest` VALUES (1,'张伟','e10adc3949ba59abbe56e057f20f883e',NULL,NULL,'2026-12-02 16:33:18','+8613800000001',500.00,'2026-09-12 02:20:00','normal',192.00,4,1,'L1'),(2,'李娜','e10adc3949ba59abbe56e057f20f883e',NULL,NULL,'2026-12-02 16:16:11','+8613800000002',300.00,'2026-09-20 07:30:00','normal',142.50,3,1,'L1'),(3,'王强','e10adc3949ba59abbe56e057f20f883e',NULL,NULL,'2026-12-02 16:16:11','+8613800000003',0.00,'2026-10-02 01:10:00','normal',0.00,0,0,'L1'),(4,'赵敏','e10adc3949ba59abbe56e057f20f883e',NULL,NULL,'2026-12-02 16:16:11','+8613800000004',1200.00,'2026-08-15 11:40:00','normal',604.20,5,0,'L3'),(5,'陈晨','e10adc3949ba59abbe56e057f20f883e',NULL,NULL,'2026-12-02 16:16:11','+8613800000005',80.00,'2026-10-18 06:00:00','suspend',0.00,0,0,'L1'),(6,'刘洋','e10adc3949ba59abbe56e057f20f883e',NULL,NULL,'2026-12-02 16:16:11','+8613800000006',2000.00,'2026-07-30 03:00:00','normal',342.00,5,0,'L2'),(7,'孙悦','e10adc3949ba59abbe56e057f20f883e',NULL,NULL,'2026-12-02 16:16:11','+8613800000007',0.00,'2026-11-25 12:15:00','normal',0.00,0,0,'L1'),(8,'周涛','e10adc3949ba59abbe56e057f20f883e',NULL,NULL,'2026-12-02 16:16:11','+8613800000008',350.00,'2026-10-28 00:50:00','normal',36.00,1,0,'L1');
/*!40000 ALTER TABLE `guest` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `guestlevel`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `guestlevel` (
  `lv_id` varchar(64) NOT NULL,
  `lv_name` varchar(256) NOT NULL,
  `lv_order` int NOT NULL,
  `lv_discount` decimal(10,2) NOT NULL DEFAULT '0.00',
  `lv_min_cost` decimal(10,2) NOT NULL DEFAULT '0.00',
  `lv_min_ratio` double NOT NULL DEFAULT '0',
  PRIMARY KEY (`lv_id`),
  UNIQUE KEY `lv_order` (`lv_order`),
  CONSTRAINT `guestlevel_chk_1` CHECK (((`lv_discount` >= 0) and (`lv_discount` <= 1))),
  CONSTRAINT `guestlevel_chk_2` CHECK ((`lv_min_cost` >= 0)),
  CONSTRAINT `guestlevel_chk_3` CHECK (((`lv_min_ratio` >= 0) and (`lv_min_ratio` <= 1)))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `guestlevel` WRITE;
/*!40000 ALTER TABLE `guestlevel` DISABLE KEYS */;
INSERT INTO `guestlevel` VALUES ('L1','普通会员',1,0.00,0.00,0),('L2','银卡会员',2,0.05,200.00,0.7),('L3','金卡会员',3,0.10,600.00,0.85),('L4','钻石会员',4,0.15,1500.00,0.95);
/*!40000 ALTER TABLE `guestlevel` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `recharge`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `recharge` (
  `recharge_id` varchar(64) NOT NULL,
  `g_id` int NOT NULL,
  `recharge_amount` decimal(10,2) NOT NULL,
  `recharge_bonus` decimal(10,2) NOT NULL DEFAULT '0.00',
  `recharge_credit` decimal(10,2) GENERATED ALWAYS AS ((`recharge_amount` + `recharge_bonus`)) STORED,
  `recharge_status` enum('await','paid','refunded','to_refund') NOT NULL DEFAULT 'await',
  `recharge_payment` varchar(128) DEFAULT NULL,
  `recharge_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `recharge_paytime` timestamp NULL DEFAULT NULL,
  `recharge_refund_t` timestamp NULL DEFAULT NULL,
  `recharge_msg` varchar(256) DEFAULT NULL,
  PRIMARY KEY (`recharge_id`),
  KEY `idx_recharge_guest_time` (`g_id`,`recharge_time`),
  KEY `idx_recharge_status` (`recharge_status`),
  CONSTRAINT `fk_recharge_guest` FOREIGN KEY (`g_id`) REFERENCES `guest` (`g_id`),
  CONSTRAINT `recharge_chk_1` CHECK ((`recharge_amount` > 0)),
  CONSTRAINT `recharge_chk_2` CHECK ((`recharge_bonus` >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `recharge` WRITE;
/*!40000 ALTER TABLE `recharge` DISABLE KEYS */;
/*!40000 ALTER TABLE `recharge` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `refundrule`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `refundrule` (
  `rf_rule_id` varchar(64) NOT NULL,
  `rf_rule_hour` double NOT NULL,
  `rf_rule_ratio` double NOT NULL,
  `rf_rule_msg` varchar(256) DEFAULT NULL,
  PRIMARY KEY (`rf_rule_id`),
  UNIQUE KEY `uk_rf_hour` (`rf_rule_hour`),
  CONSTRAINT `refundrule_chk_1` CHECK ((`rf_rule_hour` >= 0)),
  CONSTRAINT `refundrule_chk_2` CHECK (((`rf_rule_ratio` >= 0) and (`rf_rule_ratio` <= 1)))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `refundrule` WRITE;
/*!40000 ALTER TABLE `refundrule` DISABLE KEYS */;
INSERT INTO `refundrule` VALUES ('RF00',0,0,'不足2小时，不予退款'),('RF02',2,0.5,'提前2至24小时，退50%'),('RF24',24,0.8,'提前24至48小时，退80%'),('RF48',48,1,'提前48小时以上，全额退款');
/*!40000 ALTER TABLE `refundrule` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `reservation`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `reservation` (
  `res_id` varchar(64) NOT NULL,
  `res_generate_time` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `res_time` timestamp NOT NULL,
  `res_duration` time NOT NULL,
  `res_status` enum('await','reserved','completed','canceled') NOT NULL DEFAULT 'await',
  `res_total_costumers` int NOT NULL DEFAULT '1',
  `res_msg` varchar(256) DEFAULT NULL,
  `g_id` int NOT NULL,
  `court_id` varchar(64) NOT NULL,
  PRIMARY KEY (`res_id`),
  KEY `idx_res_guest_time` (`g_id`,`res_time`),
  KEY `idx_res_court_time` (`court_id`,`res_time`),
  CONSTRAINT `fk_res_court` FOREIGN KEY (`court_id`) REFERENCES `court` (`court_id`),
  CONSTRAINT `fk_res_guest` FOREIGN KEY (`g_id`) REFERENCES `guest` (`g_id`),
  CONSTRAINT `reservation_chk_1` CHECK ((`res_total_costumers` >= 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `reservation` WRITE;
/*!40000 ALTER TABLE `reservation` DISABLE KEYS */;
INSERT INTO `reservation` VALUES ('R01','2026-11-09 12:00:00','2026-11-10 10:00:00','01:00:00','completed',4,'常规晚间',1,'C01'),('R02','2026-11-13 01:00:00','2026-11-15 02:00:00','02:00:00','completed',3,'周末上午',1,'C03'),('R03','2026-11-11 13:00:00','2026-11-12 11:00:00','01:00:00','completed',2,'',2,'C02'),('R04','2026-11-07 13:00:00','2026-11-08 12:00:00','02:00:00','completed',6,'VIP馆',4,'C05'),('R05','2026-11-17 13:00:00','2026-11-18 12:00:00','02:00:00','completed',6,'VIP馆',4,'C05'),('R06','2026-11-04 11:00:00','2026-11-05 10:00:00','01:00:00','completed',4,'',6,'C01'),('R07','2026-11-19 11:00:00','2026-11-20 10:00:00','01:00:00','completed',4,'',6,'C02'),('R08','2026-11-21 02:00:00','2026-11-22 01:00:00','01:00:00','completed',2,'',8,'C04'),('R09','2026-11-24 13:00:00','2026-11-25 12:00:00','02:00:00','completed',6,'VIP馆',4,'C05'),('R10','2026-11-27 13:00:00','2026-11-28 12:00:00','02:00:00','completed',6,'VIP馆',4,'C05'),('R11','2026-11-26 12:00:00','2026-11-27 11:00:00','02:00:00','completed',4,'',6,'C01'),('R12','2026-12-01 11:30:00','2026-12-03 11:00:00','01:00:00','reserved',4,'',1,'C01'),('R13','2026-12-02 02:00:00','2026-12-04 02:00:00','02:00:00','reserved',3,'',2,'C03'),('R14','2026-12-02 12:00:00','2026-12-05 12:00:00','01:00:00','reserved',4,'',6,'C01'),('R15','2026-12-02 07:30:00','2026-12-06 07:00:00','02:00:00','reserved',6,'',4,'C02'),('R16','2026-11-27 10:30:00','2026-12-08 10:00:00','01:00:00','canceled',4,'临时出差',1,'C02'),('R17','2026-11-28 11:10:00','2026-12-09 11:00:00','01:00:00','canceled',2,'预约错场地',2,'C04'),('R18','2026-12-10 09:10:00','2026-12-10 10:00:00','01:00:00','canceled',4,'临时有事',6,'C01'),('R19','2026-12-02 08:00:00','2026-12-07 08:00:00','01:00:00','await',2,'待支付',7,'C06');
/*!40000 ALTER TABLE `reservation` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `systemconfig`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `systemconfig` (
  `sconfig_key` varchar(64) NOT NULL,
  `sconfig_value` varchar(256) DEFAULT NULL,
  PRIMARY KEY (`sconfig_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `systemconfig` WRITE;
/*!40000 ALTER TABLE `systemconfig` DISABLE KEYS */;
INSERT INTO `systemconfig` VALUES ('enable_discount','true'),('enable_level_down','true'),('enable_ratio','true'),('enable_reg','true'),('enable_reserve','true'),('enable_sms_code_expire','true'),('enable_tel_change','true'),('sms_expire_after_sec','900'),('sys_ver','v1.0');
/*!40000 ALTER TABLE `systemconfig` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `v_finance`;
/*!50001 DROP VIEW IF EXISTS `v_finance`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_finance` AS SELECT 
 1 AS `direction`,
 1 AS `doc_id`,
 1 AS `ref_id`,
 1 AS `g_id`,
 1 AS `amount`,
 1 AS `refund_ratio`,
 1 AS `status`,
 1 AS `payment`,
 1 AS `occurred_at`,
 1 AS `admin_cancel`*/;
SET character_set_client = @saved_cs_client;
DROP TABLE IF EXISTS `v_registerMinInfo`;
/*!50001 DROP VIEW IF EXISTS `v_registerMinInfo`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_registerMinInfo` AS SELECT 
 1 AS `g_id`,
 1 AS `g_name`,
 1 AS `g_tel`,
 1 AS `g_pswd_hash`,
 1 AS `lv_id`*/;
SET character_set_client = @saved_cs_client;
/*!50003 DROP PROCEDURE IF EXISTS `initializeTables` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`127.0.0.1` PROCEDURE `initializeTables`()
BEGIN
    DROP TABLE IF EXISTS bill;
    DROP TABLE IF EXISTS reservation;
    DROP TABLE IF EXISTS apply_disablerule;
    DROP TABLE IF EXISTS apply_costrule;
    DROP TABLE IF EXISTS court;
    DROP TABLE IF EXISTS costrule;
    DROP TABLE IF EXISTS disablerule;
    DROP TABLE IF EXISTS refundrule;
    DROP TABLE IF EXISTS guest;
    DROP TABLE IF EXISTS guestlevel;
    DROP TABLE IF EXISTS systemconfig;

    CREATE TABLE systemconfig(
        sconfig_key     VARCHAR(64)  NOT NULL,
        sconfig_value   VARCHAR(256) DEFAULT NULL,
        PRIMARY KEY(sconfig_key)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

    CREATE TABLE guestlevel(
        lv_id           VARCHAR(64)   NOT NULL,
        lv_name         VARCHAR(256)  NOT NULL,
        lv_order        INT           NOT NULL UNIQUE,
        lv_discount     DECIMAL(10,2) NOT NULL DEFAULT 0.00
                        CHECK (lv_discount >= 0 AND lv_discount <= 1),
        lv_min_cost     DECIMAL(10,2) NOT NULL DEFAULT 0.00
                        CHECK (lv_min_cost >= 0),
        lv_min_ratio    DOUBLE        NOT NULL DEFAULT 0
                        CHECK (lv_min_ratio >= 0 AND lv_min_ratio <= 1),
        PRIMARY KEY(lv_id)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

    CREATE TABLE guest(
        g_id            INT           NOT NULL AUTO_INCREMENT,
        g_name          VARCHAR(256)  NOT NULL,
        g_pswd_hash     VARCHAR(256)  NOT NULL,
        g_tel           VARCHAR(32)   NOT NULL,
        g_balance       DECIMAL(10,2) NOT NULL DEFAULT 0.00
                        CHECK (g_balance >= 0),
        g_reg_time      TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
        g_status        ENUM('normal','suspend') NOT NULL DEFAULT 'normal',
        g_total_cost    DECIMAL(10,2) NOT NULL DEFAULT 0.00
                        CHECK (g_total_cost >= 0),
        g_total_res     INT           NOT NULL DEFAULT 0 CHECK (g_total_res >= 0),
        g_refund_res    INT           NOT NULL DEFAULT 0 CHECK (g_refund_res >= 0),
        lv_id           VARCHAR(64)   NOT NULL,
        PRIMARY KEY(g_id),
        UNIQUE KEY uk_guest_tel (g_tel),
        CONSTRAINT fk_guest_lv FOREIGN KEY (lv_id) REFERENCES guestlevel(lv_id)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

    CREATE TABLE refundrule(
        rf_rule_id      VARCHAR(64) NOT NULL,
        rf_rule_hour    DOUBLE      NOT NULL CHECK (rf_rule_hour >= 0),
        rf_rule_ratio   DOUBLE      NOT NULL CHECK (rf_rule_ratio >= 0 AND rf_rule_ratio <= 1),
        rf_rule_msg     VARCHAR(256) DEFAULT NULL,
        PRIMARY KEY(rf_rule_id),
        UNIQUE KEY uk_rf_hour (rf_rule_hour)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

    CREATE TABLE disablerule(
        dis_rule_id     VARCHAR(64)  NOT NULL,
        dis_rule_loop   ENUM('once','daily','weekly','monthly','yearly') NOT NULL DEFAULT 'once',
        dis_wkmask      INT          DEFAULT NULL CHECK (dis_wkmask BETWEEN 0 AND 127),
        dis_startdate   DATE         DEFAULT NULL,
        dis_enddate     DATE         DEFAULT NULL,
        dis_starttime   TIME         DEFAULT NULL,
        dis_endtime     TIME         DEFAULT NULL,
        dis_reason      VARCHAR(256) DEFAULT NULL,
        PRIMARY KEY(dis_rule_id),
        CHECK (dis_enddate  IS NULL OR dis_startdate IS NULL OR dis_enddate  >= dis_startdate),
        CHECK (dis_endtime  IS NULL OR dis_starttime IS NULL OR dis_endtime  >  dis_starttime)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

    CREATE TABLE costrule(
        cost_rule_id    VARCHAR(64)  NOT NULL,
        cost_rule_loop  ENUM('once','daily','weekly','monthly','yearly') NOT NULL DEFAULT 'daily',
        cost_wkmask     INT          DEFAULT NULL CHECK (cost_wkmask BETWEEN 0 AND 127),
        cost_startdate  DATE         DEFAULT NULL,
        cost_enddate    DATE         DEFAULT NULL,
        cost_starttime  TIME         DEFAULT NULL,
        cost_endtime    TIME         DEFAULT NULL,
        cost_msg        VARCHAR(256) DEFAULT NULL,
        cost_ratio      DOUBLE       NOT NULL DEFAULT 1.00 CHECK (cost_ratio > 0),
        PRIMARY KEY(cost_rule_id),
        CHECK (cost_enddate IS NULL OR cost_startdate IS NULL OR cost_enddate >= cost_startdate),
        CHECK (cost_endtime IS NULL OR cost_starttime IS NULL OR cost_endtime >  cost_starttime)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

    CREATE TABLE court(
        court_id        VARCHAR(64)   NOT NULL,
        court_name      VARCHAR(256)  NOT NULL,
        court_loc       VARCHAR(256)  DEFAULT NULL,
        court_basic_p   DECIMAL(10,2) NOT NULL CHECK (court_basic_p >= 0),
        court_adv_day   INT           NOT NULL DEFAULT 7 CHECK (court_adv_day >= 0),
        court_mgr       VARCHAR(256)  DEFAULT NULL,
        PRIMARY KEY(court_id)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

    CREATE TABLE apply_costrule(
        court_id        VARCHAR(64) NOT NULL,
        cost_rule_id    VARCHAR(64) NOT NULL,
        PRIMARY KEY(court_id, cost_rule_id),
        CONSTRAINT fk_ac_rule  FOREIGN KEY (cost_rule_id) REFERENCES costrule(cost_rule_id),
        CONSTRAINT fk_ac_court FOREIGN KEY (court_id)     REFERENCES court(court_id)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

    CREATE TABLE apply_disablerule(
        court_id        VARCHAR(64) NOT NULL,
        dis_rule_id     VARCHAR(64) NOT NULL,
        PRIMARY KEY(court_id, dis_rule_id),
        CONSTRAINT fk_ad_rule  FOREIGN KEY (dis_rule_id) REFERENCES disablerule(dis_rule_id),
        CONSTRAINT fk_ad_court FOREIGN KEY (court_id)     REFERENCES court(court_id)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

    CREATE TABLE reservation(
        res_id              VARCHAR(64) NOT NULL,
        res_generate_time   TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP,
        res_time            TIMESTAMP   NOT NULL,
        res_duration        TIME        NOT NULL,
        res_status          ENUM('await','reserved','completed','canceled') NOT NULL DEFAULT 'await',
        res_total_costumers INT         NOT NULL DEFAULT 1 CHECK (res_total_costumers >= 1),
        res_msg             VARCHAR(256) DEFAULT NULL,
        g_id                INT         NOT NULL,
        court_id            VARCHAR(64) NOT NULL,
        PRIMARY KEY(res_id),
        KEY idx_res_guest_time (g_id, res_time),
        KEY idx_res_court_time (court_id, res_time),
        CONSTRAINT fk_res_guest FOREIGN KEY (g_id)     REFERENCES guest(g_id),
        CONSTRAINT fk_res_court FOREIGN KEY (court_id) REFERENCES court(court_id)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

    CREATE TABLE bill(
        bill_id         VARCHAR(64)   NOT NULL,
        bill_ori_cost   DECIMAL(10,2) NOT NULL CHECK (bill_ori_cost >= 0),
        bill_feex_ss    DOUBLE        NOT NULL DEFAULT 1.00 CHECK (bill_feex_ss > 0),
        bill_disc_ss    DOUBLE        NOT NULL DEFAULT 0    CHECK (bill_disc_ss >= 0 AND bill_disc_ss <= 1),
        bill_needpay    DECIMAL(10,2) NOT NULL CHECK (bill_needpay >= 0),
        bill_paid       DECIMAL(10,2) NOT NULL DEFAULT 0.00 CHECK (bill_paid >= 0),
        bill_status     ENUM('await','paid','refunded','to_refund') NOT NULL DEFAULT 'await',
        bill_refund_t   TIMESTAMP     NULL DEFAULT NULL,
        bill_refund_p   DECIMAL(10,2) NOT NULL DEFAULT 0.00
                        CHECK (bill_refund_p >= 0 AND bill_refund_p <= 1),
        rf_rule_id      VARCHAR(64)   DEFAULT NULL,
        bill_payment    VARCHAR(128)  DEFAULT NULL,
        bill_paytime    TIMESTAMP     NULL DEFAULT NULL,
        bill_msg        VARCHAR(256)  DEFAULT NULL,
        res_id          VARCHAR(64)   NOT NULL,
        PRIMARY KEY(bill_id),
        UNIQUE KEY uk_bill_res (res_id),
        KEY idx_bill_status (bill_status),
        CONSTRAINT fk_bill_res FOREIGN KEY (res_id)     REFERENCES reservation(res_id),
        CONSTRAINT fk_bill_rf  FOREIGN KEY (rf_rule_id) REFERENCES refundrule(rf_rule_id)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `proc_get_tel_by_token` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`127.0.0.1` PROCEDURE `proc_get_tel_by_token`(
	IN	p_token			VARCHAR(64),
	OUT	p_tel				VARCHAR(32),
	OUT	p_code			INT,
	OUT	p_msg				VARCHAR(128))
BEGIN

	DECLARE v_gtel VARCHAR(32);
	DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_code = 500, p_msg = 'internal error';
    END;
	
	SET p_code = 0, p_msg = '', p_tel = '_';
	SELECT g_tel INTO v_gtel
	FROM guest
	WHERE p_token = g_api_token LIMIT 1;
	IF v_gtel IS NULL THEN
		SET p_code = 401, p_msg = 'not valid';
	ELSE
		SET p_tel = v_gtel, p_code = 200, p_msg = 'ok';
	END IF;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `proc_login` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`127.0.0.1` PROCEDURE `proc_login`(
	IN	p_tel				VARCHAR(32),
	IN	p_hash			VARCHAR(256),
	IN	p_rq_token	VARCHAR(64),
	OUT	p_code			INT,
	OUT	p_msg				VARCHAR(128))
BEGIN
	
	DECLARE tmp VARCHAR(32);
	DECLARE v_status ENUM('normal', 'suspend');
	
	
	DECLARE EXIT HANDLER FOR 1062
    BEGIN
        ROLLBACK;
        SET p_code = 409, p_msg = 'token already used';
    END;

    
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_code = 500, p_msg = 'internal error';
    END;
	
	SET p_code = 0, p_msg = '';
	
	IF p_tel IS NULL OR p_hash IS NULL OR p_rq_token IS NULL THEN
		SET p_code = 400;
		SET p_msg = 'tel, hash, rq_token required';
	ELSE
		SELECT g_tel INTO tmp
		FROM guest
		WHERE g_tel = p_tel AND g_pswd_hash = p_hash;
		IF tmp IS NULL THEN
			SET p_code = 403;
			SET p_msg = 'incorrect login information';
		ELSE
			START TRANSACTION;
			IF EXISTS(
				SELECT * FROM guest
				WHERE g_api_token = p_rq_token)
			THEN
				SET p_code = 409, p_msg = 'token already used';
				ROLLBACK;
			ELSE
				SELECT g_status INTO v_status 
				FROM guest WHERE g_tel = tmp;
				IF v_status <> 'normal'
				THEN
					SET p_code = 403, p_msg = 'account was suspended';
					ROLLBACK;
				ELSE
					UPDATE guest
					SET g_api_token = p_rq_token
					WHERE g_tel = tmp;
					SET p_code = 200;
					SET p_msg = 'ok';
					COMMIT;
				END IF;
			END IF;
		END IF;
	END IF;
	
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `proc_register` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`127.0.0.1` PROCEDURE `proc_register`(
    IN  p_name   VARCHAR(256),
    IN  p_tel    VARCHAR(32),
    IN  p_hash   VARCHAR(256),
    OUT p_code   INT,
    OUT p_msg    VARCHAR(128))
BEGIN
    DECLARE v_enable VARCHAR(256);
    DECLARE v_cnt    INT DEFAULT 0;
    DECLARE v_gid    INT;
		DECLARE v_default_lv VARCHAR(64);
		DECLARE v_lv_configued TINYINT(1);

    
    DECLARE EXIT HANDLER FOR 1062
    BEGIN
        ROLLBACK;
        SET p_code = 409, p_msg = 'tel already registered';
    END;

    
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_code = 500, p_msg = 'internal error';
    END;

    SET p_code = 0, p_msg = '';

    
    SET v_enable = COALESCE(
        (SELECT sconfig_value FROM systemconfig WHERE sconfig_key = 'enable_reg'), 'false');
				
		SET v_lv_configued = 0;
		SET v_default_lv = '_';
		IF EXISTS(
			SELECT * FROM guestlevel WHERE lv_min_cost = 0 AND lv_min_ratio = 0
		)
		THEN
			SET v_lv_configued = 1;
			SET v_default_lv = (SELECT lv_id FROM guestlevel WHERE lv_min_cost = 0 AND lv_min_ratio = 0
				ORDER BY lv_order ASC LIMIT 1);
		END IF;

    IF v_enable <> 'true' THEN
        SET p_code = 403, p_msg = 'register disabled';

    ELSEIF p_name IS NULL OR CHAR_LENGTH(TRIM(p_name)) = 0 THEN
        SET p_code = 400, p_msg = 'name required';

    ELSEIF p_tel IS NULL OR CHAR_LENGTH(TRIM(p_tel)) < 6 THEN
        SET p_code = 400, p_msg = 'invalid tel';

    ELSEIF p_hash IS NULL OR CHAR_LENGTH(TRIM(p_hash)) < 32 THEN
        SET p_code = 400, p_msg = 'invalid password hash';
				
		ELSEIF v_lv_configued = 0 THEN
				SET p_code = 500, p_msg = 'not configued default guest level';

    ELSE
        START TRANSACTION;

        SELECT COUNT(*) INTO v_cnt FROM guest WHERE g_tel = TRIM(p_tel);

        IF v_cnt > 0 THEN
            ROLLBACK;
            SET p_code = 409, p_msg = 'tel already registered';
        ELSE
						 
            
            INSERT INTO v_registerMinInfo (g_name, g_tel, g_pswd_hash, lv_id)
            VALUES (TRIM(p_name), TRIM(p_tel), p_hash, v_default_lv);

            SET v_gid = LAST_INSERT_ID();
            COMMIT;

            SET p_code = 201, p_msg = CONCAT('ok, g_id=', v_gid);
        END IF;
    END IF;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `proc_set_sms_token` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`127.0.0.1` PROCEDURE `proc_set_sms_token`(
	IN	p_tel				VARCHAR(32),
	IN	p_sms_token	VARCHAR(64),
	OUT	p_code			INT,
	OUT	p_msg				VARCHAR(128))
BEGIN
	
	DECLARE v_gid INT;
	DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_code = 500, p_msg = 'internal error';
    END;
	
	SET p_code = 0, p_msg = '';
	SELECT g_id INTO v_gid
	FROM guest WHERE p_tel = g_tel;
	IF p_tel IS NULL THEN
		SET p_code = 400, p_msg = 'invalid tel';
	ELSEIF v_gid IS NULL THEN
		SET p_code = 404, p_msg = 'not found user';
	ELSEIF p_sms_token IS NULL THEN
		SET p_code = 400, p_msg = 'invalid code';
	ELSE
		START TRANSACTION;
			UPDATE guest
			SET g_sms_token = p_sms_token,
					g_sms_req_t = CURRENT_TIMESTAMP
			WHERE g_id = v_gid;
		COMMIT;
		SET p_code = 200, p_msg = 'success';
	END IF;
	
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `proc_set_user_status` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`127.0.0.1` PROCEDURE `proc_set_user_status`(
	IN	p_tel				VARCHAR(32),
	IN	p_status		VARCHAR(64),
	OUT	p_code			INT,
	OUT	p_msg				VARCHAR(128))
BEGIN
	
	DECLARE v_gid INT;
	DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_code = 500, p_msg = 'internal error';
    END;
	
	SET p_code = 0, p_msg = '';
	SELECT g_id INTO v_gid
	FROM guest
	WHERE p_tel = g_tel LIMIT 1;
	IF p_tel IS NULL THEN
		SET p_code = 400, p_msg = 'invalid tel';
	ELSEIF v_gid IS NULL THEN
		SET p_code = 404, p_msg = 'not found user';
	ELSE
		CASE p_status
		WHEN 'normal' THEN
			START TRANSACTION;
				UPDATE guest
				SET g_status = 'normal'
				WHERE g_id = v_gid;
			COMMIT;
			SET p_code = 200, p_msg = 'ok';
		WHEN 'suspend' THEN
			START TRANSACTION;
				UPDATE guest
				SET g_status = 'suspend', g_api_token = NULL
				WHERE g_id = v_gid;
			COMMIT;
			SET p_code = 200, p_msg = 'ok';
		ELSE
			SET p_code = 400, p_msg = 'invalid status';
		END CASE;
	END IF;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `proc_sms_login` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`127.0.0.1` PROCEDURE `proc_sms_login`(
	IN	p_tel				VARCHAR(32),
	IN	p_sms_token	VARCHAR(256),
	IN	p_rq_token	VARCHAR(64),
	OUT	p_code			INT,
	OUT	p_msg				VARCHAR(128))
BEGIN
	
	DECLARE tmp VARCHAR(32);
	DECLARE t_msg VARCHAR(128);
	DECLARE v_status ENUM('normal', 'suspend');
	
	
	DECLARE EXIT HANDLER FOR 1062
    BEGIN
        ROLLBACK;
        SET p_code = 409, p_msg = 'token already used';
    END;

    
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_code = 500, p_msg = 'internal error';
    END;
	
	SET p_code = 0, p_msg = '';
	
	IF p_tel IS NULL OR p_sms_token IS NULL OR p_rq_token IS NULL THEN
		SET p_code = 400;
		SET p_msg = 'tel, sms_token, rq_token required';
	ELSE
		CALL proc_validate_sms_token(p_tel, p_sms_token, tmp, t_msg);
		IF tmp <> '200' THEN
			SET p_code = 403;
			SET p_msg = 'incorrect login information';
		ELSE
			START TRANSACTION;
			IF EXISTS(
				SELECT * FROM guest
				WHERE g_api_token = p_rq_token)
			THEN
				SET p_code = 409, p_msg = 'token already used';
				ROLLBACK;
			ELSE
				SELECT g_status INTO v_status 
				FROM guest WHERE g_tel = p_tel;
				IF v_status <> 'normal'
				THEN
					SET p_code = 403, p_msg = 'account was suspended';
					ROLLBACK;
				ELSE
					UPDATE guest
					SET g_api_token = p_rq_token
					WHERE g_tel = p_tel;
					SET p_code = 200;
					SET p_msg = 'ok';
					COMMIT;
				END IF;
			END IF;
		END IF;
	END IF;
	
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `proc_tel_change` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`127.0.0.1` PROCEDURE `proc_tel_change`(
	IN	p_tel				VARCHAR(32),
	IN	p_new_tel		VARCHAR(32),
	OUT	p_code			INT,
	OUT	p_msg				VARCHAR(128))
BEGIN
	
	DECLARE v_gid INT;
	DECLARE v_enable_change VARCHAR(64);
	DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_code = 500, p_msg = 'internal error';
    END;
	
	SET p_code = 0, p_msg = '';
	SELECT g_id INTO v_gid
	FROM guest
	WHERE p_tel = g_tel LIMIT 1;
	SET v_enable_change = COALESCE((SELECT sconfig_value
	FROM systemconfig
	WHERE sconfig_key = 'enable_tel_change'), 'true');
	IF p_tel IS NULL OR p_new_tel IS NULL THEN
		SET p_code = 400, p_msg = 'invalid tel';
	ELSEIF v_gid IS NULL THEN
		SET p_code = 404, p_msg = 'not found user';
	ELSEIF v_enable_change <> 'true' THEN
		SET p_code = 403, p_msg = 'tel change not allowed by server config';
	ELSEIF EXISTS (
		SELECT * FROM guest WHERE g_tel = p_new_tel)
	THEN
			SET p_code = 400, p_msg = 'duplicate tel';
	ELSE
		START TRANSACTION;
			UPDATE guest
			SET g_tel = p_new_tel
			WHERE g_tel = p_tel;
			UPDATE guest
			SET g_api_token = NULL
			WHERE g_tel = p_new_tel;
		COMMIT;
		SET p_code = 200, p_msg = 'ok';
	END IF;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `proc_update_profile` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`127.0.0.1` PROCEDURE `proc_update_profile`(
	IN p_tel VARCHAR(32),
	IN p_name VARCHAR(256),
	IN p_hash VARCHAR(256),
	OUT p_code INT,
	OUT p_msg VARCHAR(128)
)
BEGIN

	
	DECLARE v_gid INT;
	DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_code = 500, p_msg = 'internal error';
    END;
	
	SET p_code = 500;
	SET p_msg = 'internal error';
	
	
		IF p_tel IS NULL OR CHAR_LENGTH(TRIM(p_tel)) < 6 THEN
        SET p_code = 400, p_msg = 'invalid tel';

    ELSEIF p_name IS NOT NULL AND CHAR_LENGTH(TRIM(p_name)) = 0 THEN
        SET p_code = 400, p_msg = 'name cannot be empty';

    ELSEIF p_name IS NULL AND p_hash IS NULL THEN
        SET p_code = 400, p_msg = 'nothing to update';
		ELSE
        SELECT g_id INTO v_gid FROM guest WHERE g_tel = p_tel LIMIT 1;

        IF v_gid IS NULL THEN
            SET p_code = 404, p_msg = 'not found user';
        ELSE
            
            START TRANSACTION;

            UPDATE guest
               SET g_name      = COALESCE(TRIM(p_name), g_name),
                   g_pswd_hash = COALESCE(p_hash,      g_pswd_hash),
                   g_api_token = IF(p_hash IS NULL, g_api_token, NULL)
             WHERE g_id = v_gid;

            COMMIT;
            SET p_code = 200, p_msg = 'done';
        END IF;
    END IF;
	
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `proc_validate_sms_token` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`127.0.0.1` PROCEDURE `proc_validate_sms_token`(
	IN	p_tel				VARCHAR(32),
	IN	p_sms_token	VARCHAR(64),
	OUT	p_code			INT,
	OUT	p_msg				VARCHAR(128))
BEGIN
	
	DECLARE v_gid INT;
	DECLARE v_sms_token VARCHAR(64);
	DECLARE v_expireAt TIMESTAMP;
	DECLARE v_enable_expire VARCHAR(64);
	DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_code = 500, p_msg = 'internal error';
    END;
	
	SET p_code = 0, p_msg = '';
	SELECT g_id, g_sms_token, g_sms_req_t
  INTO v_gid, v_sms_token, v_expireAt
  FROM guest WHERE g_tel = p_tel LIMIT 1;
	SET v_enable_expire = COALESCE((SELECT sconfig_value
	FROM systemconfig WHERE
			sconfig_key = 'enable_sms_code_expire'), 'true');
	SET v_expireAt = TIMESTAMPADD(
		SECOND,
		CAST((SELECT sconfig_value FROM systemconfig WHERE
			sconfig_key = 'sms_expire_after_sec') AS SIGNED),
		v_expireAt);
	IF p_tel IS NULL THEN
		SET p_code = 400, p_msg = 'invalid tel';
	ELSEIF v_gid IS NULL THEN
		SET p_code = 404, p_msg = 'not found user';
	ELSEIF v_sms_token IS NULL OR v_sms_token <> p_sms_token OR(
		v_expireAt < CURRENT_TIMESTAMP AND
		v_enable_expire = 'true') 
		THEN
			SET p_code = 403, p_msg = 'not correct';
	ELSE
		START TRANSACTION;
			UPDATE guest
			SET g_sms_token = NULL,
					g_sms_req_t = CURRENT_TIMESTAMP
			WHERE g_id = v_gid;
		COMMIT;
		SET p_code = 200, p_msg = 'pass';
	END IF;
	
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

USE `db_badminton_mgr`;
/*!50001 DROP VIEW IF EXISTS `v_finance`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`127.0.0.1` SQL SECURITY DEFINER */
/*!50001 VIEW `v_finance` AS select 'outcome' AS `direction`,`b`.`bill_id` AS `doc_id`,`b`.`res_id` AS `ref_id`,`r`.`g_id` AS `g_id`,`b`.`bill_paid` AS `amount`,`b`.`bill_refund_p` AS `refund_ratio`,`b`.`bill_status` AS `status`,`b`.`bill_payment` AS `payment`,`b`.`bill_paytime` AS `occurred_at`,`b`.`bill_admin_cancel` AS `admin_cancel` from (`bill` `b` join `reservation` `r` on((`r`.`res_id` = `b`.`res_id`))) where (`b`.`bill_status` in ('paid','refunded','to_refund')) union all select 'income' AS `income`,`rc`.`recharge_id` AS `recharge_id`,NULL AS `NULL`,`rc`.`g_id` AS `g_id`,`rc`.`recharge_credit` AS `recharge_credit`,0 AS `0`,`rc`.`recharge_status` AS `recharge_status`,`rc`.`recharge_payment` AS `recharge_payment`,ifnull(`rc`.`recharge_paytime`,`rc`.`recharge_time`) AS `IFNULL(rc.recharge_paytime, rc.recharge_time)`,0 AS `0` from `recharge` `rc` where (`rc`.`recharge_status` in ('paid','refunded','to_refund')) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `v_registerMinInfo`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`127.0.0.1` SQL SECURITY DEFINER */
/*!50001 VIEW `v_registerMinInfo` AS select `guest`.`g_id` AS `g_id`,`guest`.`g_name` AS `g_name`,`guest`.`g_tel` AS `g_tel`,`guest`.`g_pswd_hash` AS `g_pswd_hash`,`guest`.`lv_id` AS `lv_id` from `guest` */
/*!50002 WITH CASCADED CHECK OPTION */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

