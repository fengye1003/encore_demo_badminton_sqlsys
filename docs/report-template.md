# 大作业报告 · 框架与模板

> 历史脚手架，实际成稿在 Obsidian：项目入口点/数据库大作业/羽毛球场地预约管理系统-报告.md。本文件保留作结构参考，对象数已按最终实现校正。

> 用法：把 `〔〕` 里的内容替换成你自己的数据/截图，模板句子可以直接用。
> 结构按「系统描述 → ER → 3NF 设计 → 完整性约束 → DDL → 功能实现 → 视图/过程/触发器 → 测试 → 总结」。

---

## 封面

```
课程：数据库系统原理
题目：羽毛球场地预约管理系统的设计与实现
姓名：〔姓名〕   学号：〔〕   班级：〔〕
日期：2026-12-〔〕
```

---

## 一、系统概述（约 800 字）

**模板**：

> 本系统面向高校羽毛球馆的日常运营，覆盖会员注册与等级、场地与计费规则维护、预约下单与支付、取消与阶梯退费、财务统计五类业务。系统采用 MySQL 8.0 实现，全部业务逻辑通过**视图、存储过程、触发器与定时事件**在数据库层完成，前端仅需调用存储过程并读取视图。

**要点**（写进去就有分）：

1. **为什么把逻辑放在数据库层**：预约冲突、阶梯退费、等级结算都是「必须原子完成」的规则，放在数据库层可以用事务与唯一约束兜底，避免应用层并发漏洞。
2. **业务角色**：会员（自助）与服务端（代管理员执行）。数据库不区分身份，权限由服务端控制——这是本设计的一个明确边界。
3. **规模**：15 张表、16 个视图、23 个存储过程、4 个函数、11 个触发器、4 个定时事件。

---

## 二、需求分析

### 2.1 功能清单（≥20 项，建议照抄这张表并填「实现位置」）

