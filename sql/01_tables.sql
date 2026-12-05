CREATE DATABASE IF NOT EXISTS db_badminton_mgr
    DEFAULT CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;

USE db_badminton_mgr;

    DROP TABLE IF EXISTS bill_alert;
    DROP TABLE IF EXISTS recharge_alert;
    DROP TABLE IF EXISTS resv_alert;
    DROP TABLE IF EXISTS recharge;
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
        lv_type         ENUM('auto','buyout') NOT NULL DEFAULT 'auto',
        lv_discount     DECIMAL(10,2) NOT NULL DEFAULT 1.00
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
        g_lv_floor      INT           NOT NULL DEFAULT 0,
        g_api_token     VARCHAR(64)   DEFAULT NULL,
				g_sms_token			VARCHAR(64)		DEFAULT NULL,
				g_sms_req_t			TIMESTAMP			NOT NULL DEFAULT CURRENT_TIMESTAMP,
        g_tel           VARCHAR(32)   NOT NULL,
        g_balance       DECIMAL(10,2) NOT NULL DEFAULT 0.00,
        g_reg_time      TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
        g_status        ENUM('normal','suspend') NOT NULL DEFAULT 'normal',
        g_total_cost    DECIMAL(10,2) NOT NULL DEFAULT 0.00
                        CHECK (g_total_cost >= 0),
        g_total_res     INT           NOT NULL DEFAULT 0 CHECK (g_total_res >= 0),
        g_refund_res    INT           NOT NULL DEFAULT 0 CHECK (g_refund_res >= 0),
        lv_id           VARCHAR(64)   NOT NULL,
        PRIMARY KEY(g_id),
        UNIQUE KEY uk_guest_tel (g_tel),
        UNIQUE KEY uk_guest_token (g_api_token),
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
        dis_startdate   DATETIME         DEFAULT NULL,
        dis_enddate     DATETIME         DEFAULT NULL,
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
        cost_startdate  DATETIME         DEFAULT NULL,
        cost_enddate    DATETIME         DEFAULT NULL,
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
        bill_admin_cancel TINYINT(1)  NOT NULL DEFAULT 0,
        bill_ori_cost   DECIMAL(10,2) NOT NULL CHECK (bill_ori_cost >= 0),
        bill_feex_ss    DOUBLE        NOT NULL DEFAULT 1.00 CHECK (bill_feex_ss > 0),
        bill_disc_ss    DOUBLE        NOT NULL DEFAULT 0    CHECK (bill_disc_ss >= 0 AND bill_disc_ss <= 1),
        bill_needpay    DECIMAL(10,2) NOT NULL CHECK (bill_needpay >= 0),
        bill_paid       DECIMAL(10,2) NOT NULL DEFAULT 0.00 CHECK (bill_paid >= 0),
        bill_status     ENUM('await','paid','refunded','to_refund','canceled','completed') NOT NULL DEFAULT 'await',
        bill_refund_t   TIMESTAMP     NULL DEFAULT NULL,
        bill_refund_p   DECIMAL(10,2) NOT NULL DEFAULT 0.00
                        CHECK (bill_refund_p >= 0 AND bill_refund_p <= 1),
        bill_refund_amt DECIMAL(10,2) NOT NULL DEFAULT 0.00
                        CHECK (bill_refund_amt >= 0),
        rf_rule_id      VARCHAR(64)   DEFAULT NULL,
        bill_payment    VARCHAR(128)  DEFAULT NULL,
        bill_paytime    TIMESTAMP     NULL DEFAULT NULL,
        bill_msg        VARCHAR(256)  DEFAULT NULL,
        res_id          VARCHAR(64)   NOT NULL,
        PRIMARY KEY(bill_id),
        UNIQUE KEY uk_bill_res (res_id),
        KEY idx_bill_status (bill_status),
        KEY idx_bill_paytime (bill_paytime),
        CONSTRAINT fk_bill_res FOREIGN KEY (res_id)     REFERENCES reservation(res_id),
        CONSTRAINT fk_bill_rf  FOREIGN KEY (rf_rule_id) REFERENCES refundrule(rf_rule_id)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

    CREATE TABLE recharge(
        recharge_id       VARCHAR(64)   NOT NULL,
        g_id              INT           NOT NULL,
        recharge_amount   DECIMAL(10,2) NOT NULL CHECK (recharge_amount > 0),
        recharge_bonus    DECIMAL(10,2) NOT NULL DEFAULT 0.00 CHECK (recharge_bonus >= 0),
        recharge_credit   DECIMAL(10,2) GENERATED ALWAYS AS (recharge_amount + recharge_bonus) STORED,
        recharge_status   ENUM('await','paid','refunded','to_refund','canceled') NOT NULL DEFAULT 'await',
        recharge_payment  VARCHAR(128)  DEFAULT NULL,
        recharge_time     TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
        recharge_paytime  TIMESTAMP     NULL DEFAULT NULL,
        recharge_refund_t TIMESTAMP     NULL DEFAULT NULL,
        recharge_msg      VARCHAR(256)  DEFAULT NULL,
        PRIMARY KEY(recharge_id),
        KEY idx_recharge_guest_time (g_id, recharge_time),
        KEY idx_recharge_status (recharge_status),
        CONSTRAINT fk_recharge_guest FOREIGN KEY (g_id) REFERENCES guest(g_id)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS bill_alert (
    alert_id   BIGINT AUTO_INCREMENT PRIMARY KEY,
    bill_id    VARCHAR(64) NOT NULL,
    alert_msg  VARCHAR(256),
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    handled    TINYINT NOT NULL DEFAULT 0,
    UNIQUE KEY uk_bill_alert (bill_id),
    KEY idx_ba_time (created_at),
    CONSTRAINT fk_ba_bill FOREIGN KEY (bill_id) REFERENCES bill(bill_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS recharge_alert (
    alert_id    BIGINT AUTO_INCREMENT PRIMARY KEY,
    recharge_id VARCHAR(64) NOT NULL,
    alert_msg   VARCHAR(256),
    created_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    handled     TINYINT NOT NULL DEFAULT 0,
    UNIQUE KEY uk_recharge_alert (recharge_id),
    KEY idx_ra_time (created_at),
    CONSTRAINT fk_ra_recharge FOREIGN KEY (recharge_id) REFERENCES recharge(recharge_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS resv_alert (
    alert_id   BIGINT AUTO_INCREMENT PRIMARY KEY,
    res_id     VARCHAR(64) NOT NULL,
    alert_msg  VARCHAR(256),
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    handled    TINYINT NOT NULL DEFAULT 0,
    UNIQUE KEY uk_resv_alert (res_id),
    KEY idx_va_time (created_at),
    CONSTRAINT fk_va_resv FOREIGN KEY (res_id) REFERENCES reservation(res_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;