# encore_demo_badminton_sqlsys

数据库课程大作业 · **羽毛球场地预约管理系统** —— 纯 SQL 层的设计与实现。

## 技术栈

MySQL 8.0+ · InnoDB · utf8mb4 / utf8mb4_0900_ai_ci

> 脚本用到 CHECK 约束、生成列、窗口函数、ENUM、事件调度，**不能导入 5.7**。

> 排序规则提醒：库为 `utf8mb4_0900_ai_ci`，客户端若为 `utf8mb4_general_ci`，用存储过程字符串出参再比较会报 1267。连接初始化执行：
> `SET NAMES utf8mb4 COLLATE utf8mb4_0900_ai_ci;`

## 目录

```
sql/
  01_tables.sql             建表裸 DDL（15 张表）
  02_config.sql             系统配置
  03_seed_data.sql          示例数据
  04_views.sql              16 个视图
  05_procedures.sql         主过程集（24 个，含 proc_confirm_refund）
  06_cursor_procedures.sql  游标过程
  07_functions.sql          4 个函数
  08_triggers.sql           11 个触发器
  10_events.sql             4 个定时事件
reset-database.sql          清空全部业务数据，不重建结构
dump-demo-data.sql          示例数据快照，用于恢复到演示状态
QuickStart.sh               一键建库（Linux / macOS）
QuickStart.bat              一键建库（Windows）
db/
  db_badminton_mgr-2026-12-05.sql
docs/
  er-canvas.canvas          E-R 图
  report-template.md        报告框架
tests/
  test_01_account.sql       账号链路
  test_02_booking_payment.sql 下单支付
  test_03_cancel_refund.sql 取消退款
  test_04_cursor_views.sql  游标与视图
```

## 快速开始

Linux / macOS：

```bash
./QuickStart.sh --host 127.0.0.1 --port 3306 --user <管理员账号> --password <密码>
```

Windows：

```bat
QuickStart.bat --host 127.0.0.1 --port 3306 --user <管理员账号> --password <密码>
```

不带参数运行则逐项提示输入地址、端口、账号、密码。

脚本按依赖顺序执行十个 SQL 文件，建库语句已内嵌在 `01_tables.sql` 中，无需预先创建数据库。执行完毕后自检并打印对象数量。

本机没有 MySQL 客户端时，脚本自动回退到 Docker 镜像 `mysql:8.4` 里的客户端；Windows 上连接 `127.0.0.1` 会自动改写为 `host.docker.internal`，Linux 上使用 `--network host`。

失败即停，并回显错误行。

## 从零重建

```bash
mysql < sql/01_tables.sql
mysql < sql/02_config.sql
mysql < sql/03_seed_data.sql
mysql < sql/07_functions.sql      # 函数先于过程与触发器
mysql < sql/04_views.sql
mysql < sql/05_procedures.sql
mysql < sql/06_cursor_procedures.sql
mysql < sql/08_triggers.sql       # 建表后必须补跑
mysql < sql/10_events.sql
```

注意：`01_tables.sql` 会 `DROP TABLE`，连带删除表上的触发器，重建后必须补跑 `08_triggers.sql`。

## 重置演示数据

```sql
CALL setup_reset_demo(@c, @m);
```

## 重置数据

清空全部业务数据，表、视图、过程、函数、触发器、事件与系统配置均保持不动：

`ash
mysql -h 127.0.0.1 -P 3306 -u root -p < reset-database.sql
`

恢复示例数据：

`ash
mysql -h 127.0.0.1 -P 3306 -u root -p < dump-demo-data.sql
`

结构若被破坏，重新运行 QuickStart.sh 或 QuickStart.bat 重建。

## 对象规模

15 张表 · 16 个视图 · 23 个存储过程 · 4 个函数 · 11 个触发器 · 4 个定时事件

## 测试

四组脚本共 30 条断言，输出 `PASS` / `FAIL`。

```bash
mysql db_badminton_mgr < tests/test_01_account.sql
```

## 说明

示例数据中的姓名、手机号、场地信息均为虚构；密码哈希为占位值，不是真实口令。
