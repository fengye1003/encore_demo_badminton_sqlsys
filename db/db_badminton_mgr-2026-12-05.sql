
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
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_apply_dis_ai_refund` AFTER INSERT ON `apply_disablerule` FOR EACH ROW BEGIN
	DECLARE v_cnt INT DEFAULT 0;
	DECLARE v_c   INT DEFAULT 0;
	DECLARE v_m   VARCHAR(128);
	CALL proc_refund_after_dis_change(NEW.dis_rule_id, v_cnt, v_c, v_m);
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_apply_dis_au_refund` AFTER UPDATE ON `apply_disablerule` FOR EACH ROW BEGIN
	DECLARE v_cnt INT DEFAULT 0;
	DECLARE v_c   INT DEFAULT 0;
	DECLARE v_m   VARCHAR(128);
	CALL proc_refund_after_dis_change(NEW.dis_rule_id, v_cnt, v_c, v_m);
	IF OLD.dis_rule_id <> NEW.dis_rule_id THEN
		CALL proc_refund_after_dis_change(OLD.dis_rule_id, v_cnt, v_c, v_m);
	END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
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
  `bill_status` enum('await','paid','refunded','to_refund','canceled','completed') NOT NULL DEFAULT 'await',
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
  KEY `idx_bill_paytime` (`bill_paytime`),
  KEY `fk_bill_rf` (`rf_rule_id`),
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
INSERT INTO `bill` VALUES ('B01',0,40.00,1.5,0,60.00,60.00,'paid',NULL,0.00,0.00,NULL,'wechat','2026-11-09 12:05:00','','R01'),('B02',0,60.00,1.2,0,72.00,72.00,'paid',NULL,0.00,0.00,NULL,'alipay','2026-11-13 01:06:00','','R02'),('B03',0,40.00,1.5,0,60.00,60.00,'paid',NULL,0.00,0.00,NULL,'wechat','2026-11-11 13:03:00','','R03'),('B04',0,90.00,1.5,0.05,128.25,128.25,'paid',NULL,0.00,0.00,NULL,'balance','2026-11-07 13:02:00','','R04'),('B05',0,90.00,1.5,0.05,128.25,128.25,'paid',NULL,0.00,0.00,NULL,'balance','2026-11-17 13:02:00','','R05'),('B06',0,40.00,1.5,0.05,57.00,57.00,'paid',NULL,0.00,0.00,NULL,'wechat','2026-11-04 11:04:00','','R06'),('B07',0,40.00,1.5,0.05,57.00,57.00,'paid',NULL,0.00,0.00,NULL,'wechat','2026-11-19 11:02:00','','R07'),('B08',0,30.00,1.2,0,36.00,36.00,'paid',NULL,0.00,0.00,NULL,'alipay','2026-11-21 02:03:00','','R08'),('B09',0,90.00,1.5,0.05,128.25,128.25,'paid',NULL,0.00,0.00,NULL,'balance','2026-11-24 13:02:00','','R09'),('B10',0,90.00,1.5,0.05,128.25,128.25,'paid',NULL,0.00,0.00,NULL,'balance','2026-11-27 13:02:00','','R10'),('B11',0,80.00,1.5,0.05,114.00,114.00,'paid',NULL,0.00,0.00,NULL,'wechat','2026-11-26 12:04:00','','R11'),('B12',0,40.00,1.5,0,60.00,60.00,'paid',NULL,0.00,0.00,NULL,'wechat','2026-12-01 11:32:00','','R12'),('B13',0,60.00,1,0,60.00,60.00,'paid',NULL,0.00,0.00,NULL,'alipay','2026-12-02 02:02:00','','R13'),('B14',0,40.00,1.5,0.05,57.00,57.00,'paid',NULL,0.00,0.00,NULL,'wechat','2026-12-02 12:03:00','','R14'),('B15',0,80.00,1.2,0.05,91.20,91.20,'paid',NULL,0.00,0.00,NULL,'balance','2026-12-02 07:33:00','','R15'),('B16',0,40.00,1.5,0,60.00,60.00,'refunded','2026-12-01 02:00:00',1.00,60.00,'RF48','wechat','2026-11-27 10:35:00','提前7天取消，全额退','R16'),('B17',0,30.00,1.5,0,45.00,45.00,'refunded','2026-12-08 23:00:00',0.50,22.50,'RF02','alipay','2026-11-28 11:12:00','提前12小时取消，退50%','R17'),('B18',0,40.00,1.5,0.05,57.00,57.00,'paid','2026-12-10 09:10:00',0.00,0.00,'RF00','wechat','2026-12-10 09:12:00','开场前50分钟取消，不退款','R18'),('B19',0,25.00,1,0,25.00,0.00,'canceled',NULL,0.00,0.00,NULL,NULL,NULL,'待支付','R19');
/*!40000 ALTER TABLE `bill` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_auto_accu_guest_rec` AFTER UPDATE ON `bill` FOR EACH ROW BEGIN
	IF NEW.bill_status = 'paid' AND OLD.bill_status = 'await' THEN
		UPDATE guest g
		JOIN reservation r ON r.g_id = g.g_id
		SET g.g_total_res  = g.g_total_res + 1,
		    g.g_total_cost = g.g_total_cost + NEW.bill_paid
		WHERE r.res_id = NEW.res_id;
	END IF;

	IF NEW.bill_status = 'refunded' AND OLD.bill_status <> 'refunded' AND NEW.bill_admin_cancel = 0 THEN
		UPDATE guest g
		JOIN reservation r ON r.g_id = g.g_id
		SET g.g_refund_res  = g.g_refund_res + 1,
		    g.g_total_cost  = g.g_total_cost - NEW.bill_refund_amt
		WHERE r.res_id = NEW.res_id;
	END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_auto_update_lv` AFTER UPDATE ON `bill` FOR EACH ROW BEGIN
	DECLARE v_gid    INT;
	DECLARE v_cost   DECIMAL(10,2);
	DECLARE v_total  INT;
	DECLARE v_refund INT;
	DECLARE v_ratio  DECIMAL(4,2);
	DECLARE v_old_lv VARCHAR(64);
	DECLARE v_new_lv VARCHAR(64);
	DECLARE v_down   VARCHAR(16);
	DECLARE v_delay  VARCHAR(16);
	DECLARE v_oldord INT;
	DECLARE v_neword INT;
	DECLARE v_floor  INT;

	IF (NEW.bill_status = 'paid'     AND OLD.bill_status = 'await')
	OR (NEW.bill_status = 'refunded' AND OLD.bill_status <> 'refunded') THEN

		SELECT g.g_id, g.g_total_cost, g.g_total_res, g.g_refund_res, g.lv_id, g.g_lv_floor
		  INTO v_gid, v_cost, v_total, v_refund, v_old_lv, v_floor
		  FROM guest g
		  JOIN reservation r ON r.g_id = g.g_id
		 WHERE r.res_id = NEW.res_id;

		SET v_ratio = IF(v_total = 0, 1.00, ROUND((v_total - v_refund) / v_total, 2));

		SELECT lv_id INTO v_new_lv
		  FROM guestlevel
		 WHERE lv_type = 'auto'
		   AND lv_min_cost <= v_cost
		   AND lv_min_ratio <= v_ratio
		 ORDER BY lv_order DESC
		 LIMIT 1;

		IF v_floor > 0 THEN
			IF v_new_lv IS NULL
			OR (SELECT lv_order FROM guestlevel WHERE lv_id = v_new_lv) < v_floor THEN
				SET v_new_lv = (SELECT lv_id FROM guestlevel WHERE lv_order = v_floor);
			END IF;
		END IF;

		SET v_down = COALESCE((SELECT sconfig_value FROM systemconfig
		                        WHERE sconfig_key = 'enable_level_down'), 'true');
		SET v_delay = COALESCE((SELECT sconfig_value FROM systemconfig
		                         WHERE sconfig_key = 'delay_leveldown'), 'false');

		IF v_new_lv IS NOT NULL AND v_new_lv <> v_old_lv THEN
			SELECT lv_order INTO v_oldord FROM guestlevel WHERE lv_id = v_old_lv;
			SELECT lv_order INTO v_neword FROM guestlevel WHERE lv_id = v_new_lv;
			IF v_neword > v_oldord THEN
				UPDATE guest SET lv_id = v_new_lv WHERE g_id = v_gid;
			ELSEIF v_down = 'true' AND v_delay <> 'true' THEN
				UPDATE guest SET lv_id = v_new_lv WHERE g_id = v_gid;
			END IF;
		END IF;
	END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_sync_reserve_status` AFTER UPDATE ON `bill` FOR EACH ROW BEGIN
	IF NEW.bill_status = 'paid' AND OLD.bill_status = 'await' THEN
		UPDATE reservation
		SET res_status = 'reserved'
		WHERE res_id = NEW.res_id AND res_status = 'await';
	END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
DROP TABLE IF EXISTS `bill_alert`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `bill_alert` (
  `alert_id` bigint NOT NULL AUTO_INCREMENT,
  `bill_id` varchar(64) NOT NULL,
  `alert_msg` varchar(256) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `handled` tinyint NOT NULL DEFAULT '0',
  PRIMARY KEY (`alert_id`),
  UNIQUE KEY `uk_bill_alert` (`bill_id`),
  KEY `idx_ba_time` (`created_at`),
  CONSTRAINT `fk_ba_bill` FOREIGN KEY (`bill_id`) REFERENCES `bill` (`bill_id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `bill_alert` WRITE;
/*!40000 ALTER TABLE `bill_alert` DISABLE KEYS */;
/*!40000 ALTER TABLE `bill_alert` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `costrule`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `costrule` (
  `cost_rule_id` varchar(64) NOT NULL,
  `cost_rule_loop` enum('once','daily','weekly','monthly','yearly') NOT NULL DEFAULT 'daily',
  `cost_wkmask` int DEFAULT NULL,
  `cost_startdate` datetime DEFAULT NULL,
  `cost_enddate` datetime DEFAULT NULL,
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
INSERT INTO `costrule` VALUES ('K1','daily',NULL,NULL,NULL,'08:00:00','18:00:00','平日白天 基础价',1),('K2','daily',NULL,NULL,NULL,'18:00:00','22:00:00','平日晚间黄金时段',1.5),('K3','weekly',96,'2026-01-01 00:00:00','2026-12-31 23:59:59','08:00:00','22:00:00','周末全天',1.2);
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
  `dis_startdate` datetime DEFAULT NULL,
  `dis_enddate` datetime DEFAULT NULL,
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
INSERT INTO `disablerule` VALUES ('D1','weekly',1,'2026-01-01 00:00:00','2026-12-31 23:59:59','08:00:00','12:00:00','周一上午场地维护'),('D2','once',NULL,'2027-02-15 00:00:00','2027-02-21 23:59:59','00:00:00','23:59:59','春节闭馆');
/*!40000 ALTER TABLE `disablerule` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_dis_au_refund` AFTER UPDATE ON `disablerule` FOR EACH ROW BEGIN
	DECLARE v_cnt INT DEFAULT 0;
	DECLARE v_c   INT DEFAULT 0;
	DECLARE v_m   VARCHAR(128);
	CALL proc_refund_after_dis_change(NEW.dis_rule_id, v_cnt, v_c, v_m);
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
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
  `g_lv_floor` int NOT NULL DEFAULT '0' COMMENT '买断层级下限 lv_order，0 表示未买断',
  PRIMARY KEY (`g_id`),
  UNIQUE KEY `uk_guest_tel` (`g_tel`),
  UNIQUE KEY `uk_guest_token` (`g_api_token`),
  KEY `fk_guest_lv` (`lv_id`),
  CONSTRAINT `fk_guest_lv` FOREIGN KEY (`lv_id`) REFERENCES `guestlevel` (`lv_id`),
  CONSTRAINT `guest_chk_1` CHECK ((`g_total_cost` >= 0)),
  CONSTRAINT `guest_chk_2` CHECK ((`g_total_res` >= 0)),
  CONSTRAINT `guest_chk_3` CHECK ((`g_refund_res` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `guest` WRITE;
/*!40000 ALTER TABLE `guest` DISABLE KEYS */;
INSERT INTO `guest` VALUES (1,'张伟','e10adc3949ba59abbe56e057f20f883e',NULL,NULL,'2026-12-04 03:36:41','+8613800000001',522.80,'2026-09-12 02:20:00','normal',192.00,4,1,'L1',0),(2,'李娜','e10adc3949ba59abbe56e057f20f883e',NULL,NULL,'2026-12-04 03:36:41','+8613800000002',300.00,'2026-09-20 07:30:00','normal',142.50,3,1,'L1',0),(3,'王强','e10adc3949ba59abbe56e057f20f883e',NULL,NULL,'2026-12-04 03:36:41','+8613800000003',0.00,'2026-10-02 01:10:00','normal',0.00,0,0,'L1',0),(4,'赵敏','e10adc3949ba59abbe56e057f20f883e',NULL,NULL,'2026-12-04 03:36:41','+8613800000004',1200.00,'2026-08-15 11:40:00','normal',604.20,5,0,'L3',0),(5,'陈晨','e10adc3949ba59abbe56e057f20f883e',NULL,NULL,'2026-12-04 03:36:41','+8613800000005',80.00,'2026-10-18 06:00:00','suspend',0.00,0,0,'L1',0),(6,'刘洋','e10adc3949ba59abbe56e057f20f883e',NULL,NULL,'2026-12-04 03:36:41','+8613800000006',2000.00,'2026-07-30 03:00:00','normal',342.00,5,0,'L2',0),(7,'孙悦','e10adc3949ba59abbe56e057f20f883e',NULL,NULL,'2026-12-04 03:36:41','+8613800000007',0.00,'2026-11-25 12:15:00','normal',0.00,0,0,'L1',0),(8,'周涛','e10adc3949ba59abbe56e057f20f883e',NULL,NULL,'2026-12-04 03:36:41','+8613800000008',350.00,'2026-10-28 00:50:00','normal',36.00,1,0,'L1',0);
/*!40000 ALTER TABLE `guest` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_guest_bu_logout` BEFORE UPDATE ON `guest` FOR EACH ROW BEGIN
	IF (NEW.g_pswd_hash <> OLD.g_pswd_hash)
	   OR (NEW.g_tel <> OLD.g_tel)
	   OR (NEW.g_status = 'suspend' AND OLD.g_status <> 'suspend')
	THEN
		SET NEW.g_api_token = NULL;
	END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
DROP TABLE IF EXISTS `guestlevel`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `guestlevel` (
  `lv_id` varchar(64) NOT NULL,
  `lv_name` varchar(256) NOT NULL,
  `lv_order` int NOT NULL,
  `lv_type` enum('auto','buyout') NOT NULL DEFAULT 'auto',
  `lv_discount` decimal(10,2) NOT NULL DEFAULT '1.00',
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
INSERT INTO `guestlevel` VALUES ('L1','普通会员',1,'auto',0.00,0.00,0),('L2','银卡会员',2,'auto',0.05,200.00,0.7),('L3','金卡会员',3,'auto',0.10,600.00,0.85),('L4','钻石会员',4,'auto',0.15,1500.00,0.95);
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
  `recharge_status` enum('await','paid','refunded','to_refund','canceled') NOT NULL DEFAULT 'await',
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
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_recharge_bu_status` BEFORE UPDATE ON `recharge` FOR EACH ROW BEGIN
	IF NEW.recharge_status <> OLD.recharge_status THEN
		IF NOT (   (OLD.recharge_status = 'await'     AND NEW.recharge_status = 'paid')
		        OR (OLD.recharge_status = 'paid'      AND NEW.recharge_status = 'to_refund')
		        OR (OLD.recharge_status = 'to_refund' AND NEW.recharge_status = 'refunded') ) THEN
			SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'illegal recharge status transition';
		END IF;
	END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_recharge_au_paid` AFTER UPDATE ON `recharge` FOR EACH ROW BEGIN
	IF NEW.recharge_status = 'paid' AND OLD.recharge_status <> 'paid' THEN
		UPDATE guest
		SET g_balance = g_balance + NEW.recharge_credit
		WHERE g_id = NEW.g_id;
	ELSEIF NEW.recharge_status = 'refunded' AND OLD.recharge_status <> 'refunded' THEN
		UPDATE guest
		SET g_balance = g_balance - NEW.recharge_credit
		WHERE g_id = NEW.g_id;
	END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
DROP TABLE IF EXISTS `recharge_alert`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `recharge_alert` (
  `alert_id` bigint NOT NULL AUTO_INCREMENT,
  `recharge_id` varchar(64) NOT NULL,
  `alert_msg` varchar(256) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `handled` tinyint NOT NULL DEFAULT '0',
  PRIMARY KEY (`alert_id`),
  UNIQUE KEY `uk_recharge_alert` (`recharge_id`),
  KEY `idx_ra_time` (`created_at`),
  CONSTRAINT `fk_ra_recharge` FOREIGN KEY (`recharge_id`) REFERENCES `recharge` (`recharge_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `recharge_alert` WRITE;
/*!40000 ALTER TABLE `recharge_alert` DISABLE KEYS */;
/*!40000 ALTER TABLE `recharge_alert` ENABLE KEYS */;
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
INSERT INTO `reservation` VALUES ('R01','2026-11-09 12:00:00','2026-11-10 10:00:00','01:00:00','completed',4,'常规晚间',1,'C01'),('R02','2026-11-13 01:00:00','2026-11-15 02:00:00','02:00:00','completed',3,'周末上午',1,'C03'),('R03','2026-11-11 13:00:00','2026-11-12 11:00:00','01:00:00','completed',2,'',2,'C02'),('R04','2026-11-07 13:00:00','2026-11-08 12:00:00','02:00:00','completed',6,'VIP馆',4,'C05'),('R05','2026-11-17 13:00:00','2026-11-18 12:00:00','02:00:00','completed',6,'VIP馆',4,'C05'),('R06','2026-11-04 11:00:00','2026-11-05 10:00:00','01:00:00','completed',4,'',6,'C01'),('R07','2026-11-19 11:00:00','2026-11-20 10:00:00','01:00:00','completed',4,'',6,'C02'),('R08','2026-11-21 02:00:00','2026-11-22 01:00:00','01:00:00','completed',2,'',8,'C04'),('R09','2026-11-24 13:00:00','2026-11-25 12:00:00','02:00:00','completed',6,'VIP馆',4,'C05'),('R10','2026-11-27 13:00:00','2026-11-28 12:00:00','02:00:00','completed',6,'VIP馆',4,'C05'),('R11','2026-11-26 12:00:00','2026-11-27 11:00:00','02:00:00','completed',4,'',6,'C01'),('R12','2026-12-01 11:30:00','2026-12-03 11:00:00','01:00:00','reserved',4,'',1,'C01'),('R13','2026-12-02 02:00:00','2026-12-04 02:00:00','02:00:00','reserved',3,'',2,'C03'),('R14','2026-12-02 12:00:00','2026-12-05 12:00:00','01:00:00','reserved',4,'',6,'C01'),('R15','2026-12-02 07:30:00','2026-12-06 07:00:00','02:00:00','reserved',6,'',4,'C02'),('R16','2026-11-27 10:30:00','2026-12-08 10:00:00','01:00:00','canceled',4,'临时出差',1,'C02'),('R17','2026-11-28 11:10:00','2026-12-09 11:00:00','01:00:00','canceled',2,'预约错场地',2,'C04'),('R18','2026-12-10 09:10:00','2026-12-10 10:00:00','01:00:00','canceled',4,'临时有事',6,'C01'),('R19','2026-12-02 08:00:00','2026-12-07 08:00:00','01:00:00','canceled',2,'待支付',7,'C06');
/*!40000 ALTER TABLE `reservation` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_res_bi_balance` BEFORE INSERT ON `reservation` FOR EACH ROW BEGIN
	DECLARE v_bal DECIMAL(12,2);
	SELECT g_balance INTO v_bal FROM guest WHERE g_id = NEW.g_id;
	IF v_bal IS NULL THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'guest not found';
	ELSEIF v_bal < 0 THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'negative balance, reservation denied';
	END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_res_bi_conflict` BEFORE INSERT ON `reservation` FOR EACH ROW BEGIN
	IF private_func_is_conflict(NEW.court_id, NEW.res_time, NEW.res_duration) = 1 THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'slot already booked';
	END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
DROP TABLE IF EXISTS `resv_alert`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `resv_alert` (
  `alert_id` bigint NOT NULL AUTO_INCREMENT,
  `res_id` varchar(64) NOT NULL,
  `alert_msg` varchar(256) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `handled` tinyint NOT NULL DEFAULT '0',
  PRIMARY KEY (`alert_id`),
  UNIQUE KEY `uk_resv_alert` (`res_id`),
  KEY `idx_va_time` (`created_at`),
  CONSTRAINT `fk_va_resv` FOREIGN KEY (`res_id`) REFERENCES `reservation` (`res_id`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `resv_alert` WRITE;
/*!40000 ALTER TABLE `resv_alert` DISABLE KEYS */;
INSERT INTO `resv_alert` VALUES (1,'R12','预约已结束 1672 分钟，待确认离场','2026-12-04 23:52:07',0),(2,'R13','预约已结束 712 分钟，待确认离场','2026-12-04 23:52:07',0);
/*!40000 ALTER TABLE `resv_alert` ENABLE KEYS */;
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
INSERT INTO `systemconfig` VALUES ('bill_timeout_min','30'),('bill_warn_lead_min','10'),('delay_leveldown','false'),('enable_discount','true'),('enable_level_down','true'),('enable_ratio','true'),('enable_reg','true'),('enable_reserve','true'),('enable_sms_code_expire','true'),('enable_tel_change','true'),('recharge_timeout_min','30'),('sms_expire_after_sec','900'),('sys_ver','v1.0');
/*!40000 ALTER TABLE `systemconfig` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `v_admin_alert`;
/*!50001 DROP VIEW IF EXISTS `v_admin_alert`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_admin_alert` AS SELECT 
 1 AS `alert_type`,
 1 AS `alert_id`,
 1 AS `ref_id`,
 1 AS `alert_msg`,
 1 AS `created_at`,
 1 AS `handled`*/;
