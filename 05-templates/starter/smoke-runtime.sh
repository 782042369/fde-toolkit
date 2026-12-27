#!/usr/bin/env bash
# ==============================================================================
# FDE Runtime Smoke & Contract Probe Template (smoke-runtime.sh)
# ------------------------------------------------------------------------------
# 用途：补齐“静态 Lint 强、运行态验证空”的短板，用真实运行探针验证服务/接口/前端 E2E。
# 约定：
#   - 项目按需在环境变量或参数中配置真实探针；未配置任何探针时返回 0 并明确 SKIP（不制造假红）
#   - 任何显式启用的探针失败即返回非 0，拒绝口头宣称“已跑通”
#   - 兼容 macOS Bash 3.2+ 与 Linux
# ==============================================================================

set -u
set -o pipefail

HEALTH_URL="${FDE_SMOKE_HEALTH_URL:-}"
EXPECT_SUBSTR="${FDE_SMOKE_EXPECT_SUBSTR:-}"
COMPOSE_FILE="${FDE_SMOKE_COMPOSE_FILE:-}"
E2E_CMD="${FDE_SMOKE_E2E_CMD:-}"
TIMEOUT_SEC="${FDE_SMOKE_TIMEOUT_SEC:-10}"
CHECK_COMPOSE=0

PASS_CNT=0
FAIL_CNT=0
SKIP_CNT=0