| # | 功能 | 实现位置 | 状态 |
|---|---|---|---|
| 1 | 会员注册 | `proc_register` + `v_registerMinInfo` | 已完成 |
| 2 | 登录并保持登录态 | `proc_login` + `proc_get_tel_by_token` | 已完成 |
| 3 | 短信验证码登录 | `proc_set_sms_token` → `proc_validate_sms_token` → `proc_sms_login` | 已完成 |
| 4 | 修改姓名与密码 | `proc_update_profile` | 已完成 |
| 5 | 换绑手机号 | `proc_tel_change` | 已完成 |
| 6 | 忘记密码自助重置 | 服务端串联 发码 → 验码 → 改密 | 已完成 |
| 7 | 封禁与解封账户 | `proc_set_user_status` | 已完成 |
| 8 | 退出登录与登录态失效 | `trg_guest_bu_logout` 清空令牌 | 已完成 |
| 9 | 场馆开放信息与费率查询 | `v_court_rate` + `v_court_day_schedule` | 已完成 |
| 10 | 预约预估价格 | `proc_quote_price` + `private_func_get_fee_ratio` | 已完成 |
| 11 | 创建预约并锁定时段 | `proc_create_reservation` + `private_func_is_conflict` + `trg_res_bi_conflict` | 已完成 |
| 12 | 下单同事务生成待支付账单 | `proc_create_reservation` 内联插入 + `bill.res_id` 唯一约束 | 已完成 |
| 13 | 支付账单并同步预约状态 | `proc_pay_bill` + `trg_sync_reserve_status` | 已完成 |
| 14 | 未支付超时自动置空 | `proc_timeout_bills` + `ev_bill_timeout` | 已完成 |
| 15 | 取消预约与阶梯退费 | `proc_cancel_reservation` + `refundrule` | 已完成 |
| 16 | 管理员取消不计信用 | `proc_cancel_reservation(p_admin)` + `bill_admin_cancel` | 已完成 |
| 17 | 支付后更新会员统计 | `trg_auto_accu_guest_rec` | 已完成 |
| 18 | 会员等级自动结算 | `trg_auto_update_lv` + `proc_recalc_all_levels` | 已完成 |
| 19 | 等级降级开关 | `systemconfig.enable_level_down` | 已完成 |
| 20 | 等级降级延迟宽限 | `systemconfig.delay_leveldown` | 已完成 |
| 21 | 等级买断与降级下限 | `proc_buy_level` + `guest.g_lv_floor` | 已完成 |
| 22 | 储值充值 | `proc_recharge` + `proc_pay_recharge` | 已完成 |
| 23 | 充值到账加余额 | `trg_recharge_au_paid` | 已完成 |
| 24 | 充值单状态机 | `trg_recharge_bu_status` | 已完成 |
| 25 | 停用规则批量取消 | `proc_refund_after_dis_change` + `trg_dis_au_refund` + `trg_apply_dis_ai_refund` + `trg_apply_dis_au_refund` | 已完成 |
| 26 | 财务统计一览 | `v_finance` | 已完成 |
| 27 | 按日按周按月统计 | `v_daily_revenue` / `v_weekly_revenue` / `v_monthly_revenue` | 已完成 |
| 28 | 支付渠道统计 | `v_payment_channel` | 已完成 |
| 29 | 退款订单统计 | `v_refund_summary` | 已完成 |
| 30 | 场地占用与利用率 | `v_court_day_schedule` / `v_court_daily_utilization` | 已完成 |
| 31 | 会员消费看板 | `v_guest_consumption` | 已完成 |
| 32 | 等级分布统计 | `v_level_distribution` | 已完成 |
| 33 | 待支付超时监控 | `v_pending_bill` | 已完成 |
| 34 | 功能开关 | `systemconfig` 十个配置键 | 已完成 |
| 35 | 负余额禁止下单 | `trg_res_bi_balance` + `proc_create_reservation` 前置校验 | 已完成 |
| 36 | 拒绝跨计价时段订单 | `private_func_is_cross_ratio` | 已完成 |
| 37 | 充值单超时作废 | `proc_timeout_recharges` + `ev_recharge_timeout` | 已完成 |
| 38 | 超时订单轮询告警 | `proc_timeout_warn` + `ev_timeout_warn` + `bill_alert` / `recharge_alert` + `v_admin_alert` | 已完成 |
| 39 | 每日等级批量复核 | `ev_daily_level` + `proc_recalc_all_levels` | 已完成 |
| 40 | 预约结束待确认告警 | `proc_timeout_warn` 写 `resv_alert` + `v_admin_alert` | 已完成 |
| 41 | 管理员确认离场结单 | `proc_confirm_complete`，预约与账单同置 `completed` | 已完成 |
> 这张表本身就是「≥20 个功能」的证明，**每行都要能指到截图**；对象名与本机 `db_badminton_mgr` 保持一致。

### 2.2 非功能需求（写 3~4 条）

- 并发：同一时段只允许一单（函数 + 触发器双重校验）
- 幂等：支付回调重复到达不重复入账（状态机 + `ROW_COUNT`）
- 安全：密码哈希、token 单点、封禁即失效、改密即下线
- 可配置：价格倍率/折扣/开关全部落在 `systemconfig`，不写死

---

## 三、E-R 设计（放你的 canvas 截图 + 说明）

**模板**：

> 系统共 〔12〕 个实体/联系。会员与预约 1:n，预约与账单 1:1（`res_id` 唯一非空），会员与充值单 1:n，等级与会员 1:n，场地与计费/停用规则均为 m:n（转为 `apply_costrule` / `apply_disablerule`）。

**三个必须解释的建模决策**：

1. **预约是实体不是联系**：有自己的主键 `res_id`、独立生命周期（待支付→已预约→完成/取消）、并被账单引用。
2. **账单与预约 1:1**：一次预约一张消费账单，`res_id` 唯一约束保证不会重复开单。
3. **充值与消费分表**：两者字段差异大（充值有赠送额度/到账额度），合并会让 `res_id` 变成可空，从而破坏候选键。

---

## 四、3NF 表设计（核心章节，约 1500 字）

### 4.1 论证模板