SET character_set_client = @saved_cs_client;
DROP TABLE IF EXISTS `v_court_daily_utilization`;
/*!50001 DROP VIEW IF EXISTS `v_court_daily_utilization`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_court_daily_utilization` AS SELECT 
 1 AS `res_date`,
 1 AS `court_id`,
 1 AS `util_ratio`*/;
SET character_set_client = @saved_cs_client;
DROP TABLE IF EXISTS `v_court_day_schedule`;
/*!50001 DROP VIEW IF EXISTS `v_court_day_schedule`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_court_day_schedule` AS SELECT 
 1 AS `res_date`,
 1 AS `court_id`,
 1 AS `court_name`,
 1 AS `court_loc`,
 1 AS `res_time`,
 1 AS `res_end_time`,
 1 AS `res_duration`,
 1 AS `res_status`,
 1 AS `slot_state`,
 1 AS `res_id`,
 1 AS `g_id`,
 1 AS `g_name`*/;
SET character_set_client = @saved_cs_client;
DROP TABLE IF EXISTS `v_court_rate`;
/*!50001 DROP VIEW IF EXISTS `v_court_rate`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_court_rate` AS SELECT 
 1 AS `court_id`,
 1 AS `court_name`,
 1 AS `court_loc`,
 1 AS `court_basic_p`,
 1 AS `court_adv_day`,
 1 AS `rate_windows`,
 1 AS `closed_windows`*/;
