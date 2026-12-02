# encore_demo_badminton_sqlsys

数据库课程大作业 · **羽毛球场地预约管理系统** —— 纯 SQL 层的设计、实现与演示数据。

> 这份仓库只放数据库部分（DDL / 视图 / 存储过程 / 示例数据 / 备份），不含后端与前端代码。

---

## 一、技术栈

| 项 | 说明 |
|---|---|
| 数据库 | MySQL **8.0.46**（用到 8.0 的 CHECK 强制、生成列、`enum` 默认值） |
| 字符集 | `utf8mb4` / `utf8mb4_0900_ai_ci` |
| 引擎 | InnoDB |

> 注意：脚本用了 8.0 专有语法（`utf8mb4_0900_ai_ci`、`DEFAULT ENCRYPTION`、`CHECK` 强制），**不能直接导入 5.7**。

---

## 二、目录

```
sql/
  01_tables.sql        建表过程（12 张表 + 约束/索引/默认值）
  02_config.sql        系统配置（开关与参数，唯一真源）
  03_seed_data.sql     示例数据（100 行，可重复执行）
  04_views.sql         视图（注册入口视图 + 财务统一视图）
  05_procedures.sql    存储过程（注册/登录/改资料/换绑/封禁/短信链）
  06_triggers.sql      触发器（预留，当前为空壳）
db/
  db_badminton_mgr-2026-12-03.sql   全库导出（结构 + 数据 + 过程）
docs/
  er-canvas.canvas     E-R 图（Obsidian Canvas 格式）
  db-log.md            建库与验收记录
```

---

## 三、从零重建（约 1 分钟）

```bash
# 1) 建库 + 建表过程
mysql -h127.0.0.1 -P3306 -u root -p < sql/01_tables.sql

# 2) 执行建表过程（会 DROP 后重建 12 张表）
mysql -h127.0.0.1 -P3306 -u root -p -e "CALL initializeTables();"

# 3) 配置开关
mysql -h127.0.0.1 -P3306 -u root -p < sql/02_config.sql

# 4) 示例数据（可重复执行）
mysql -h127.0.0.1 -P3306 -u root -p < sql/03_seed_data.sql

# 5) 视图 + 过程
mysql -h127.0.0.1 -P3306 -u root -p < sql/04_views.sql
mysql -h127.0.0.1 -P3306 -u root -p < sql/05_procedures.sql
```

> `01_tables.sql` 只创建存储过程，**不会**自动执行；必须单独 `CALL`。

> ⚠️ `CALL initializeTables()` 会先 `DROP TABLE`，**清空所有数据**。演示前别手滑。

或者直接用备份还原：

```bash
mysql -h127.0.0.1 -P3306 -u root -p < db/db_badminton_mgr-2026-12-03.sql
```

---

## 四、结构概览

| 表 | 说明 |
|---|---|
| `guest` | 会员。`g_id INT AUTO_INCREMENT`；`g_tel` 唯一（登录标识）；`g_api_token` 会话令牌；`g_sms_token` / `g_sms_req_t` 短信验证码 |
| `guestlevel` | 等级策略：折扣率 + 消费门槛 + 留存率门槛 + 成长顺序 `lv_order` |
| `reservation` | 预约。`g_id` / `court_id` 外键，状态四态：待支付/已预约/已完成/已取消 |
| `bill` | **消费账单**，与预约 **1:1**（`res_id` 非空唯一）；金额字段为结算快照，`bill_needpay` 由过程计算 |
| `recharge` | **充值单**，与会员 **n:1**；`recharge_credit = 面额 + 赠送`（生成列）；状态含 `await`（创建≠到账） |
| `court` | 场地：基础价、可提前预约天数、负责人 |
| `costrule` | 计费规则：循环类型 + 星期掩码 + 时段 + **倍率** |
| `disablerule` | 停用规则：循环类型 + 星期掩码 + 时段 + 原因 |
| `apply_costrule` / `apply_disablerule` | 场地 × 规则的关联表（M:N 转表） |
| `refundrule` | 阶梯退费：阈值小时（唯一）+ 退费比例 |
| `systemconfig` | 系统开关与参数 |

**视图**

| 视图 | 用途 |
|---|---|
| `v_registerMinInfo` | 注册入口：只暴露 `g_id / 姓名 / 电话 / 密码哈希 / 等级`，可 `INSERT` |
| `v_finance` | 财务统一出口：`bill`(outcome) `UNION ALL` `recharge`(income)，只收已发生资金流动的单据 |

---

## 五、已实现的存储过程

| 过程 | 功能 |
|---|---|
| `proc_register` | 注册；起始等级 = 「零门槛 + `lv_order` 最小」的那一级（不硬编码） |
| `proc_login` | 账号密码登录；签发/覆盖 token；冻结拦截 |
| `proc_set_sms_token` | 发短信验证码 |
| `proc_validate_sms_token` | 验码；通过即消费；过期校验可开关 |
| `proc_sms_login` | 短信验证码登录 |
| `proc_update_profile` | 改姓名 / 密码（改密码即失效 token） |
| `proc_tel_change` | 换绑手机号（成功后强制下线） |
| `proc_get_tel_by_token` | 用 token 反查手机号（后端鉴权用） |
| `proc_set_user_status` | 封禁 / 解封（封禁即清 token） |

统一约定：`OUT p_code` 返回 `200 / 201 / 400 / 401 / 403 / 404 / 409 / 500`，`OUT p_msg` 返回短说明。

---

## 六、说明

- 示例数据中的姓名、手机号（`+86` 前缀）、场地信息均为**虚构**。
- 密码哈希统一用占位值 `e10adc…`（示意的 32 位串），**不是真实口令**。
- 本仓库为课程演示用途，未包含生产级的连接池、审计与密钥管理。

---

## 七、待办（下次接着做）

1. 触发器：时段冲突检测、账单变更后刷新会员统计与等级、停用规则批量取消（游标）
2. 视图：预约明细、场地占用、日营收、会员消费看板
3. 充值 / 创建预约 / 退款过程；余额与流水对账
4. 代码重排（格式与命名统一）