> 以 `bill` 为例：候选键为 `bill_id` 与 `res_id`（均为 `NOT NULL + UNIQUE`）。所有非主属性（`bill_needpay`、`bill_status`、`bill_refund_amt`…）都完全函数依赖于候选键，且互不传递依赖。
>
> 需要特别说明：`bill_ori_cost / bill_feex_ss / bill_disc_ss` 是**结算快照**，它们依赖的是「这次结算发生时的规则」，而不是当前的 `costrule` / `guestlevel`。从规范化角度看，把当前倍率存进来会产生传递依赖；但业务要求历史账单不可被规则变更改写，因此以**快照**形式物理存储，并由过程在生成账单时一次性写入——这是有意的反规范化，代价与收益都明确。

**如果你把 `res_id` 设为可空会怎样**（这条写进去很加分）：

> 若 `res_id` 允许 NULL，则它不构成候选键（候选键不能含 NULL），`bill` 的唯一候选键只剩 `bill_id`。此时 `res_id → 原价/倍率/折扣`，而 `res_id` 不是超键，形成**传递依赖**，`bill` 退化为 2NF。

### 4.2 每张表的写法（表格）

| 表 | 主键 | 外键 | 关键约束 |
|---|---|---|---|
| `guest` | `g_id` | `lv_id → guestlevel` | `uk_tel`、`uk_token`、`g_balance >= 0` |
| `reservation` | `res_id` | `g_id`、`court_id` | `res_duration > 0`、时段唯一（函数+触发器） |
| `bill` | `bill_id` | `res_id`（唯一）、`rf_rule_id` | `0 <= bill_refund_p <= 1` |
| `recharge` | `recharge_id` | `g_id` | `recharge_credit` 生成列 |
| `court` | `court_id` | — | `court_price > 0` |
| `guestlevel` | `lv_id` | — | `lv_order` 唯一 |
| `costrule` / `disablerule` | `rule_id` | — | 时段唯一、`rule_end > rule_start` |
| `apply_costrule` / `apply_disablerule` | 联合主键 | 双外键 | 级联删除 |
| `refundrule` | `rf_rule_id` | — | `rf_rule_hour` 唯一、`0 <= ratio <= 1` |
| `systemconfig` | `sconfig_key` | — | — |

---

## 五、完整性约束（分类写，每条给一例）

1. **实体完整性**：所有表 `PRIMARY KEY`；`guest.g_id` 自增。
2. **参照完整性**：`bill.res_id → reservation`、`reservation.g_id → guest`、`guest.lv_id → guestlevel`。
3. **用户定义完整性**：
   - `CHECK (bill_refund_p BETWEEN 0 AND 1)`
   - `CHECK (res_duration > 0 AND res_duration <= 240)`
   - 生成列 `recharge_credit = amount + bonus`
4. **业务完整性（过程/触发器层）**：
   - 时段冲突：`fn_slot_free` + `trg_res_conflict_bi`
   - 支付幂等：`proc_pay_bill` 的状态机
   - 封禁即失效：`proc_set_guest_status`
5. **默认值与索引**：`DEFAULT` 示例、`idx_court_date`、`idx_status`、`idx_guest`。

> 提醒一句：**MySQL 5.7 会静默忽略 CHECK**，报告里写「本系统基于 8.0，CHECK 实际生效」即可，顺便显示版本号。

---

## 六、DDL（贴建表脚本，挑 2~3 张表全文，其余列目录）

建议贴：`guest`（唯一约束+默认值）、`bill`（CHECK+唯一+外键）、`recharge`（生成列）。

---

## 七、功能实现（20+ 项，每项：目标 → SQL → 结果截图 → 一句话说明）

**模板**：

```
### 7.x 预估价格
目标：按「基础价 × 时长 × 峰谷倍率 × 会员折扣」计算。
SQL：CALL proc_quote('+8613800000001','C01','2026-12-04','18:00:00',60,@p,@c,@m);
结果：@c=200，@p=60.00（40 × 1h × 1.5）
说明：倍率来自 costrule.rule_ratio，折扣来自 guestlevel.lv_discount，二者都受 systemconfig 开关控制。
```

> 每个功能都按这四段写，老师扫一眼就知道你有没有真跑。

---

## 八、视图（11 个，挑 5 个详写）

**模板**：

> `v_finance` 把「消费实付（+）」「退款冲减（−）」「充值到账（+）」三路归一，用 `fin_kind` 区分。所有财务报表只依赖这一个视图，避免每条报表各写一遍 UNION。

