# 数据库快照 · db_badminton_mgr（2026-12-02）

> 16:34 ｜ MySQL 8.0.46 @ 127.0.0.1:3306 · utf8mb4

## 一、文件

| 文件 | 说明 |
|---|---|
| `db/db_badminton_mgr.sql` | 全库导出 37,468 B · sha256 `44b2cc7c07825e97…da06073` |
| `queries/initializeTables.sql` | 建表过程（12 表 + DELIMITER） |
| `queries/initializeViews.sql` | `v_registerMinInfo` + `v_finance` |
| `queries/initializeProcedures.sql` | `proc_register` |
| `queries/initializeConfig.sql` | `systemconfig` 唯一真源（4 个开关） |
| `queries/seed-sample-data.sql` | 示例数据（不碰 systemconfig） |
| `queries/initializeTriggers.sql` | **空壳**（只有 USE） |

已与 `sql/` 下的脚本保持一致。

## 二、结构要点

| 对象 | 关键点 |
|---|---|
| `guest` | `g_id INT AUTO_INCREMENT`；`g_api_token`（UNIQUE `uk_guest_token`，登录态）；`g_sms_token` / `g_sms_req_t`（短信验证码）；`lv_id NOT NULL` **无默认值**（由过程决定） |
| `bill` | **纯消费单**，`res_id NOT NULL + UNIQUE` ⇒ 与预约 **1:1**（3NF 无争议）；`bill_refund_p`（比例）+ `bill_refund_amt`（退款金额，结算列）成对存快照 |
| `recharge` | **充值单**，`g_id → guest`（n:1）；`recharge_credit = amount + bonus` 生成列；`recharge_status` 含 `await`（创建≠到账）；`recharge_paytime` 记到账时刻 |
| `v_registerMinInfo` | `g_id, g_name, g_tel, g_pswd_hash, lv_id`，**可插入**（注册走它） |
| `v_finance` | `bill`(outcome) `UNION ALL` `recharge`(income)，只收 `paid/refunded/to_refund`，`occurred_at` 取到账时间 |

## 三、数据状态

guests 8 · levels 4 · courts 6 · reservations 19 · bills 19 · recharges 0 · `v_finance` 18 行
`guest.AUTO_INCREMENT = 9`（下个会员为 9）

## 四、注册链验收（全过）

| 用例 | 返回 |
|---|---|
| 正常注册 | `201 ok, g_id=9`，等级 L1、余额 0、token NULL |
| 重复号码 | `409` |
| 空姓名 | `400` |
| 关闭注册 | `403` |
| 临时加一级 `L0`（order=0、门槛 0/0）再注册 | `201`，新会员等级 = **L0**（证明起始等级源自数据，非硬编码） |

## 五、已实现的过程（8 个）

| 过程 | 功能 | 验过 |
|---|---|---|
| `proc_register` | 注册（走 `v_registerMinInfo`，起始等级取零门槛最小级） | ✅ |
| `proc_login` | 账号密码登录（签发/覆盖 `g_api_token`，冻结拦截） | ✅ |
| `proc_update_profile` | 改姓名/密码（改密码即失效 token；只改姓名不动 token） | ✅ |
| `proc_set_sms_token` | 发短信验证码 | ✅ |
| `proc_validate_sms_token` | 验码（一次性消费，过期校验可开关） | ✅ |
| `proc_sms_login` | 短信验证码登录 | ✅ |
| `proc_get_tel_by_token` | 用 token 反查手机号 | ✅ |
| `proc_tel_change` | 换绑手机号（成功后清 token） | ⚠️ 缺 1062 兜底 |
| `proc_set_user_status` | 封禁 / 解封（封禁即清 token） | ✅ |

短信登录链实测：发码 → 登录（签发 token）→ 反查电话 → 无效 token 401 → 重放 403 → 冻结账号 403。

## 六、待办

1. `initializeTriggers.sql`：时段冲突检测、账单变更后刷新会员统计与等级、停用规则自动取消。
2. **余额未对账**：`g_balance` 仍是示例初始值，与 `bill`/`recharge` 未联动。
3. `proc_tel_change` 补 `1062 → 409` handler（并发重复号码现在会 500）。
4. 待写：封禁/解封、充值、创建预约、停用规则批量取消（游标）。
5. 可读性：`v_lv_configued` 拼写、tab/空格混排、过期注释。

## 七、重建顺序

```bash
mysql ... < queries/initializeTables.sql
mysql ... -e "CALL initializeTables();"
mysql ... < queries/initializeConfig.sql
mysql ... < queries/seed-sample-data.sql
mysql ... < queries/initializeViews.sql
mysql ... < queries/initializeProcedures.sql
```
