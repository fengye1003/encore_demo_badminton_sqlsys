# encore_demo_badminton_sqlsys

数据库课程大作业 · **羽毛球场地预约管理系统** —— 纯 SQL 层的设计、实现与演示数据。

> 这份仓库只放数据库部分（DDL / 视图 / 存储过程 / 触发器 / 函数 / 示例数据 / 备份），不含后端与前端代码。

---

## 一、技术栈

| 项 | 说明 |
|---|---|
| 数据库 | MySQL **8.0.46**（用到 8.0 的 CHECK 强制、生成列、`ENUM`、递归 CTE 表达式、`LATERAL`） |
| 字符集 | `utf8mb4` / `utf8mb4_0900_ai_ci` |
| 引擎 | InnoDB |

> 脚本用了 8.0 专有语法，**不能直接导入 5.7**（5.7 会静默忽略 `CHECK`）。

> ⚠️ **排序规则提醒**：库是 `utf8mb4_0900_ai_ci`，若客户端会话是 `utf8mb4_general_ci`，用存储过程的字符串出参再比较会报 `1267`。建议连接初始化执行：
> ```sql
> SET NAMES utf8mb4 COLLATE utf8mb4_0900_ai_ci;
> ```

---

## 二、目录

```
sql/
  01_tables.sql            建表过程（12 张表 + 约束/索引/默认值）
  02_config.sql            系统配置（开关与参数，唯一真源）
  03_seed_data.sql         示例数据（100 行，可重复执行）
  04_views.sql             14 个视图
  05_procedures.sql        主过程集（17 个）
  06_cursor_procedures.sql 游标过程（2 个，单独执行）
  07_functions.sql         4 个函数
  08_triggers.sql          8 个触发器
db/
  db_badminton_mgr-2026-12-04.sql   全库导出（结构 + 数据 + 例程 + 触发器）
docs/
  er-canvas.canvas         E-R 图（Obsidian Canvas 格式）
  db-log.md                建库与验收记录
```

---

## 三、从零重建（约 1 分钟）

```bash
mysql -h127.0.0.1 -P3306 -u root -p < sql/01_tables.sql
mysql -h127.0.0.1 -P3306 -u root -p -e "CALL initializeTables();"
mysql -h127.0.0.1 -P3306 -u root -p < sql/02_config.sql
mysql -h127.0.0.1 -P3306 -u root -p < sql/03_seed_data.sql
mysql -h127.0.0.1 -P3306 -u root -p < sql/07_functions.sql     # 过程与触发器依赖函数
mysql -h127.0.0.1 -P3306 -u root -p < sql/04_views.sql
mysql -h127.0.0.1 -P3306 -u root -p < sql/05_procedures.sql
mysql -h127.0.0.1 -P3306 -u root -p < sql/06_cursor_procedures.sql
mysql -h127.0.0.1 -P3306 -u root -p < sql/08_triggers.sql
```

> `01_tables.sql` 只创建存储过程，**不会**自动执行；必须单独 `CALL`。
> ⚠️ `CALL initializeTables()` 会先 `DROP TABLE`，**清空所有数据**。

或者直接用备份还原：

```bash
mysql -h127.0.0.1 -P3306 -u root -p < db/db_badminton_mgr-2026-12-04.sql
```

---

## 四、结构概览

| 表 | 说明 |
|---|---|
| `guest` | 会员。`g_id INT AUTO_INCREMENT`；`g_tel` 唯一；`g_api_token` 会话令牌；`g_sms_token` 短信码；累计统计三列 |
| `guestlevel` | 等级策略：折扣力度、消费门槛、留存率门槛、**`lv_type`（auto/buyout）** |
| `reservation` | 预约。`res_time TIMESTAMP` + `res_duration TIME`；状态四态 |
| `bill` | **消费账单**，与预约 1:1（`res_id` 非空唯一）；`bill_feex_ss`/`bill_disc_ss` 为结算快照 |
| `recharge` | **充值单**；`recharge_credit = 面额 + 赠送`（生成列）；状态含 `await` |
| `court` | 场地：基础价、可提前天数 |
| `costrule` / `disablerule` | 计费规则 / 停用规则（`once/daily/weekly/monthly/yearly`） |
| `apply_costrule` / `apply_disablerule` | 场地 × 规则（M:N 转表） |
| `refundrule` | 阶梯退费：`rf_rule_hour` 唯一 + `rf_rule_ratio` |
| `systemconfig` | 系统开关与参数 |

---

## 五、视图（14 个）

注册入口、财务统一口径、预约明细、场地日排期、日/周/月营收、支付渠道、会员消费看板、等级分布、待支付监控、退款统计、场地日利用率。

---

## 六、存储过程（19 个）

| 过程 | 功能 |
|---|---|
| `proc_register` / `proc_login` / `proc_logout` | 注册、登录、登出 |
| `proc_set_sms_token` / `proc_validate_sms_token` / `proc_sms_login` | 短信验证码链路 |
| `proc_update_profile` / `proc_tel_change` / `proc_set_user_status` | 改资料、换绑、封禁 |
| `proc_recharge` / `proc_pay_recharge` / `proc_mark_recharge_status` | 充值下单、支付回调、退款状态机 |
| `proc_quote_price` | 预估价格（倍率 × 折扣，受开关控制） |
| `proc_create_reservation` | 下单：冲突/停用/跨档/负余额四道闸门 + 同事务开账单 |
| `proc_pay_bill` | 支付账单（幂等 + 预约状态校验） |
| `proc_recalc_all_levels` | **游标**：批量等级结算 |
| `proc_refund_after_dis_change` | **游标**（骨架）：停用规则变更后批量取消 |

## 七、函数（4 个）

`private_func_is_conflict`（时段冲突）、`private_func_is_disabled_dur`（停用规则）、`private_func_is_cross_ratio`（跨计价时段）、`private_func_get_fee_ratio`（取倍率）。

## 八、触发器（8 个）

| 触发器 | 作用 |
|---|---|
| `trg_guest_bu_logout` | 改密码 / 换绑 / 封禁 → 清 token |
| `trg_recharge_au_paid` | 充值到账加余额、退款回冲 |
| `trg_recharge_bu_status` | 充值单状态机守卫 |
| `trg_res_bi_balance` | 负余额禁止下单 |
| `trg_res_bi_conflict` | 时段冲突守卫 |
| `trg_auto_accu_guest_rec` | 账单支付 → 会员统计（退款冲减消费额） |
| `trg_auto_update_lv` | 账单支付/退款 → 等级刷新（含降级开关与延迟） |
| `trg_sync_reserve_status` | 支付成功 → 预约置 reserved |

---

## 九、说明

- 示例数据中的姓名、手机号、场地信息均为**虚构**。
- 密码哈希统一用占位值 `e10adc…`，**不是真实口令**。
- 本仓库为课程演示用途，未包含生产级的连接池、审计与密钥管理。

## 十、待办

1. 单笔取消 + 阶梯退费（`proc_cancel_reservation`）
2. 停用规则批量取消（游标 + 三个触发器）
3. 未支付超时置空（EVENT）
4. 余额支付扣款
