#!/usr/bin/env bash
# ==============================================================================
# FDE Closed-Loop Sync Tool (fde-sync.sh)
# ------------------------------------------------------------------------------
# 用途：将底座工具箱已修复的通用引擎脚本安全同步到已有客户仓库，彻底解决
#       “底座修了坑、老项目还在跑旧脚本”的漂移问题。
# 安全承诺：
#   - 永不触碰客户业务源码、AGENTS.md、.fde/01..05*.md、.fde/feature-list.json、.fde/changes/
#   - 默认 --dry-run 预览漂移状态；仅显式传 --apply 才写盘
#   - 可选 --with-guardrails / --with-ci 分别同步通用规则与 GitHub Actions 模板
#   - 兼容 macOS Bash 3.2+ 与 Linux
# ==============================================================================

set -u
set -o pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
TEMPLATES_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd -P)"
GUARDRAILS_SRC="${TEMPLATES_ROOT}/guardrails"
TEAM_KIT_SRC="${TEMPLATES_ROOT}/team-github-kit"

TARGET_DIR=""
APPLY=0
SHOW_DIFF=0
SYNC_GUARDRAILS=0
SYNC_CI=0

SAME_COUNT=0
DRIFT_COUNT=0
MISSING_COUNT=0
UPDATED_COUNT=0

usage() {
  cat <<'EOF'
用法: fde-sync.sh --target <existing-repo-dir> [选项]

必填:
  --target <dir>         已初始化的客户/项目仓库根目录

选项:
  --dry-run              仅检查漂移不写盘（默认行为）
  --diff                 打印每个漂移文件的 unified diff 摘要（前 40 行）
  --apply                正式将底座通用引擎同步覆盖至目标仓
  --with-guardrails      同步 guardrails/ast-grep-rules.yml 与 dependency-cruiser.cjs（慎用：若项目已定制规则请先 --diff）
  --with-ci              同步 .github/workflows/fde-*.yml（仅当目标仓已启用 CI 时）
  -h, --help             显示帮助

绝不触碰的文件（100% 保护）:
  AGENTS.md、.fde/feature-list.json、.fde/state.md、.fde/01..05*.md、.fde/changes/、.fde/solutions/、业务源码
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --target)
      shift
      [ $# -gt 0 ] || { echo "[ERROR] --target 需要目录参数" >&2; exit 2; }
      TARGET_DIR="$1"
      ;;
    --dry-run)
      APPLY=0
      ;;
    --diff)
      SHOW_DIFF=1
      ;;
    --apply)
      APPLY=1
      ;;
    --with-guardrails)
      SYNC_GUARDRAILS=1
      ;;
    --with-ci)
      SYNC_CI=1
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

if [ -z "$TARGET_DIR" ] || [ ! -d "$TARGET_DIR" ]; then
  echo "[ERROR] 目标仓库目录不存在: ${TARGET_DIR:-<empty>}" >&2
  exit 2
fi

TARGET_ABS="$(cd "$TARGET_DIR" && pwd -P)"

sync_one() {
  local src="$1"
  local dst_rel="$2"
  local make_exec="${3:-0}"
  local only_if_exists="${4:-0}"
  local dst="${TARGET_ABS}/${dst_rel}"

  if [ ! -f "$src" ]; then
    echo "[ERROR] 底座模板缺失: $src" >&2
    exit 1
  fi

  if [ ! -f "$dst" ]; then
    if [ "$only_if_exists" -eq 1 ]; then
      return 0
    fi
    MISSING_COUNT=$((MISSING_COUNT + 1))
    if [ "$APPLY" -eq 1 ]; then
      mkdir -p "$(dirname "$dst")"
      cp "$src" "$dst"
      [ "$make_exec" -eq 1 ] && chmod +x "$dst"
      echo "  [ADD]     ${dst_rel}"
      UPDATED_COUNT=$((UPDATED_COUNT + 1))
    else
      echo "  [MISSING] ${dst_rel}（底座新增，--apply 将补充）"
    fi
    return 0
  fi

  if cmp -s "$src" "$dst"; then
    echo "  [OK]      ${dst_rel}（已是最新）"
    SAME_COUNT=$((SAME_COUNT + 1))
    return 0
  fi

  DRIFT_COUNT=$((DRIFT_COUNT + 1))
  if [ "$APPLY" -eq 1 ]; then
    cp "$src" "$dst"
    [ "$make_exec" -eq 1 ] && chmod +x "$dst"
    echo "  [UPDATE]  ${dst_rel}"
    UPDATED_COUNT=$((UPDATED_COUNT + 1))
  else
    echo "  [DRIFT]   ${dst_rel}（与底座存在差异，加 --diff 查看或 --apply 同步）"
    if [ "$SHOW_DIFF" -eq 1 ]; then
      diff -u "$dst" "$src" | head -n 40 || true
      echo "  ..."
    fi
  fi
}

