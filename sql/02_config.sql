USE db_badminton_mgr;

-- 系统开关与版本号（本文件是 systemconfig 的唯一真源）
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
('delay_leveldown' , 'false'),
('bill_timeout_min' , '30'),
('bill_warn_lead_min' , '10'),
('recharge_timeout_min' , '30'),
('admin_refund_full' , 'true');   -- 管理员退款默认无视规则全额退款



SELECT * FROM systemconfig;