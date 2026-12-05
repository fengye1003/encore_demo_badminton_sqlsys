#!/usr/bin/env bash
# QuickStart.sh —— 羽毛球场地预约管理系统 · 一键建库
#
# 传参：
#   ./QuickStart.sh --host 127.0.0.1 --port 3306 --user root --password root
# 零参：
#   ./QuickStart.sh        按提示逐项输入
#
# 可选：
#   --mysql-bin <path>      指定 mysql 客户端
#   --docker-image <image>  无客户端时的回退镜像，默认 mysql:8.4
#   --help

set -u

HOST=""
PORT="3306"
DBUSER=""
PASS=""
MYSQL_BIN=""
DOCKER_IMAGE="mysql:8.4"
PORT_SET=0
HOST_SET=0
USER_SET=0

DIR="$(cd "$(dirname "$0")" && pwd)"
SQL_DIR="$DIR/sql"

ORDER="01_tables.sql 02_config.sql 03_seed_data.sql 07_functions.sql 04_views.sql 05_procedures.sql 06_cursor_procedures.sql 08_triggers.sql 09_setup.sql 10_events.sql"

usage() {
	cat <<'EOF'
QuickStart.sh —— 一键建立 db_badminton_mgr

  --host <地址>          数据库地址，默认 127.0.0.1
  --port <端口>          端口，默认 3306
  --user <账号>          管理员账号，默认 root
  --password <密码>      管理员密码
  --mysql-bin <路径>     指定 mysql 客户端
  --docker-image <镜像>  无客户端时使用的镜像，默认 mysql:8.4

不带参数运行则逐项提示输入。
EOF
}

while [ $# -gt 0 ]; do
	case "$1" in
		--host) HOST="$2"; HOST_SET=1; shift 2 ;;
		-P|--port) PORT="$2"; PORT_SET=1; shift 2 ;;
		-u|--user|--username) DBUSER="$2"; USER_SET=1; shift 2 ;;
		-p|--password|--pass) PASS="$2"; shift 2 ;;
		--mysql-bin) MYSQL_BIN="$2"; shift 2 ;;
		--docker-image) DOCKER_IMAGE="$2"; shift 2 ;;
		-h|--help) usage; exit 0 ;;
		*) echo "未知参数：$1"; usage; exit 1 ;;
	esac
done

need_prompt() {
	if [ ! -t 0 ]; then
		echo "错误：$1 未提供，且当前不是交互终端。请用参数传入。"
		exit 1
	fi
}

if [ "$HOST_SET" -eq 0 ]; then
	need_prompt "数据库地址"
	printf '数据库地址 [127.0.0.1]: '
	read -r HOST
	[ -z "$HOST" ] && HOST="127.0.0.1"
fi

if [ "$PORT_SET" -eq 0 ]; then
	need_prompt "端口"
	printf '端口 [%s]: ' "$PORT"
	read -r PORT_IN
	[ -n "${PORT_IN:-}" ] && PORT="$PORT_IN"
fi

if [ "$USER_SET" -eq 0 ]; then
	need_prompt "管理员账号"
	printf '管理员账号 [root]: '
	read -r DBUSER
	[ -z "$DBUSER" ] && DBUSER="root"
fi

if [ -z "$PASS" ]; then
	need_prompt "管理员密码"
	printf '管理员密码: '
	stty -echo 2>/dev/null || true
	read -r PASS
	stty echo 2>/dev/null || true
	echo
fi

if [ ! -d "$SQL_DIR" ]; then
	echo "错误：未找到 sql 目录（$SQL_DIR）"
	exit 1
fi

for f in $ORDER; do
	if [ ! -f "$SQL_DIR/$f" ]; then
		echo "错误：缺少脚本 $SQL_DIR/$f"
		exit 1
	fi
done

MODE=""
if [ -n "$MYSQL_BIN" ]; then
	MODE="local"
elif command -v mysql >/dev/null 2>&1; then
	MODE="local"
	MYSQL_BIN="mysql"
elif command -v docker >/dev/null 2>&1; then
	MODE="docker"
else
	echo "错误：系统里没有 mysql 客户端，也没有 docker。"
	echo "请安装 MySQL 客户端，或安装 Docker 后重试。"
	exit 1
fi

CHOST="$HOST"
DOCKER_NET=""
if [ "$MODE" = "docker" ]; then
	if [ "$(uname -s)" = "Linux" ]; then
		DOCKER_NET="--network host"
	else
		case "$HOST" in
			127.0.0.1|localhost) CHOST="host.docker.internal" ;;
		esac
	fi
fi

echo
echo "目标：$CHOST:$PORT  账号：$DBUSER"
if [ "$MODE" = "docker" ]; then
	echo "模式：Docker 客户端（$DOCKER_IMAGE）"
else
	echo "模式：本机客户端（$MYSQL_BIN）"
fi
echo

run_sql() {
	if [ "$MODE" = "docker" ]; then
		MYSQL_PWD="$PASS" docker run --rm -i $DOCKER_NET -e MYSQL_PWD \
			"$DOCKER_IMAGE" mysql \
			-h "$CHOST" -P "$PORT" -u "$DBUSER" \
			--default-character-set=utf8mb4 < "$1"
	else
		MYSQL_PWD="$PASS" "$MYSQL_BIN" \
			-h "$CHOST" -P "$PORT" -u "$DBUSER" \
			--default-character-set=utf8mb4 < "$1"
	fi
}

run_sql_text() {
	if [ "$MODE" = "docker" ]; then
		MYSQL_PWD="$PASS" docker run --rm -i $DOCKER_NET -e MYSQL_PWD \
			"$DOCKER_IMAGE" mysql -N \
			-h "$CHOST" -P "$PORT" -u "$DBUSER" \
			--default-character-set=utf8mb4 -e "$1"
	else
		MYSQL_PWD="$PASS" "$MYSQL_BIN" -N \
			-h "$CHOST" -P "$PORT" -u "$DBUSER" \
			--default-character-set=utf8mb4 -e "$1"
	fi
}

ERR_FILE="$(mktemp)"
trap 'rm -f "$ERR_FILE"' EXIT

for f in $ORDER; do
	printf '[执行] %-32s' "$f"
	if ! run_sql "$SQL_DIR/$f" 2>"$ERR_FILE"; then
		echo "失败"
		cat "$ERR_FILE"
		exit 1
	fi
	if grep -q '^ERROR' "$ERR_FILE" 2>/dev/null; then
		echo "失败"
		cat "$ERR_FILE"
		exit 1
	fi
	echo "完成"
done

echo
echo "校验："
run_sql_text "SELECT CONCAT('表=', (SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='db_badminton_mgr' AND table_type='BASE TABLE'), ' 视图=', (SELECT COUNT(*) FROM information_schema.views WHERE table_schema='db_badminton_mgr'), ' 过程=', (SELECT COUNT(*) FROM information_schema.routines WHERE routine_schema='db_badminton_mgr' AND routine_type='PROCEDURE'), ' 函数=', (SELECT COUNT(*) FROM information_schema.routines WHERE routine_schema='db_badminton_mgr' AND routine_type='FUNCTION'), ' 触发器=', (SELECT COUNT(*) FROM information_schema.triggers WHERE trigger_schema='db_badminton_mgr'), ' 事件=', (SELECT COUNT(*) FROM information_schema.events WHERE event_schema='db_badminton_mgr'));"

echo
echo "完成。演示数据重置：CALL setup_reset_demo(@c, @m);"