usage() {
  cat <<'EOF'
用法: smoke-runtime.sh [选项]

选项:
  --health-url <url>        探测服务健康检查端点（要求 HTTP 2xx）
  --expect <substring>      配合 --health-url，断言响应体包含指定关键字
  --compose [file]          校验 docker compose 配置语法（默认自动探测 docker-compose.yml）
  --e2e-cmd "<cmd>"         执行真实运行态验证命令（优先轻量 CLI 如 playwright-cli / agent-browser、API 契约测试或业务 Oracle）
  --timeout <sec>           HTTP 探测超时秒数（默认 10）
  -h, --help                显示帮助

环境变量（可直接写入项目 .env.smoke 或 CI）:
  FDE_SMOKE_HEALTH_URL      默认健康检查 URL（例: http://127.0.0.1:8000/api/v1/health）
  FDE_SMOKE_EXPECT_SUBSTR   健康检查响应体断言子串（例: "ok"）
  FDE_SMOKE_COMPOSE_FILE    指定 docker compose 文件路径
  FDE_SMOKE_E2E_CMD         默认运行态验证/Oracle 命令
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --health-url)
      shift
      [ $# -gt 0 ] || { echo "[ERROR] --health-url 需要 URL 参数" >&2; exit 2; }
      HEALTH_URL="$1"
      ;;
    --expect)
      shift
      [ $# -gt 0 ] || { echo "[ERROR] --expect 需要子串参数" >&2; exit 2; }
      EXPECT_SUBSTR="$1"
      ;;
    --compose)
      CHECK_COMPOSE=1
      if [ $# -gt 1 ] && [ "${2#-}" = "$2" ]; then
        shift
        COMPOSE_FILE="$1"
      fi
      ;;
    --e2e-cmd)
      shift
      [ $# -gt 0 ] || { echo "[ERROR] --e2e-cmd 需要命令字符串" >&2; exit 2; }
      E2E_CMD="$1"
      ;;
    --timeout)
      shift
      [ $# -gt 0 ] || { echo "[ERROR] --timeout 需要秒数" >&2; exit 2; }
      TIMEOUT_SEC="$1"
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "[ERROR] 未知参数: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
  shift
done

echo "======================================================================"
echo " FDE Runtime Smoke Probe"
echo "======================================================================"

# 1. Docker Compose 配置静态验活（防止入口路径 / 环境变量拼错导致起不来）
if [ "$CHECK_COMPOSE" -eq 1 ] || [ -n "$COMPOSE_FILE" ] || [ -f "docker-compose.yml" ] || [ -f "compose.yml" ]; then
  if [ -z "$COMPOSE_FILE" ]; then
    [ -f "docker-compose.yml" ] && COMPOSE_FILE="docker-compose.yml"
    [ -z "$COMPOSE_FILE" ] && [ -f "compose.yml" ] && COMPOSE_FILE="compose.yml"
  fi
  if [ -n "$COMPOSE_FILE" ] && [ -f "$COMPOSE_FILE" ]; then
    if command -v docker >/dev/null 2>&1 && docker compose version >/dev/null 2>&1; then
      if docker compose -f "$COMPOSE_FILE" config -q >/dev/null 2>&1; then
        echo ">>> [PASS] compose-config ($COMPOSE_FILE)"
        PASS_CNT=$((PASS_CNT + 1))
      else
        echo ">>> [FAIL] compose-config ($COMPOSE_FILE) — docker compose config 校验失败" >&2
        docker compose -f "$COMPOSE_FILE" config -q || true
        FAIL_CNT=$((FAIL_CNT + 1))
      fi
    else
      echo ">>> [SKIP] compose-config — 未安装 docker compose"
      SKIP_CNT=$((SKIP_CNT + 1))
    fi
  fi
fi

# 2. HTTP 健康检查 + 响应体关键字断言
if [ -n "$HEALTH_URL" ]; then
  if ! command -v curl >/dev/null 2>&1; then
    echo ">>> [FAIL] health-probe — 缺少 curl" >&2
    FAIL_CNT=$((FAIL_CNT + 1))
  else
    BODY_TMP="$(mktemp)"
    HTTP_CODE="$(curl -sS --max-time "$TIMEOUT_SEC" -o "$BODY_TMP" -w "%{http_code}" "$HEALTH_URL" 2>/dev/null || echo "000")"
    if [ "$HTTP_CODE" -ge 200 ] && [ "$HTTP_CODE" -lt 300 ]; then
      if [ -n "$EXPECT_SUBSTR" ] && ! grep -Fq "$EXPECT_SUBSTR" "$BODY_TMP"; then
        echo ">>> [FAIL] health-probe ($HEALTH_URL) — HTTP $HTTP_CODE 但响应体缺少关键字: $EXPECT_SUBSTR" >&2
        FAIL_CNT=$((FAIL_CNT + 1))
      else
        echo ">>> [PASS] health-probe ($HEALTH_URL -> HTTP $HTTP_CODE)"
        PASS_CNT=$((PASS_CNT + 1))
      fi
    else
      echo ">>> [FAIL] health-probe ($HEALTH_URL -> HTTP $HTTP_CODE)" >&2
      FAIL_CNT=$((FAIL_CNT + 1))
    fi
    rm -f "$BODY_TMP"
  fi
else
  echo ">>> [SKIP] health-probe — 未设置 --health-url 或 FDE_SMOKE_HEALTH_URL"
  SKIP_CNT=$((SKIP_CNT + 1))
fi

# 3. 真实运行态 / Browser-E2E / 领域 Oracle 命令
if [ -n "$E2E_CMD" ]; then
  echo ">>> [RUN]  e2e-oracle: $E2E_CMD"
  if bash -c "$E2E_CMD"; then
    echo ">>> [PASS] e2e-oracle"
    PASS_CNT=$((PASS_CNT + 1))
  else
    echo ">>> [FAIL] e2e-oracle" >&2
    FAIL_CNT=$((FAIL_CNT + 1))
  fi
else
  echo ">>> [SKIP] e2e-oracle — 未设置 --e2e-cmd 或 FDE_SMOKE_E2E_CMD"
  SKIP_CNT=$((SKIP_CNT + 1))
fi

echo "----------------------------------------------------------------------"
echo "SMOKE RESULT: PASS=${PASS_CNT}  FAIL=${FAIL_CNT}  SKIP=${SKIP_CNT}"
echo "======================================================================"

[ "$FAIL_CNT" -eq 0 ] || exit 1
exit 0
