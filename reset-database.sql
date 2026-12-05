-- reset-database.sql
-- 清空 db_badminton_mgr 的全部业务数据，不重建任何结构。
-- 表、视图、过程、函数、触发器、事件保持原样；结构若被破坏，请重新运行 QuickStart.sh / QuickStart.bat。
-- systemconfig 属于配置而非业务数据，保留不动。
--
-- 用法：mysql -h <host> -P <port> -u <user> -p < reset-database.sql

SET NAMES utf8mb4;
USE db_badminton_mgr;
SET FOREIGN_KEY_CHECKS = 0;

TRUNCATE TABLE bill_alert;
TRUNCATE TABLE recharge_alert;
TRUNCATE TABLE resv_alert;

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