详写建议：`v_finance`、`v_daily_revenue`、`v_guest_consumption`（含留存率计算）、`v_pending_bill`（含配置读取）、`v_reservation_detail`（多表 JOIN）。

---

## 九、存储过程（21 个，挑 6 个详写）

必写：`proc_register`（视图写入）、`proc_login`（ENUM 判断）、`proc_pay_recharge`（幂等）、`proc_cancel_reservation`（阶梯退费 + 事务）、`proc_recalc_level`（等级 + 开关）、`proc_batch_cancel_by_rule`（游标）。

**游标那节一定要写这段**：

> 为什么这里必须用游标：每张预约取消都要走「算提前小时 → 匹配退费档 → 写退款 → 回退余额 → 改状态 → 打管理员标记」，是一整条流程，无法用单条 UPDATE 完成。

---

## 十、触发器与事件（各 3~5 条）

| 对象 | 作用 | 一句话 |
|---|---|---|
| `trg_res_conflict_bi` | 插入前拦冲突 | 函数判重，`SIGNAL 45000` |
| `trg_res_conflict_bu` | 改期拦冲突 | 排除自身 |
| `trg_res_ai_bill` | 预约即开单 | 快照倍率/折扣 |
| `trg_bill_au_settle` | 结清更新统计与等级 | 状态迁移点触发 |
| `trg_recharge_au_paid` | 到账加余额 | 生成列直接可用 |
| `ev_timeout_orders` | 每分钟清超时 | 释放时段 |
| `ev_daily_level` | 每天 2 点结算等级 | 降级开关 |
| `ev_disable_rule_sweep` | 每 10 分钟扫停用规则 | 批量取消 |

**这里要写一条我踩到的坑**（很加分）：

> 停用规则的自动取消**没有**放在触发器里。因为 MySQL 禁止触发器修改「触发语句已读」的表，而停用规则触发器需要遍历 `reservation` 再改它，会报 1442/1422。最终改为由定时事件驱动，语义上也更合理。

---

## 十一、测试与验收

给一张验收表（用 `10_demo` 的脚本结果填）：

| 场景 | 输入 | 期望 | 实际 |
|---|---|---|---|
| 重复注册 | 同手机号 | 409 | 〔409〕 |
| 时段冲突 | 同场同时段第二单 | 409 | 〔409〕 |
| 重复支付 | 同账单支付两次 | 第二次 200 already paid | 〔〕 |
| 阶梯退款 | 提前 3 天 / 1 天 | 100% / 80% | 〔〕 |
| 等级升级 | 累计消费跨 500 | L1→L2 | 〔〕 |
| 封禁 | 封禁后登录 | 403 | 〔〕 |

---

## 十二、总结（约 500 字，模板）

> 本设计把「场地—规则—预约—账单—充值」五层关系落成 15 张表，用 16 个视图统一了查询口径，用 23 个过程封装了全部业务动作，并用 11 个触发器和 4 个事件处理状态迁移与定时任务。
>
> 过程中最大的收获是三条：
> 第一，**范式不是纸面工作**——`res_id` 是否可空直接决定了 `bill` 是 3NF 还是 2NF；
> 第二，**数据库层的并发与幂等必须自己兜**——唯一约束、状态机、`ROW_COUNT` 三件套比应用层的 if 判断可靠得多；
> 第三，**有些约束放错了层会失效**——触发器不能改触发语句已读的表，这类限制只能靠实测发现。
>
> 不足：余额与流水尚未做日终对账；等级买断等高阶功能未实现；部分演示脚本依赖相对日期，跨天需要重跑。

---

## 十三、截图清单（答辩前核对）

- [ ] 建表脚本执行成功 + `SHOW TABLES`（12 张）
- [ ] `SHOW CREATE TABLE bill`（约束齐全）
- [ ] ER 图（canvas 导出）
- [ ] 3NF 论证表
- [ ] 20+ 功能各一张结果表
- [ ] 5 个视图的查询结果
- [ ] 6 个过程的源码 + 调用结果
- [ ] `information_schema.triggers` / `.events` 列表
- [ ] 验收表最后一列全部填满