SET character_set_client = @saved_cs_client;
DROP TABLE IF EXISTS `v_daily_revenue`;
/*!50001 DROP VIEW IF EXISTS `v_daily_revenue`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_daily_revenue` AS SELECT 
 1 AS `pay_date`,
 1 AS `bill_amount`,
 1 AS `recharge_amount`,
 1 AS `refund_amount`,
 1 AS `net_amount`,
 1 AS `doc_cnt`*/;
SET character_set_client = @saved_cs_client;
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
 1 AS `refund_amt`,
 1 AS `refund_ratio`,
 1 AS `status`,
 1 AS `payment`,
 1 AS `occurred_at`,
 1 AS `admin_cancel`,
 1 AS `is_cash`*/;
SET character_set_client = @saved_cs_client;
DROP TABLE IF EXISTS `v_guest_consumption`;
/*!50001 DROP VIEW IF EXISTS `v_guest_consumption`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_guest_consumption` AS SELECT 
 1 AS `g_id`,
 1 AS `g_name`,
 1 AS `g_tel`,
 1 AS `lv_id`,
 1 AS `lv_name`,
 1 AS `lv_discount`,
 1 AS `g_total_cost`,
 1 AS `g_total_res`,
 1 AS `g_refund_res`,
 1 AS `keep_ratio`,
 1 AS `g_balance`,
 1 AS `g_status`,
 1 AS `g_reg_time`*/;
SET character_set_client = @saved_cs_client;
DROP TABLE IF EXISTS `v_level_distribution`;
/*!50001 DROP VIEW IF EXISTS `v_level_distribution`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_level_distribution` AS SELECT 
 1 AS `lv_id`,
 1 AS `lv_name`,
 1 AS `lv_order`,
 1 AS `lv_discount`,
 1 AS `member_cnt`,
 1 AS `total_cost`,
 1 AS `avg_cost`*/;
SET character_set_client = @saved_cs_client;
DROP TABLE IF EXISTS `v_monthly_revenue`;
/*!50001 DROP VIEW IF EXISTS `v_monthly_revenue`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_monthly_revenue` AS SELECT 
 1 AS `month`,
 1 AS `bill_amount`,
 1 AS `recharge_amount`,
 1 AS `refund_amount`,
 1 AS `net_amount`,
 1 AS `doc_cnt`*/;
SET character_set_client = @saved_cs_client;
DROP TABLE IF EXISTS `v_payment_channel`;
/*!50001 DROP VIEW IF EXISTS `v_payment_channel`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_payment_channel` AS SELECT 
 1 AS `payment`,
 1 AS `bill_amount`,
 1 AS `recharge_amount`,
 1 AS `refund_amount`,
 1 AS `net_amount`,
 1 AS `doc_cnt`*/;
SET character_set_client = @saved_cs_client;
DROP TABLE IF EXISTS `v_pending_bill`;
/*!50001 DROP VIEW IF EXISTS `v_pending_bill`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_pending_bill` AS SELECT 
 1 AS `bill_id`,
 1 AS `res_id`,
 1 AS `g_id`,
 1 AS `g_name`,
 1 AS `g_tel`,
 1 AS `court_id`,
 1 AS `court_name`,
 1 AS `res_time`,
 1 AS `bill_needpay`,
 1 AS `bill_status`,
 1 AS `res_generate_time`,
 1 AS `age_min`*/;
SET character_set_client = @saved_cs_client;
DROP TABLE IF EXISTS `v_query_reservation_info`;
/*!50001 DROP VIEW IF EXISTS `v_query_reservation_info`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_query_reservation_info` AS SELECT 
 1 AS `res_id`,
 1 AS `res_generate_time`,
 1 AS `g_tel`,
 1 AS `g_name`,
 1 AS `lv_id`,
 1 AS `court_name`,
 1 AS `court_loc`,
 1 AS `court_basic_p`,
 1 AS `res_time`,
 1 AS `res_duration`,
 1 AS `res_end_time`,
 1 AS `res_status`,
 1 AS `res_total_costumers`,
 1 AS `res_msg`,
 1 AS `bill_id`,
 1 AS `bill_ori_cost`,
 1 AS `bill_feex_ss`,
 1 AS `bill_disc_ss`,
 1 AS `bill_needpay`,
 1 AS `bill_paid`,
 1 AS `bill_status`,
 1 AS `bill_refund_amt`,
 1 AS `bill_refund_t`,
 1 AS `bill_payment`,
 1 AS `bill_paytime`*/;
SET character_set_client = @saved_cs_client;
DROP TABLE IF EXISTS `v_refund_summary`;
/*!50001 DROP VIEW IF EXISTS `v_refund_summary`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_refund_summary` AS SELECT 
 1 AS `rf_rule_id`,
 1 AS `rf_rule_hour`,
 1 AS `rf_rule_ratio`,
 1 AS `refund_cnt`,
 1 AS `refund_amt`,
 1 AS `retained_amt`*/;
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
DROP TABLE IF EXISTS `v_system_daily_income`;
/*!50001 DROP VIEW IF EXISTS `v_system_daily_income`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_system_daily_income` AS SELECT 
 1 AS `Date`,
 1 AS `Amount`*/;
SET character_set_client = @saved_cs_client;
DROP TABLE IF EXISTS `v_weekly_revenue`;
/*!50001 DROP VIEW IF EXISTS `v_weekly_revenue`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_weekly_revenue` AS SELECT 
 1 AS `week_start`,
 1 AS `bill_amount`,
 1 AS `recharge_amount`,
 1 AS `refund_amount`,
 1 AS `net_amount`,
 1 AS `doc_cnt`*/;