echo "======================================================================"
echo " FDE Closed-Loop Sync | Target: ${TARGET_ABS}"
echo " Mode: $( [ "$APPLY" -eq 1 ] && echo "APPLY" || echo "DRY-RUN" ) | Guardrails: ${SYNC_GUARDRAILS} | CI: ${SYNC_CI}"
echo "======================================================================"

# 核心确定性引擎脚本（始终检查）
sync_one "${GUARDRAILS_SRC}/verify-loop.sh" "scripts/verify-loop.sh" 1 0
sync_one "${GUARDRAILS_SRC}/check-commit-msg.sh" "scripts/check-commit-msg.sh" 1 0
sync_one "${GUARDRAILS_SRC}/smoke-runtime.sh" "scripts/smoke-runtime.sh" 1 0
sync_one "${SCRIPT_DIR}/check-feature-list.py" "scripts/check-feature-list.py" 1 0
sync_one "${SCRIPT_DIR}/test-guardrails.sh" "scripts/test-guardrails.sh" 1 0
sync_one "${SCRIPT_DIR}/test-guardrails.sh" ".fde/guardrail-fixtures/test-guardrails.sh" 1 1
sync_one "${SCRIPT_DIR}/githooks/pre-commit" ".githooks/pre-commit" 1 0
sync_one "${SCRIPT_DIR}/githooks/commit-msg" ".githooks/commit-msg" 1 0
sync_one "${SCRIPT_DIR}/eval-runner.py" "scripts/eval-runner.py" 1 1
sync_one "${SCRIPT_DIR}/eval-runner.py" ".fde/evals/eval-runner.py" 1 1

if [ "$SYNC_GUARDRAILS" -eq 1 ]; then
  sync_one "${GUARDRAILS_SRC}/ast-grep-rules.yml" "guardrails/ast-grep-rules.yml" 0 1
  sync_one "${GUARDRAILS_SRC}/dependency-cruiser.cjs" "guardrails/dependency-cruiser.cjs" 0 1
fi

if [ "$SYNC_CI" -eq 1 ]; then
  sync_one "${TEAM_KIT_SRC}/fde-auto-pr.sh" "scripts/fde-auto-pr.sh" 1 0
  sync_one "${TEAM_KIT_SRC}/setup-branch-protection.sh" "scripts/setup-branch-protection.sh" 1 1
  sync_one "${TEAM_KIT_SRC}/.github/workflows/fde-pr-gate.yml" ".github/workflows/fde-pr-gate.yml" 0 1
  sync_one "${TEAM_KIT_SRC}/.github/workflows/fde-main-state-sync.yml" ".github/workflows/fde-main-state-sync.yml" 0 1
  sync_one "${TEAM_KIT_SRC}/.github/workflows/fde-weekly-hygiene.yml" ".github/workflows/fde-weekly-hygiene.yml" 0 1
fi

echo "----------------------------------------------------------------------"
echo "汇总: 最新=${SAME_COUNT}  漂移=${DRIFT_COUNT}  待补=${MISSING_COUNT}  已写入=${UPDATED_COUNT}"
if [ "$APPLY" -eq 0 ] && [ $((DRIFT_COUNT + MISSING_COUNT)) -gt 0 ]; then
  echo "提示：确认无误后追加 --apply 执行同步（不会改动业务代码与 AGENTS.md/.fde/ 业务账本）。"
fi
echo "======================================================================"
exit 0
