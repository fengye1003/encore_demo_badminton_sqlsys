USE db_badminton_mgr;

-- 系统开关与版本号（本文件是 systemconfig 的唯一真源）
DELETE FROM systemconfig;

INSERT INTO systemconfig (sconfig_key, sconfig_value) VALUES
('sys_ver',                'v1.0'),  -- 配置版本号，便于比对部署是否一致
('enable_reg',             'true'),  -- 是否开放会员注册
('enable_reserve',         'true'),  -- 是否开放预约下单
('enable_discount',        'true'),  -- 计价时是否叠加会员等级折扣
('enable_ratio',           'true'),  -- 计价时是否应用场地时段倍率
('enable_level_down',      'true'),  -- 自动结算是否允许把会员等级下调
('enable_tel_change',      'true'),  -- 是否允许会员自助换绑手机号
('enable_sms_code_expire', 'true'),  -- 短信验证码是否校验有效期
('sms_expire_after_sec',   '900'),   -- 短信验证码有效期，单位秒
('delay_leveldown',        'false'), -- 降级延迟：true 时白天只升不降，落级交给批量复核
('bill_timeout_min',       '30'),    -- 未支付账单的超时阈值，单位分钟
('bill_warn_lead_min',     '10'),    -- 账单超时前多少分钟开始写入告警
('recharge_timeout_min',   '30'),    -- 未支付充值单的超时阈值，单位分钟
('admin_refund_full',      'true');  -- 管理员取消时是否无视阶梯按全额登记退款

SELECT sconfig_key, sconfig_value FROM systemconfig ORDER BY sconfig_key;