SET character_set_client = @saved_cs_client;
/*!50106 SET @save_time_zone= @@TIME_ZONE */ ;
/*!50106 DROP EVENT IF EXISTS `ev_bill_timeout` */;
DELIMITER ;;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;;
/*!50003 SET character_set_client  = utf8mb4 */ ;;
/*!50003 SET character_set_results = utf8mb4 */ ;;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;;
/*!50003 SET @saved_time_zone      = @@time_zone */ ;;
/*!50003 SET time_zone             = '+08:00' */ ;;
/*!50106 CREATE*/ /*!50117 DEFINER=`root`@`localhost`*/ /*!50106 EVENT `ev_bill_timeout` ON SCHEDULE EVERY 5 MINUTE STARTS '2026-12-04 23:52:26' ON COMPLETION NOT PRESERVE ENABLE DO BEGIN
	DECLARE v_cnt  INT DEFAULT 0;
	DECLARE v_code INT DEFAULT 0;
	DECLARE v_msg  VARCHAR(128);
	CALL proc_timeout_bills(NULL, v_cnt, v_code, v_msg);
END */ ;;
/*!50003 SET time_zone             = @saved_time_zone */ ;;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;;
/*!50003 SET character_set_client  = @saved_cs_client */ ;;
/*!50003 SET character_set_results = @saved_cs_results */ ;;
/*!50003 SET collation_connection  = @saved_col_connection */ ;;
/*!50106 DROP EVENT IF EXISTS `ev_daily_level` */;;
DELIMITER ;;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;;
/*!50003 SET character_set_client  = utf8mb4 */ ;;
/*!50003 SET character_set_results = utf8mb4 */ ;;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;;
/*!50003 SET @saved_time_zone      = @@time_zone */ ;;
/*!50003 SET time_zone             = '+08:00' */ ;;
/*!50106 CREATE*/ /*!50117 DEFINER=`root`@`localhost`*/ /*!50106 EVENT `ev_daily_level` ON SCHEDULE EVERY 1 DAY STARTS '2026-12-05 03:00:00' ON COMPLETION NOT PRESERVE ENABLE DO BEGIN
	DECLARE v_cnt  INT DEFAULT 0;
	DECLARE v_code INT DEFAULT 0;
	DECLARE v_msg  VARCHAR(128);
	CALL proc_recalc_all_levels(v_cnt, v_code, v_msg);
END */ ;;
/*!50003 SET time_zone             = @saved_time_zone */ ;;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;;
/*!50003 SET character_set_client  = @saved_cs_client */ ;;
/*!50003 SET character_set_results = @saved_cs_results */ ;;
/*!50003 SET collation_connection  = @saved_col_connection */ ;;
/*!50106 DROP EVENT IF EXISTS `ev_recharge_timeout` */;;
DELIMITER ;;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;;
/*!50003 SET character_set_client  = utf8mb4 */ ;;
/*!50003 SET character_set_results = utf8mb4 */ ;;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;;
/*!50003 SET @saved_time_zone      = @@time_zone */ ;;
/*!50003 SET time_zone             = '+08:00' */ ;;
/*!50106 CREATE*/ /*!50117 DEFINER=`root`@`localhost`*/ /*!50106 EVENT `ev_recharge_timeout` ON SCHEDULE EVERY 10 MINUTE STARTS '2026-12-04 23:52:26' ON COMPLETION NOT PRESERVE ENABLE DO BEGIN
	DECLARE v_cnt  INT DEFAULT 0;
	DECLARE v_code INT DEFAULT 0;
	DECLARE v_msg  VARCHAR(128);
	CALL proc_timeout_recharges(NULL, v_cnt, v_code, v_msg);
END */ ;;
/*!50003 SET time_zone             = @saved_time_zone */ ;;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;;
/*!50003 SET character_set_client  = @saved_cs_client */ ;;
/*!50003 SET character_set_results = @saved_cs_results */ ;;
/*!50003 SET collation_connection  = @saved_col_connection */ ;;
/*!50106 DROP EVENT IF EXISTS `ev_timeout_warn` */;;
DELIMITER ;;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;;
/*!50003 SET character_set_client  = utf8mb4 */ ;;
/*!50003 SET character_set_results = utf8mb4 */ ;;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;;
/*!50003 SET @saved_time_zone      = @@time_zone */ ;;
/*!50003 SET time_zone             = '+08:00' */ ;;
/*!50106 CREATE*/ /*!50117 DEFINER=`root`@`localhost`*/ /*!50106 EVENT `ev_timeout_warn` ON SCHEDULE EVERY 5 MINUTE STARTS '2026-12-04 23:52:26' ON COMPLETION NOT PRESERVE ENABLE DO BEGIN
	DECLARE v_cnt  INT DEFAULT 0;
	DECLARE v_code INT DEFAULT 0;
	DECLARE v_msg  VARCHAR(128);
	CALL proc_timeout_warn(v_cnt, v_code, v_msg);
END */ ;;
/*!50003 SET time_zone             = @saved_time_zone */ ;;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;;
/*!50003 SET character_set_client  = @saved_cs_client */ ;;
/*!50003 SET character_set_results = @saved_cs_results */ ;;
/*!50003 SET collation_connection  = @saved_col_connection */ ;;
DELIMITER ;
/*!50106 SET TIME_ZONE= @save_time_zone */ ;
/*!50003 DROP FUNCTION IF EXISTS `private_func_get_fee_ratio` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`127.0.0.1` FUNCTION `private_func_get_fee_ratio`(
	p_court VARCHAR(64),
	p_time  DATETIME) RETURNS decimal(10,2)
    READS SQL DATA
BEGIN
	DECLARE v_ratio DECIMAL(10,2) DEFAULT NULL;

	SELECT MAX(cr.cost_ratio) INTO v_ratio
	FROM costrule cr
	JOIN apply_costrule ac ON ac.cost_rule_id = cr.cost_rule_id
	WHERE ac.court_id = p_court
		AND (cr.cost_wkmask IS NULL
		     OR MOD(FLOOR(cr.cost_wkmask / POW(2, WEEKDAY(p_time))), 2) = 1)
		AND (cr.cost_startdate IS NULL OR p_time >= cr.cost_startdate)
		AND (cr.cost_enddate   IS NULL OR p_time <= cr.cost_enddate)
		AND TIME(p_time) >= cr.cost_starttime
		AND TIME(p_time) <  cr.cost_endtime;

	RETURN IFNULL(v_ratio, 1.00);
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP FUNCTION IF EXISTS `private_func_is_conflict` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`127.0.0.1` FUNCTION `private_func_is_conflict`(
	p_court    VARCHAR(64),
	p_time     DATETIME,
	p_duration TIME) RETURNS tinyint
    READS SQL DATA
BEGIN
	DECLARE v_cnt INT DEFAULT 0;
	DECLARE v_end DATETIME;

	SET v_end = ADDTIME(p_time, p_duration);

	SELECT COUNT(*) INTO v_cnt
	FROM reservation
	WHERE court_id = p_court
		AND res_status IN ('await','reserved','completed')
		AND p_time < ADDTIME(res_time, res_duration)
		AND res_time < v_end;

	RETURN IF(v_cnt > 0, 1, 0);
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP FUNCTION IF EXISTS `private_func_is_cross_ratio` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`127.0.0.1` FUNCTION `private_func_is_cross_ratio`(
	p_court    VARCHAR(64),
	p_time     DATETIME,
	p_duration TIME) RETURNS tinyint
    READS SQL DATA
BEGIN
	DECLARE v_end DATETIME;
	DECLARE v_cnt INT DEFAULT 0;

	SET v_end = ADDTIME(p_time, p_duration);

	SELECT COUNT(*) INTO v_cnt
	FROM costrule cr
	JOIN apply_costrule ac ON ac.cost_rule_id = cr.cost_rule_id
	WHERE ac.court_id = p_court
		AND (cr.cost_wkmask IS NULL
		     OR MOD(FLOOR(cr.cost_wkmask / POW(2, WEEKDAY(p_time))), 2) = 1)
		AND (cr.cost_startdate IS NULL OR p_time >= cr.cost_startdate)
		AND (cr.cost_enddate   IS NULL OR p_time <= cr.cost_enddate)
		AND (   (TIME(p_time) < cr.cost_starttime AND cr.cost_starttime < TIME(v_end))
		     OR (TIME(p_time) < cr.cost_endtime   AND cr.cost_endtime   < TIME(v_end)));

	RETURN IF(v_cnt > 0, 1, 0);
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP FUNCTION IF EXISTS `private_func_is_disabled_dur` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`127.0.0.1` FUNCTION `private_func_is_disabled_dur`(
	p_court    VARCHAR(64),
	p_time     DATETIME,
	p_duration TIME) RETURNS tinyint
    READS SQL DATA
BEGIN
	DECLARE v_end DATETIME;
	DECLARE v_cnt INT DEFAULT 0;

	SET v_end = ADDTIME(p_time, p_duration);

	SELECT COUNT(*) INTO v_cnt
	FROM disablerule dr
	JOIN apply_disablerule ad ON ad.dis_rule_id = dr.dis_rule_id
	WHERE ad.court_id = p_court
		AND TIME(p_time) < dr.dis_endtime
		AND dr.dis_starttime < TIME(v_end)
		AND CASE dr.dis_rule_loop
			WHEN 'once' THEN
				p_time >= dr.dis_startdate AND p_time <= dr.dis_enddate
			WHEN 'daily' THEN
				p_time >= dr.dis_startdate AND p_time <= dr.dis_enddate
			WHEN 'weekly' THEN
				p_time >= dr.dis_startdate AND p_time <= dr.dis_enddate
				AND MOD(FLOOR(dr.dis_wkmask / POW(2, WEEKDAY(p_time))), 2) = 1
			WHEN 'monthly' THEN
				(DAYOFMONTH(dr.dis_startdate) <= DAYOFMONTH(dr.dis_enddate)
				 AND DAYOFMONTH(p_time) >= DAYOFMONTH(dr.dis_startdate)
				 AND DAYOFMONTH(p_time) <= DAYOFMONTH(dr.dis_enddate))
				OR
				(DAYOFMONTH(dr.dis_startdate) > DAYOFMONTH(dr.dis_enddate)
				 AND (DAYOFMONTH(p_time) >= DAYOFMONTH(dr.dis_startdate)
				      OR DAYOFMONTH(p_time) <= DAYOFMONTH(dr.dis_enddate)))
			WHEN 'yearly' THEN
				(MONTH(dr.dis_startdate) * 100 + DAYOFMONTH(dr.dis_startdate)
					<= MONTH(dr.dis_enddate) * 100 + DAYOFMONTH(dr.dis_enddate)
				 AND MONTH(p_time) * 100 + DAYOFMONTH(p_time)
					>= MONTH(dr.dis_startdate) * 100 + DAYOFMONTH(dr.dis_startdate)
				 AND MONTH(p_time) * 100 + DAYOFMONTH(p_time)
					<= MONTH(dr.dis_enddate) * 100 + DAYOFMONTH(dr.dis_enddate))
				OR
				(MONTH(dr.dis_startdate) * 100 + DAYOFMONTH(dr.dis_startdate)
					> MONTH(dr.dis_enddate) * 100 + DAYOFMONTH(dr.dis_enddate)
				 AND (MONTH(p_time) * 100 + DAYOFMONTH(p_time)
					>= MONTH(dr.dis_startdate) * 100 + DAYOFMONTH(dr.dis_startdate)
				      OR MONTH(p_time) * 100 + DAYOFMONTH(p_time)
					<= MONTH(dr.dis_enddate) * 100 + DAYOFMONTH(dr.dis_enddate)))
			ELSE FALSE
		END;

	RETURN IF(v_cnt > 0, 1, 0);
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `demo_cursor_walk` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`127.0.0.1` PROCEDURE `demo_cursor_walk`()
BEGIN
	DECLARE v_done INT DEFAULT 0;
	DECLARE v_seq  INT DEFAULT 0;
	DECLARE v_gid  INT;
	DECLARE v_name VARCHAR(256);
	DECLARE v_cost DECIMAL(10,2);
	DECLARE v_lv   VARCHAR(64);

	DECLARE cur_guest CURSOR FOR
		SELECT g_id, g_name, g_total_cost, lv_id
		FROM guest
		ORDER BY g_id;

	DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

	DROP TEMPORARY TABLE IF EXISTS tmp_walk;
	CREATE TEMPORARY TABLE tmp_walk (
		seq INT, g_id INT, g_name VARCHAR(256), g_total_cost DECIMAL(10,2), lv_id VARCHAR(64)
	);

	OPEN cur_guest;

	read_loop: LOOP
		FETCH cur_guest INTO v_gid, v_name, v_cost, v_lv;

		IF v_done = 1 THEN
			LEAVE read_loop;
		END IF;

		SET v_seq = v_seq + 1;
		INSERT INTO tmp_walk VALUES (v_seq, v_gid, v_name, v_cost, v_lv);
	END LOOP;

	CLOSE cur_guest;

	SELECT * FROM tmp_walk ORDER BY seq;
	DROP TEMPORARY TABLE IF EXISTS tmp_walk;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `proc_buy_level` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `proc_buy_level`(
	IN  p_gid   INT,
	IN  p_lv_id VARCHAR(64),
	OUT p_code  INT,
	OUT p_msg   VARCHAR(128))
BEGIN
	DECLARE v_type  VARCHAR(16);
	DECLARE v_order INT;
	DECLARE v_row   INT DEFAULT 0;

	SET p_code = 0, p_msg = '';

	SELECT lv_type, lv_order INTO v_type, v_order
	  FROM guestlevel WHERE lv_id = p_lv_id;

	IF v_type IS NULL THEN
		SET p_code = 404, p_msg = 'level not found';
	ELSEIF v_type <> 'buyout' THEN
		SET p_code = 409, p_msg = 'not a buyout level';
	ELSE
		UPDATE guest
		SET lv_id = p_lv_id, g_lv_floor = v_order
		WHERE g_id = p_gid;

		SET v_row = ROW_COUNT();

		IF v_row = 0 THEN
			SET p_code = 404, p_msg = 'guest not found';
		ELSE
			SET p_code = 200, p_msg = CONCAT('bought ', p_lv_id);
		END IF;
	END IF;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `proc_cancel_reservation` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `proc_cancel_reservation`(  -- review requested
	IN  p_res_id VARCHAR(64),
	IN  p_admin  TINYINT,
	OUT p_code   INT,
	OUT p_msg    VARCHAR(128))
BEGIN
	DECLARE v_gid     INT;
	DECLARE v_rstatus VARCHAR(16);
	DECLARE v_start   DATETIME;
	DECLARE v_bill    VARCHAR(64);
	DECLARE v_bstatus VARCHAR(16);
	DECLARE v_paid    DECIMAL(10,2);
	DECLARE v_hours   INT;
	DECLARE v_ratio   DECIMAL(10,2) DEFAULT 0.00;
	DECLARE v_amt     DECIMAL(10,2) DEFAULT 0.00;
	DECLARE v_rule    VARCHAR(64);

	SET p_code = 0, p_msg = '';

	SELECT r.g_id, r.res_status, r.res_time
	  INTO v_gid, v_rstatus, v_start
	  FROM reservation r
	 WHERE r.res_id = p_res_id;

	IF v_gid IS NULL THEN
		SET p_code = 404, p_msg = 'reservation not found';

	ELSEIF v_rstatus NOT IN ('await','reserved') THEN
		SET p_code = 409, p_msg = CONCAT('illegal state: ', v_rstatus);

	ELSE
		SELECT bill_id, bill_status, bill_paid
		  INTO v_bill, v_bstatus, v_paid
		  FROM bill WHERE res_id = p_res_id LIMIT 1;

		IF v_bstatus = 'paid' THEN
			SET v_hours = TIMESTAMPDIFF(HOUR, NOW(), v_start);

			SELECT rf_rule_id, rf_rule_ratio
			  INTO v_rule, v_ratio
			  FROM refundrule
			 WHERE rf_rule_hour <= v_hours
			 ORDER BY rf_rule_hour DESC
			 LIMIT 1;

			SET v_ratio = IFNULL(v_ratio, 0.00);
			SET v_amt   = ROUND(v_paid * v_ratio, 2);

			UPDATE bill
			   SET bill_status       = 'refunded',
			       bill_refund_p     = v_ratio,
			       bill_refund_amt   = v_amt,
			       bill_refund_t     = NOW(),
			       rf_rule_id        = v_rule,
			       bill_admin_cancel = IF(COALESCE(p_admin, 0) = 1, 1, bill_admin_cancel)
			 WHERE bill_id = v_bill;

			UPDATE guest SET g_balance = g_balance + v_amt WHERE g_id = v_gid;

		ELSE
			UPDATE bill
			   SET bill_status       = 'canceled',
			       bill_admin_cancel = IF(COALESCE(p_admin, 0) = 1, 1, bill_admin_cancel)
			 WHERE bill_id = v_bill AND bill_status = 'await';
		END IF;

		UPDATE reservation
		   SET res_status = 'canceled'
		 WHERE res_id = p_res_id;

		SET p_code = 200;
		SET p_msg  = CONCAT('canceled, ratio=', v_ratio, ', refund=', v_amt);
	END IF;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `proc_confirm_complete` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `proc_confirm_complete`(
	IN  p_res_id VARCHAR(64),
	OUT p_code   INT,
	OUT p_msg    VARCHAR(128))
BEGIN
	DECLARE v_status VARCHAR(16);
	DECLARE v_end    DATETIME;

	SET p_code = 0, p_msg = '';

	SELECT res_status, ADDTIME(res_time, res_duration)
	  INTO v_status, v_end
	  FROM reservation
	 WHERE res_id = p_res_id;

	IF v_status IS NULL THEN
		SET p_code = 404, p_msg = 'reservation not found';
	ELSEIF v_status = 'completed' THEN
		SET p_code = 200, p_msg = 'already completed';
	ELSEIF v_status <> 'reserved' THEN
		SET p_code = 409, p_msg = CONCAT('illegal state: ', v_status);
	ELSEIF v_end > NOW() THEN
		SET p_code = 409, p_msg = 'not ended yet';
	ELSE
		UPDATE reservation SET res_status = 'completed' WHERE res_id = p_res_id;
		UPDATE bill SET bill_status = 'completed'
		 WHERE res_id = p_res_id AND bill_status = 'paid';
		UPDATE resv_alert SET handled = 1 WHERE res_id = p_res_id;

		SET p_code = 200, p_msg = 'completed';
	END IF;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `proc_create_reservation` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`127.0.0.1` PROCEDURE `proc_create_reservation`(
	IN	p_tel				VARCHAR(32),
	IN	p_court			VARCHAR(64),
	IN	p_time			DATETIME,
	IN	p_duration		TIME,
	IN	p_people			INT,
	IN	p_remark			VARCHAR(256),
	OUT	p_res_id			VARCHAR(64),
	OUT	p_bill_id			VARCHAR(64),
	OUT	p_code			INT,
	OUT	p_msg				VARCHAR(128))
BEGIN
	
	DECLARE v_gid INT;
	DECLARE v_status ENUM('normal','suspend');
	DECLARE v_balance DECIMAL(10,2);
	DECLARE v_adv INT;
	DECLARE v_days INT;
	DECLARE v_on VARCHAR(16);
	DECLARE v_maxdur INT DEFAULT 14400;
	DECLARE v_ori DECIMAL(10,2);
	DECLARE v_ratio DECIMAL(10,2);
	DECLARE v_disc DECIMAL(10,2);
	DECLARE v_need DECIMAL(10,2);
	DECLARE v_qcode INT DEFAULT 0;
	DECLARE v_qmsg VARCHAR(128);
	DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_code = 500, p_msg = 'internal error';
    END;
	
	SET p_code = 0, p_msg = '', p_res_id = NULL, p_bill_id = NULL;

	IF p_tel IS NULL OR p_court IS NULL OR p_time IS NULL OR p_duration IS NULL THEN
		SET p_code = 400, p_msg = 'invalid params';
	ELSEIF TIME_TO_SEC(p_duration) <= 0 OR TIME_TO_SEC(p_duration) > v_maxdur THEN
		SET p_code = 400, p_msg = 'invalid duration';
	ELSE
		SET v_on = COALESCE((SELECT sconfig_value FROM systemconfig WHERE sconfig_key = 'enable_reserve'), 'false');
		SELECT g_id, g_status, g_balance INTO v_gid, v_status, v_balance
		FROM guest WHERE g_tel = p_tel LIMIT 1;
		SELECT court_adv_day INTO v_adv FROM court WHERE court_id = p_court;

		IF v_on <> 'true' THEN
			SET p_code = 403, p_msg = 'reserve disabled';
		ELSEIF v_gid IS NULL THEN
			SET p_code = 404, p_msg = 'not found user';
		ELSEIF v_adv IS NULL THEN
			SET p_code = 404, p_msg = 'not found court';
		ELSEIF v_status <> 'normal' THEN
			SET p_code = 403, p_msg = 'account was suspended';
		ELSEIF v_balance < 0 THEN
			SET p_code = 403, p_msg = 'negative balance, please recharge';
		ELSE
			SET v_days = DATEDIFF(DATE(p_time), CURDATE());
			IF p_time < NOW() THEN
				SET p_code = 400, p_msg = 'time is in the past';
			ELSEIF v_days > v_adv THEN
				SET p_code = 400, p_msg = CONCAT('out of window, advance ', v_adv, ' days');
			ELSEIF private_func_is_disabled_dur(p_court, p_time, p_duration) = 1 THEN
				SET p_code = 403, p_msg = 'court disabled at that time';
			ELSEIF private_func_is_cross_ratio(p_court, p_time, p_duration) = 1 THEN
				SET p_code = 409, p_msg = 'order crosses rate periods, please split';
			ELSEIF private_func_is_conflict(p_court, p_time, p_duration) = 1 THEN
				SET p_code = 409, p_msg = 'slot already booked';
			ELSE
				SET p_res_id = CONCAT('R', DATE_FORMAT(NOW(), '%Y%m%d%H%i%s'),
				                      LPAD(FLOOR(RAND() * 1000), 3, '0'));
				START TRANSACTION;
					INSERT INTO reservation (res_id, g_id, court_id, res_time, res_duration,
					                         res_status, res_total_costumers, res_msg)
					VALUES (p_res_id, v_gid, p_court, p_time, p_duration,
					        'await', COALESCE(p_people, 1), p_remark);

					CALL proc_quote_price(p_tel, p_court, p_time, p_duration,
					                      v_ori, v_ratio, v_disc, v_need, v_qcode, v_qmsg);
					SET p_bill_id = CONCAT('B', DATE_FORMAT(NOW(), '%Y%m%d%H%i%s'),
					                       LPAD(FLOOR(RAND() * 1000), 3, '0'));
					INSERT INTO bill (bill_id, res_id, bill_ori_cost, bill_feex_ss, bill_disc_ss,
					                  bill_needpay, bill_status)
					VALUES (p_bill_id, p_res_id, v_ori, v_ratio, v_disc, v_need, 'await');
				COMMIT;
				SET p_code = 201, p_msg = CONCAT('ok, res_id=', p_res_id, ', bill_id=', p_bill_id);
			END IF;
		END IF;
	END IF;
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
/*!50003 DROP PROCEDURE IF EXISTS `proc_mark_recharge_status` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`127.0.0.1` PROCEDURE `proc_mark_recharge_status`(
	IN	p_rc_id			VARCHAR(64),
	IN	p_status		VARCHAR(16),
	OUT	p_code			INT,
	OUT	p_msg				VARCHAR(128))
BEGIN
	
	DECLARE v_cur VARCHAR(16);
	DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_code = 500, p_msg = 'internal error';
    END;
	
	SET p_code = 0, p_msg = '';
	SELECT recharge_status INTO v_cur FROM recharge WHERE recharge_id = p_rc_id;
	IF v_cur IS NULL THEN
		SET p_code = 404, p_msg = 'not found';
	ELSEIF p_status = 'to_refund' THEN
		IF v_cur <> 'paid' THEN
			SET p_code = 409, p_msg = CONCAT('illegal state: ', v_cur);
		ELSE
			UPDATE recharge SET recharge_status = 'to_refund' WHERE recharge_id = p_rc_id;
			SET p_code = 200, p_msg = 'marked to_refund';
		END IF;
	ELSEIF p_status = 'refunded' THEN
		IF v_cur <> 'to_refund' THEN
			SET p_code = 409, p_msg = CONCAT('illegal state: ', v_cur);
		ELSE
			UPDATE recharge
			SET recharge_status = 'refunded', recharge_refund_t = NOW()
			WHERE recharge_id = p_rc_id;
			SET p_code = 200, p_msg = 'marked refunded';
		END IF;
	ELSE
		SET p_code = 400, p_msg = 'invalid target status';
	END IF;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `proc_pay_bill` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`127.0.0.1` PROCEDURE `proc_pay_bill`(
	IN	p_bill_id		VARCHAR(64),
	IN	p_payment		VARCHAR(128),
	OUT	p_code			INT,
	OUT	p_msg				VARCHAR(128))
BEGIN
	
	DECLARE v_status VARCHAR(16);
	DECLARE v_need DECIMAL(10,2);
	DECLARE v_resstatus VARCHAR(16);
	DECLARE v_row INT DEFAULT 0;
	DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_code = 500, p_msg = 'internal error';
    END;
	
	SET p_code = 0, p_msg = '';
	SELECT b.bill_status, b.bill_needpay, r.res_status INTO v_status, v_need, v_resstatus
	FROM bill b LEFT JOIN reservation r ON r.res_id = b.res_id
	WHERE b.bill_id = p_bill_id;

	IF v_status IS NULL THEN
		SET p_code = 404, p_msg = 'not found';
	ELSEIF v_status = 'paid' THEN
		SET p_code = 200, p_msg = 'already paid';
	ELSEIF v_status <> 'await' THEN
		SET p_code = 409, p_msg = CONCAT('illegal state: ', v_status);
	ELSEIF v_resstatus NOT IN ('await','reserved') THEN
		SET p_code = 409, p_msg = CONCAT('reservation is ', v_resstatus);
	ELSE
		START TRANSACTION;
			UPDATE bill
			SET bill_status  = 'paid',
					bill_paid    = v_need,
					bill_payment = COALESCE(p_payment, 'mock'),
					bill_paytime = NOW()
			WHERE bill_id = p_bill_id AND bill_status = 'await';
			SET v_row = ROW_COUNT();
			IF v_row = 0 THEN
				ROLLBACK;
				SET p_code = 409, p_msg = 'concurrent update';
			ELSE
				COMMIT;
				SET p_code = 200, p_msg = 'paid';
			END IF;
	END IF;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `proc_pay_recharge` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`127.0.0.1` PROCEDURE `proc_pay_recharge`(
	IN	p_rc_id			VARCHAR(64),
	IN	p_payment		VARCHAR(128),
	OUT	p_code			INT,
	OUT	p_msg				VARCHAR(128))
BEGIN
	
	DECLARE v_status VARCHAR(16);
	DECLARE v_row INT DEFAULT 0;
	DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_code = 500, p_msg = 'internal error';
    END;
	
	SET p_code = 0, p_msg = '';
	SELECT recharge_status INTO v_status FROM recharge WHERE recharge_id = p_rc_id;
	IF v_status IS NULL THEN
		SET p_code = 404, p_msg = 'not found';
	ELSEIF v_status = 'paid' THEN
		SET p_code = 200, p_msg = 'already paid';
	ELSEIF v_status <> 'await' THEN
		SET p_code = 409, p_msg = CONCAT('illegal state: ', v_status);
	ELSEIF v_resstatus NOT IN ('await','reserved') THEN
		SET p_code = 409, p_msg = CONCAT('reservation is ', v_resstatus);
	ELSE
		START TRANSACTION;
			UPDATE recharge
			SET recharge_status = 'paid',
					recharge_payment = COALESCE(p_payment, 'mock'),
					recharge_paytime = NOW()
			WHERE recharge_id = p_rc_id AND recharge_status = 'await';
			SET v_row = ROW_COUNT();
			IF v_row = 0 THEN
				ROLLBACK;
				SET p_code = 409, p_msg = 'concurrent update';
			ELSE
				COMMIT;
				SET p_code = 200, p_msg = 'paid';
			END IF;
	END IF;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `proc_quote_price` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`127.0.0.1` PROCEDURE `proc_quote_price`(
	IN	p_tel				VARCHAR(32),
	IN	p_court			VARCHAR(64),
	IN	p_time			DATETIME,
	IN	p_duration		TIME,
	OUT	p_ori				DECIMAL(10,2),
	OUT	p_ratio			DECIMAL(10,2),
	OUT	p_disc			DECIMAL(10,2),
	OUT	p_need			DECIMAL(10,2),
	OUT	p_code			INT,
	OUT	p_msg				VARCHAR(128))
BEGIN
	
	DECLARE v_gid INT;
	DECLARE v_base DECIMAL(10,2);
	DECLARE v_on_ratio VARCHAR(16);
	DECLARE v_on_disc VARCHAR(16);
	DECLARE v_lv_disc DECIMAL(10,2) DEFAULT 0.00;
	DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_code = 500, p_msg = 'internal error';
    END;
	
	SET p_code = 0, p_msg = '', p_ori = NULL, p_ratio = NULL, p_disc = NULL, p_need = NULL;

	IF p_tel IS NULL OR p_court IS NULL OR p_time IS NULL OR p_duration IS NULL THEN
		SET p_code = 400, p_msg = 'invalid params';
	ELSEIF TIME_TO_SEC(p_duration) <= 0 THEN
		SET p_code = 400, p_msg = 'invalid duration';
	ELSE
		SELECT g_id INTO v_gid FROM guest WHERE g_tel = p_tel LIMIT 1;
		SELECT court_basic_p INTO v_base FROM court WHERE court_id = p_court;

		IF v_gid IS NULL THEN
			SET p_code = 404, p_msg = 'not found user';
		ELSEIF v_base IS NULL THEN
			SET p_code = 404, p_msg = 'not found court';
		ELSEIF private_func_is_cross_ratio(p_court, p_time, p_duration) = 1 THEN
			SET p_code = 409, p_msg = 'order crosses rate periods, please split';
		ELSE
			SET p_ori = ROUND(v_base * (TIME_TO_SEC(p_duration) / 3600), 2);

			SET v_on_ratio = COALESCE((SELECT sconfig_value FROM systemconfig WHERE sconfig_key = 'enable_ratio'), 'false');
			IF v_on_ratio = 'true' THEN
				SET p_ratio = private_func_get_fee_ratio(p_court, p_time);
			ELSE
				SET p_ratio = 1.00;
			END IF;

			SET v_on_disc = COALESCE((SELECT sconfig_value FROM systemconfig WHERE sconfig_key = 'enable_discount'), 'false');
			IF v_on_disc = 'true' THEN
				SELECT COALESCE(l.lv_discount, 0.00) INTO v_lv_disc
				FROM guest g JOIN guestlevel l ON l.lv_id = g.lv_id
				WHERE g.g_id = v_gid;
			END IF;
			SET p_disc = v_lv_disc;

			SET p_need = ROUND(p_ori * p_ratio * (1 - p_disc), 2);
			SET p_code = 200, p_msg = 'ok';
		END IF;
	END IF;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `proc_recalc_all_levels` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `proc_recalc_all_levels`(
	OUT p_cnt  INT,
	OUT p_code INT,
	OUT p_msg  VARCHAR(128))
BEGIN
	DECLARE v_done   TINYINT DEFAULT 0;
	DECLARE v_gid    INT;
	DECLARE v_lvid   VARCHAR(64);
	DECLARE v_ttres  INT;
	DECLARE v_ttcost DECIMAL(12,2);
	DECLARE v_rfres  INT;
	DECLARE v_floor  INT;
	DECLARE v_ratio  DECIMAL(4,2);
	DECLARE v_newlv  VARCHAR(64);
	DECLARE v_oldord INT;
	DECLARE v_neword INT;
	DECLARE v_down   VARCHAR(16);

	DECLARE cur CURSOR FOR
		SELECT g.g_id, g.lv_id, g.g_total_res, g.g_total_cost, g.g_refund_res, g.g_lv_floor
		FROM guest g
		JOIN guestlevel l ON l.lv_id = g.lv_id
		WHERE g.g_status = 'normal';

	DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

	SET p_cnt = 0, p_code = 0, p_msg = '';

	SET v_down = COALESCE((SELECT sconfig_value FROM systemconfig
	                        WHERE sconfig_key = 'enable_level_down'), 'true');

	OPEN cur;

	WHILE v_done <> 1 DO
		FETCH cur INTO v_gid, v_lvid, v_ttres, v_ttcost, v_rfres, v_floor;

		IF v_done <> 1 THEN
			SET v_ratio = IF(v_ttres = 0, 1.00, ROUND((v_ttres - v_rfres) / v_ttres, 2));

			SET v_newlv = (SELECT lv_id
			                 FROM guestlevel
			                WHERE lv_type = 'auto'
			                  AND lv_min_cost  <= v_ttcost
			                  AND lv_min_ratio <= v_ratio
			                ORDER BY lv_order DESC
			                LIMIT 1);

			IF v_floor > 0 AND (v_newlv IS NULL
			   OR (SELECT lv_order FROM guestlevel WHERE lv_id = v_newlv) < v_floor) THEN
				SET v_newlv = (SELECT lv_id FROM guestlevel WHERE lv_order = v_floor);
			END IF;

			IF v_newlv IS NOT NULL AND v_newlv <> v_lvid THEN
				SELECT lv_order INTO v_oldord FROM guestlevel WHERE lv_id = v_lvid;
				SELECT lv_order INTO v_neword FROM guestlevel WHERE lv_id = v_newlv;

				IF v_neword > v_oldord THEN
					UPDATE guest SET lv_id = v_newlv WHERE g_id = v_gid;
				ELSEIF v_down = 'true' THEN
					UPDATE guest SET lv_id = v_newlv WHERE g_id = v_gid;
				END IF;
			END IF;

			SET p_cnt = p_cnt + 1;
		END IF;
	END WHILE;

	CLOSE cur;

	SET p_code = 200;
	SET p_msg = CONCAT('recalc ', p_cnt, ' guests');
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `proc_recharge` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`127.0.0.1` PROCEDURE `proc_recharge`(
	IN	p_tel				VARCHAR(32),
	IN	p_amount		DECIMAL(10,2),
	IN	p_bonus			DECIMAL(10,2),
	OUT	p_rc_id			VARCHAR(64),
	OUT	p_code			INT,
	OUT	p_msg				VARCHAR(128))
BEGIN
	
	DECLARE v_gid INT;
	DECLARE v_status ENUM('normal','suspend');
	DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_code = 500, p_msg = 'internal error';
    END;
	
	SET p_code = 0, p_msg = '', p_rc_id = NULL;
	IF p_tel IS NULL OR p_amount IS NULL OR p_amount <= 0 THEN
		SET p_code = 400, p_msg = 'invalid amount';
	ELSEIF p_bonus IS NOT NULL AND p_bonus < 0 THEN
		SET p_code = 400, p_msg = 'invalid bonus';
	ELSE
		SELECT g_id, g_status INTO v_gid, v_status FROM guest WHERE g_tel = p_tel LIMIT 1;
		IF v_gid IS NULL THEN
			SET p_code = 404, p_msg = 'not found user';
		ELSEIF v_status <> 'normal' THEN
			SET p_code = 403, p_msg = 'account was suspended';
		ELSE
			SET p_rc_id = CONCAT('RC', DATE_FORMAT(NOW(), '%Y%m%d%H%i%s'),
			                     LPAD(FLOOR(RAND() * 1000), 3, '0'));
			INSERT INTO recharge (recharge_id, g_id, recharge_amount, recharge_bonus, recharge_status)
			VALUES (p_rc_id, v_gid, p_amount, COALESCE(p_bonus, 0.00), 'await');
			SET p_code = 201, p_msg = 'created';
		END IF;
	END IF;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `proc_refund_after_dis_change` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `proc_refund_after_dis_change`(  -- review requested
	IN  p_rule_id VARCHAR(64),
	OUT p_cnt     INT,
	OUT p_code    INT,
	OUT p_msg     VARCHAR(128))
BEGIN
	DECLARE v_done   INT DEFAULT 0;
	DECLARE v_res    VARCHAR(64);
	DECLARE v_court  VARCHAR(64);
	DECLARE v_time   DATETIME;
	DECLARE v_dur    TIME;
	DECLARE v_rc     INT DEFAULT 0;
	DECLARE v_rm     VARCHAR(128);

	DECLARE cur CURSOR FOR
		SELECT r.res_id, r.court_id, r.res_time, r.res_duration
		  FROM reservation r
		  JOIN apply_disablerule ad ON ad.court_id = r.court_id
		 WHERE ad.dis_rule_id = p_rule_id
		   AND r.res_status IN ('await','reserved');

	DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

	SET p_cnt = 0, p_code = 0, p_msg = '';

	OPEN cur;

	WHILE v_done <> 1 DO
		FETCH cur INTO v_res, v_court, v_time, v_dur;

		IF v_done <> 1 THEN
			IF private_func_is_disabled_dur(v_court, v_time, v_dur) = 1 THEN
				SET v_rc = 0;
				CALL proc_cancel_reservation(v_res, 1, v_rc, v_rm);
				IF v_rc = 200 THEN
					SET p_cnt = p_cnt + 1;
				END IF;
			END IF;
		END IF;
	END WHILE;

	CLOSE cur;

	SET p_code = 200;
	SET p_msg  = CONCAT('affected ', p_cnt);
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
				SET g_status = 'suspend'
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
		COMMIT;
		SET p_code = 200, p_msg = 'ok';
	END IF;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `proc_timeout_bills` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `proc_timeout_bills`(
	IN  p_minutes INT,
	OUT p_cnt     INT,
	OUT p_code    INT,
	OUT p_msg     VARCHAR(128))
BEGIN
	DECLARE v_min INT;
	DECLARE v_row INT DEFAULT 0;

	SET v_min = IFNULL(p_minutes,
	              (SELECT CAST(sconfig_value AS SIGNED) FROM systemconfig
	                WHERE sconfig_key = 'bill_timeout_min'));
	SET v_min = IFNULL(v_min, 30);

	SET p_cnt = 0, p_code = 0, p_msg = '';

	START TRANSACTION;

	UPDATE bill b
	JOIN reservation r ON r.res_id = b.res_id
	SET b.bill_status = 'canceled'
	WHERE b.bill_status = 'await'
	  AND r.res_status = 'await'
	  AND r.res_generate_time < NOW() - INTERVAL v_min MINUTE;

	SET v_row = ROW_COUNT();

	UPDATE reservation r
	JOIN bill b ON b.res_id = r.res_id
	SET r.res_status = 'canceled'
	WHERE r.res_status = 'await'
	  AND b.bill_status = 'canceled';

	COMMIT;

	SET p_cnt = v_row;
	SET p_code = 200;
	SET p_msg = CONCAT('canceled ', v_row, ' bills');
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `proc_timeout_recharges` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `proc_timeout_recharges`(
	IN  p_minutes INT,
	OUT p_cnt     INT,
	OUT p_code    INT,
	OUT p_msg     VARCHAR(128))
BEGIN
	DECLARE v_min INT;

	SET v_min = IFNULL(p_minutes,
	              (SELECT CAST(sconfig_value AS SIGNED) FROM systemconfig
	                WHERE sconfig_key = 'recharge_timeout_min'));
	SET v_min = IFNULL(v_min, 30);

	UPDATE recharge
	SET recharge_status = 'canceled'
	WHERE recharge_status = 'await'
	  AND recharge_time < NOW() - INTERVAL v_min MINUTE;

	SET p_cnt = ROW_COUNT();
	SET p_code = 200;
	SET p_msg = CONCAT('canceled ', p_cnt, ' recharges');
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `proc_timeout_warn` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `proc_timeout_warn`(OUT p_cnt INT, OUT p_code INT, OUT p_msg VARCHAR(128))
BEGIN
	DECLARE v_min  INT;
	DECLARE v_lead INT;

	SET v_min = IFNULL((SELECT CAST(sconfig_value AS SIGNED) FROM systemconfig
	                     WHERE sconfig_key = 'bill_timeout_min'), 30);
	SET v_lead = IFNULL((SELECT CAST(sconfig_value AS SIGNED) FROM systemconfig
	                      WHERE sconfig_key = 'bill_warn_lead_min'), 10);

	INSERT IGNORE INTO bill_alert(bill_id, alert_msg)
	SELECT b.bill_id,
	       CONCAT('待支付账单已等待 ', TIMESTAMPDIFF(MINUTE, r.res_generate_time, NOW()), ' 分钟')
	  FROM bill b
	  JOIN reservation r ON r.res_id = b.res_id
	 WHERE b.bill_status = 'await'
	   AND r.res_status = 'await'
	   AND r.res_generate_time < NOW() - INTERVAL (v_min - v_lead) MINUTE
	   AND r.res_generate_time >= NOW() - INTERVAL v_min MINUTE;

	INSERT IGNORE INTO recharge_alert(recharge_id, alert_msg)
	SELECT rc.recharge_id,
	       CONCAT('待支付充值单已等待 ', TIMESTAMPDIFF(MINUTE, rc.recharge_time, NOW()), ' 分钟')
	  FROM recharge rc
	 WHERE rc.recharge_status = 'await'
	   AND rc.recharge_time < NOW() - INTERVAL (v_min - v_lead) MINUTE
	   AND rc.recharge_time >= NOW() - INTERVAL v_min MINUTE;

	INSERT IGNORE INTO resv_alert(res_id, alert_msg)
	SELECT r.res_id,
	       CONCAT('预约已结束 ', TIMESTAMPDIFF(MINUTE, ADDTIME(r.res_time, r.res_duration), NOW()), ' 分钟，待确认离场')
	  FROM reservation r
	 WHERE r.res_status = 'reserved'
	   AND ADDTIME(r.res_time, r.res_duration) < NOW();

	SET p_cnt = (SELECT (SELECT COUNT(*) FROM bill_alert     WHERE created_at >= NOW() - INTERVAL 5 MINUTE)
	                  + (SELECT COUNT(*) FROM recharge_alert WHERE created_at >= NOW() - INTERVAL 5 MINUTE)
	                  + (SELECT COUNT(*) FROM resv_alert     WHERE created_at >= NOW() - INTERVAL 5 MINUTE));
	SET p_code = 200;
	SET p_msg = CONCAT('alerts in window: ', p_cnt);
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
                   g_pswd_hash = COALESCE(p_hash,      g_pswd_hash)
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
/*!50003 DROP PROCEDURE IF EXISTS `setup_install_config` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`127.0.0.1` PROCEDURE `setup_install_config`()
BEGIN
	DELETE FROM systemconfig;
	
	INSERT INTO systemconfig (sconfig_key, sconfig_value) VALUES
	('sys_ver',         'v1.0'),
	('enable_reg',      'true'),   
	('enable_reserve',  'true'),   
	('enable_discount', 'true'),   
	('enable_ratio',    'true'),   
	('enable_level_down' , 'true'),
	('enable_tel_change' , 'true'),
	('enable_sms_code_expire' , 'true'),
	('sms_expire_after_sec' , '900'),
	('delay_leveldown' , 'false');
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `setup_install_seed` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`127.0.0.1` PROCEDURE `setup_install_seed`()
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `setup_reset_demo` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`127.0.0.1` PROCEDURE `setup_reset_demo`(  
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

USE `db_badminton_mgr`;
/*!50001 DROP VIEW IF EXISTS `v_admin_alert`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_admin_alert` AS select 'bill_timeout' AS `alert_type`,`bill_alert`.`alert_id` AS `alert_id`,`bill_alert`.`bill_id` AS `ref_id`,`bill_alert`.`alert_msg` AS `alert_msg`,`bill_alert`.`created_at` AS `created_at`,`bill_alert`.`handled` AS `handled` from `bill_alert` where (`bill_alert`.`handled` = 0) union all select 'recharge_timeout' AS `recharge_timeout`,`recharge_alert`.`alert_id` AS `alert_id`,`recharge_alert`.`recharge_id` AS `recharge_id`,`recharge_alert`.`alert_msg` AS `alert_msg`,`recharge_alert`.`created_at` AS `created_at`,`recharge_alert`.`handled` AS `handled` from `recharge_alert` where (`recharge_alert`.`handled` = 0) union all select 'reservation_end' AS `reservation_end`,`resv_alert`.`alert_id` AS `alert_id`,`resv_alert`.`res_id` AS `res_id`,`resv_alert`.`alert_msg` AS `alert_msg`,`resv_alert`.`created_at` AS `created_at`,`resv_alert`.`handled` AS `handled` from `resv_alert` where (`resv_alert`.`handled` = 0) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `v_court_daily_utilization`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_court_daily_utilization` AS select `v_court_day_schedule`.`res_date` AS `res_date`,`v_court_day_schedule`.`court_id` AS `court_id`,(sum(time_to_sec(`v_court_day_schedule`.`res_duration`)) / ((24 * 60) * 60)) AS `util_ratio` from `v_court_day_schedule` where (`v_court_day_schedule`.`res_status` in ('await','reserved','completed')) group by `v_court_day_schedule`.`res_date`,`v_court_day_schedule`.`court_id` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `v_court_day_schedule`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_court_day_schedule` AS select cast(`r`.`res_time` as date) AS `res_date`,`r`.`court_id` AS `court_id`,`c`.`court_name` AS `court_name`,`c`.`court_loc` AS `court_loc`,`r`.`res_time` AS `res_time`,addtime(`r`.`res_time`,`r`.`res_duration`) AS `res_end_time`,`r`.`res_duration` AS `res_duration`,`r`.`res_status` AS `res_status`,(case when (`r`.`res_status` in ('reserved','completed')) then 'occupied' when (`r`.`res_status` = 'await') then 'held' else 'free' end) AS `slot_state`,`r`.`res_id` AS `res_id`,`r`.`g_id` AS `g_id`,`g`.`g_name` AS `g_name` from ((`reservation` `r` join `court` `c` on((`c`.`court_id` = `r`.`court_id`))) join `guest` `g` on((`g`.`g_id` = `r`.`g_id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `v_court_rate`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_court_rate` AS select `c`.`court_id` AS `court_id`,`c`.`court_name` AS `court_name`,`c`.`court_loc` AS `court_loc`,`c`.`court_basic_p` AS `court_basic_p`,`c`.`court_adv_day` AS `court_adv_day`,group_concat(distinct concat(`cr`.`cost_rule_loop`,' ',`cr`.`cost_starttime`,'-',`cr`.`cost_endtime`,' x',`cr`.`cost_ratio`) order by `cr`.`cost_starttime` ASC separator '; ') AS `rate_windows`,group_concat(distinct concat(`dr`.`dis_rule_loop`,' ',`dr`.`dis_startdate`,'~',`dr`.`dis_enddate`,' ',`dr`.`dis_starttime`,'-',`dr`.`dis_endtime`) order by `dr`.`dis_startdate` ASC separator '; ') AS `closed_windows` from ((((`court` `c` left join `apply_costrule` `ac` on((`ac`.`court_id` = `c`.`court_id`))) left join `costrule` `cr` on((`cr`.`cost_rule_id` = `ac`.`cost_rule_id`))) left join `apply_disablerule` `ad` on((`ad`.`court_id` = `c`.`court_id`))) left join `disablerule` `dr` on((`dr`.`dis_rule_id` = `ad`.`dis_rule_id`))) group by `c`.`court_id`,`c`.`court_name`,`c`.`court_loc`,`c`.`court_basic_p`,`c`.`court_adv_day` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `v_daily_revenue`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_daily_revenue` AS select cast(`f`.`occurred_at` as date) AS `pay_date`,sum((case when (`f`.`direction` = 'outcome') then `f`.`amount` else 0 end)) AS `bill_amount`,sum((case when (`f`.`direction` = 'income') then `f`.`amount` else 0 end)) AS `recharge_amount`,sum((case when ((`f`.`direction` = 'outcome') and (`f`.`status` = 'refunded')) then `f`.`refund_amt` else 0 end)) AS `refund_amount`,sum((case when (`f`.`direction` = 'outcome') then (`f`.`amount` - if((`f`.`status` = 'refunded'),`f`.`refund_amt`,0)) else `f`.`amount` end)) AS `net_amount`,count(0) AS `doc_cnt` from `v_finance` `f` where ((`f`.`is_cash` = 1) and (`f`.`occurred_at` is not null)) group by cast(`f`.`occurred_at` as date) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `v_finance`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_finance` AS select 'outcome' AS `direction`,`b`.`bill_id` AS `doc_id`,`b`.`res_id` AS `ref_id`,`r`.`g_id` AS `g_id`,`b`.`bill_paid` AS `amount`,`b`.`bill_refund_amt` AS `refund_amt`,`b`.`bill_refund_p` AS `refund_ratio`,`b`.`bill_status` AS `status`,`b`.`bill_payment` AS `payment`,`b`.`bill_paytime` AS `occurred_at`,`b`.`bill_admin_cancel` AS `admin_cancel`,(case when (`b`.`bill_payment` = 'balance') then 0 else 1 end) AS `is_cash` from (`bill` `b` join `reservation` `r` on((`r`.`res_id` = `b`.`res_id`))) where (`b`.`bill_status` in ('paid','completed','refunded','to_refund')) union all select 'income' AS `income`,`rc`.`recharge_id` AS `recharge_id`,NULL AS `NULL`,`rc`.`g_id` AS `g_id`,`rc`.`recharge_amount` AS `recharge_amount`,(case when (`rc`.`recharge_status` = 'refunded') then `rc`.`recharge_credit` else 0 end) AS `Name_exp_18`,0 AS `0`,`rc`.`recharge_status` AS `recharge_status`,`rc`.`recharge_payment` AS `recharge_payment`,ifnull(`rc`.`recharge_paytime`,`rc`.`recharge_time`) AS `IFNULL(rc.recharge_paytime, rc.recharge_time)`,0 AS `0`,1 AS `1` from `recharge` `rc` where (`rc`.`recharge_status` in ('paid','refunded','to_refund')) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `v_guest_consumption`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_guest_consumption` AS select `g`.`g_id` AS `g_id`,`g`.`g_name` AS `g_name`,`g`.`g_tel` AS `g_tel`,`g`.`lv_id` AS `lv_id`,`l`.`lv_name` AS `lv_name`,`l`.`lv_discount` AS `lv_discount`,`g`.`g_total_cost` AS `g_total_cost`,`g`.`g_total_res` AS `g_total_res`,`g`.`g_refund_res` AS `g_refund_res`,(case when (`g`.`g_total_res` = 0) then 1.00 else round(((`g`.`g_total_res` - `g`.`g_refund_res`) / `g`.`g_total_res`),2) end) AS `keep_ratio`,`g`.`g_balance` AS `g_balance`,`g`.`g_status` AS `g_status`,`g`.`g_reg_time` AS `g_reg_time` from (`guest` `g` join `guestlevel` `l` on((`l`.`lv_id` = `g`.`lv_id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `v_level_distribution`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_level_distribution` AS select `l`.`lv_id` AS `lv_id`,`l`.`lv_name` AS `lv_name`,`l`.`lv_order` AS `lv_order`,`l`.`lv_discount` AS `lv_discount`,count(`g`.`g_id`) AS `member_cnt`,ifnull(sum(`g`.`g_total_cost`),0.00) AS `total_cost`,ifnull(round(avg(`g`.`g_total_cost`),2),0.00) AS `avg_cost` from (`guestlevel` `l` left join `guest` `g` on((`g`.`lv_id` = `l`.`lv_id`))) group by `l`.`lv_id`,`l`.`lv_name`,`l`.`lv_order`,`l`.`lv_discount` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `v_monthly_revenue`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_monthly_revenue` AS select date_format(`d`.`pay_date`,'%Y-%m') AS `month`,sum(`d`.`bill_amount`) AS `bill_amount`,sum(`d`.`recharge_amount`) AS `recharge_amount`,sum(`d`.`refund_amount`) AS `refund_amount`,sum(`d`.`net_amount`) AS `net_amount`,sum(`d`.`doc_cnt`) AS `doc_cnt` from `v_daily_revenue` `d` group by date_format(`d`.`pay_date`,'%Y-%m') */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `v_payment_channel`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_payment_channel` AS select `f`.`payment` AS `payment`,sum((case when (`f`.`direction` = 'outcome') then `f`.`amount` else 0 end)) AS `bill_amount`,sum((case when (`f`.`direction` = 'income') then `f`.`amount` else 0 end)) AS `recharge_amount`,sum((case when ((`f`.`direction` = 'outcome') and (`f`.`status` = 'refunded')) then `f`.`refund_amt` else 0 end)) AS `refund_amount`,sum((case when (`f`.`direction` = 'outcome') then (`f`.`amount` - if((`f`.`status` = 'refunded'),`f`.`refund_amt`,0)) else `f`.`amount` end)) AS `net_amount`,count(0) AS `doc_cnt` from `v_finance` `f` where (`f`.`is_cash` = 1) group by `f`.`payment` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `v_pending_bill`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_pending_bill` AS select `b`.`bill_id` AS `bill_id`,`b`.`res_id` AS `res_id`,`r`.`g_id` AS `g_id`,`g`.`g_name` AS `g_name`,`g`.`g_tel` AS `g_tel`,`r`.`court_id` AS `court_id`,`c`.`court_name` AS `court_name`,`r`.`res_time` AS `res_time`,`b`.`bill_needpay` AS `bill_needpay`,`b`.`bill_status` AS `bill_status`,`r`.`res_generate_time` AS `res_generate_time`,timestampdiff(MINUTE,`r`.`res_generate_time`,now()) AS `age_min` from (((`bill` `b` join `reservation` `r` on((`r`.`res_id` = `b`.`res_id`))) join `guest` `g` on((`g`.`g_id` = `r`.`g_id`))) join `court` `c` on((`c`.`court_id` = `r`.`court_id`))) where (`b`.`bill_status` = 'await') */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `v_query_reservation_info`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_query_reservation_info` AS select `r`.`res_id` AS `res_id`,`r`.`res_generate_time` AS `res_generate_time`,`g`.`g_tel` AS `g_tel`,`g`.`g_name` AS `g_name`,`g`.`lv_id` AS `lv_id`,`c`.`court_name` AS `court_name`,`c`.`court_loc` AS `court_loc`,`c`.`court_basic_p` AS `court_basic_p`,`r`.`res_time` AS `res_time`,`r`.`res_duration` AS `res_duration`,addtime(`r`.`res_time`,`r`.`res_duration`) AS `res_end_time`,`r`.`res_status` AS `res_status`,`r`.`res_total_costumers` AS `res_total_costumers`,`r`.`res_msg` AS `res_msg`,`b`.`bill_id` AS `bill_id`,`b`.`bill_ori_cost` AS `bill_ori_cost`,`b`.`bill_feex_ss` AS `bill_feex_ss`,`b`.`bill_disc_ss` AS `bill_disc_ss`,`b`.`bill_needpay` AS `bill_needpay`,`b`.`bill_paid` AS `bill_paid`,`b`.`bill_status` AS `bill_status`,`b`.`bill_refund_amt` AS `bill_refund_amt`,`b`.`bill_refund_t` AS `bill_refund_t`,`b`.`bill_payment` AS `bill_payment`,`b`.`bill_paytime` AS `bill_paytime` from (((`reservation` `r` join `guest` `g` on((`g`.`g_id` = `r`.`g_id`))) join `court` `c` on((`c`.`court_id` = `r`.`court_id`))) left join `bill` `b` on((`b`.`res_id` = `r`.`res_id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `v_refund_summary`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_refund_summary` AS select `b`.`rf_rule_id` AS `rf_rule_id`,`rr`.`rf_rule_hour` AS `rf_rule_hour`,`rr`.`rf_rule_ratio` AS `rf_rule_ratio`,count(0) AS `refund_cnt`,sum(`b`.`bill_refund_amt`) AS `refund_amt`,sum((`b`.`bill_paid` - `b`.`bill_refund_amt`)) AS `retained_amt` from (`bill` `b` left join `refundrule` `rr` on((`rr`.`rf_rule_id` = `b`.`rf_rule_id`))) where (`b`.`bill_status` = 'refunded') group by `b`.`rf_rule_id`,`rr`.`rf_rule_hour`,`rr`.`rf_rule_ratio` */;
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
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_registerMinInfo` AS select `guest`.`g_id` AS `g_id`,`guest`.`g_name` AS `g_name`,`guest`.`g_tel` AS `g_tel`,`guest`.`g_pswd_hash` AS `g_pswd_hash`,`guest`.`lv_id` AS `lv_id` from `guest` */
/*!50002 WITH CASCADED CHECK OPTION */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `v_system_daily_income`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_system_daily_income` AS select `v_daily_revenue`.`pay_date` AS `Date`,`v_daily_revenue`.`net_amount` AS `Amount` from `v_daily_revenue` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `v_weekly_revenue`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_weekly_revenue` AS select (`d`.`pay_date` - interval weekday(`d`.`pay_date`) day) AS `week_start`,sum(`d`.`bill_amount`) AS `bill_amount`,sum(`d`.`recharge_amount`) AS `recharge_amount`,sum(`d`.`refund_amount`) AS `refund_amount`,sum(`d`.`net_amount`) AS `net_amount`,sum(`d`.`doc_cnt`) AS `doc_cnt` from `v_daily_revenue` `d` group by (`d`.`pay_date` - interval weekday(`d`.`pay_date`) day) */;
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

