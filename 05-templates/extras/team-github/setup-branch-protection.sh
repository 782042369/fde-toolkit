#!/usr/bin/env bash
# ==============================================================================
# FDE GitHub Branch Protection & Rulesets Setup Helper (v2.7)
# ------------------------------------------------------------------------------
# 支持两种模式：
#   1. --mode rulesets（推荐用于多人分级自动 PR + 绿区自动推进）：
#      - 启用 GitHub Merge Queue（防多 PR 各自绿灯合一起红）
#      - 强制状态检查 "FDE PR Gate" + 禁强推/禁删主干
#      - 允许按 CODEOWNERS 分级：仅红/黄/迁移/依赖/治理区卡人工审，纯绿区允许自动合入
#   2. --mode classic（默认兼容）：传统分支保护 API（全仓固定审批人数）
# 安全原则：默认 --dry-run 预览，显式 --apply 才写入远端 GitHub。
# ==============================================================================

set -u
set -o pipefail

REPO=""
BRANCH="main"
MODE="classic"
CHECK_NAME="FDE PR Gate"
REQUIRED_APPROVALS="1"
ENFORCE_ADMINS="false"
ENABLE_MERGE_QUEUE=1
APPLY_MODE=0

usage() {
  cat <<'EOF'
用法: setup-branch-protection.sh --repo <owner/repo> [选项]

必填:
  --repo <owner/repo>        目标 GitHub 仓库（例如 acme-org/client-ai-app）

选项:
  --mode <classic|rulesets>  保护模式（默认 classic；多人绿区自动合入推荐 rulesets）
  --branch <name>            受保护分支名（默认 main）
  --check-name <name>        必过状态检查名（默认 "FDE PR Gate"）
  --required-approvals <N>   审批人数（classic 默认 1；rulesets 分级自动合入可设 0 并配 CODEOWNERS）
  --no-merge-queue           rulesets 模式下关闭 Merge Queue（默认开启）
  --enforce-admins           classic 模式下管理员同受约束（默认 false）
  --dry-run                  仅预览 gh api 命令与 JSON Payload（默认行为）
  --apply                    显式授权写入远端 GitHub
  -h, --help                 显示帮助

示例:
  # 1. 多人分级自动 PR + 绿区自动推进（推荐：Rulesets + Merge Queue）
  ./scripts/setup-branch-protection.sh --repo org/repo --mode rulesets --required-approvals 0 --dry-run
  ./scripts/setup-branch-protection.sh --repo org/repo --mode rulesets --required-approvals 0 --apply

  # 2. 保守传统全仓人工审批
  ./scripts/setup-branch-protection.sh --repo org/repo --mode classic --required-approvals 1 --apply
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --repo) shift; REPO="${1:-}" ;;
    --mode) shift; MODE="${1:-classic}" ;;
    --branch) shift; BRANCH="${1:-main}" ;;
    --check-name) shift; CHECK_NAME="${1:-FDE PR Gate}" ;;
    --required-approvals) shift; REQUIRED_APPROVALS="${1:-1}" ;;
    --no-merge-queue) ENABLE_MERGE_QUEUE=0 ;;
    --enforce-admins) ENFORCE_ADMINS="true" ;;
    --dry-run) APPLY_MODE=0 ;;
    --apply) APPLY_MODE=1 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "[ERROR] 未知参数: $1" >&2; usage >&2; exit 2 ;;
  esac
  shift
done

if [ -z "$REPO" ] || ! printf '%s' "$REPO" | grep -Eq '^[^/]+/[^/]+$'; then
  echo "[ERROR] 必须指定合法的 --repo <owner/repo>" >&2
  exit 2
fi

case "$MODE" in
  classic|rulesets) ;;
  *) echo "[ERROR] --mode 仅支持 classic 或 rulesets" >&2; exit 2 ;;
esac

if ! printf '%s' "$REQUIRED_APPROVALS" | grep -Eq '^[0-9]+$'; then
  echo "[ERROR] --required-approvals 必须为非负整数" >&2
  exit 2
fi

if ! command -v python3 >/dev/null 2>&1; then
  echo "[ERROR] 需要 python3 生成 JSON Payload" >&2
  exit 2
fi

if [ "$MODE" = "rulesets" ]; then
  API_METHOD="POST"
  API_ENDPOINT="repos/${REPO}/rulesets"
  PAYLOAD="$(python3 - "$BRANCH" "$CHECK_NAME" "$REQUIRED_APPROVALS" "$ENABLE_MERGE_QUEUE" <<'PY'
import json, sys
branch, check_name, approvals, mq = sys.argv[1], sys.argv[2], int(sys.argv[3]), sys.argv[4] == "1"

rules = [
    {"type": "deletion"},
    {"type": "non_fast_forward"},
    {
        "type": "pull_request",
        "parameters": {
            "required_approving_review_count": approvals,
            "dismiss_stale_reviews_on_push": True,
            "require_code_owner_review": True,
            "require_last_push_approval": False,
            "required_review_thread_resolution": True,
        },
    },
    {
        "type": "required_status_checks",
        "parameters": {
            "strict_required_status_checks_policy": True,
            "required_status_checks": [{"context": check_name}],
        },
    },
]
if mq:
    rules.append({
        "type": "merge_queue",
        "parameters": {
            "merge_method": "SQUASH",
            "max_entries_to_build": 3,
            "min_entries_to_merge": 1,
            "max_entries_to_merge": 3,
            "min_entries_to_merge_wait_minutes": 1,
            "grouping_strategy": "ALLGREEN",
            "check_response_timeout_minutes": 15,
        },
    })

payload = {
    "name": f"FDE Tiered Auto-PR Guard ({branch})",
    "target": "branch",
    "enforcement": "active",
    "conditions": {
        "ref_name": {
            "include": [f"refs/heads/{branch}"],
            "exclude": [],
        }
    },
    "rules": rules,
}
print(json.dumps(payload, indent=2, ensure_ascii=False))
PY
)"
else
  API_METHOD="PUT"
  API_ENDPOINT="repos/${REPO}/branches/${BRANCH}/protection"
  PAYLOAD="$(python3 - "$CHECK_NAME" "$REQUIRED_APPROVALS" "$ENFORCE_ADMINS" <<'PY'
import json, sys
check_name, approvals, enforce_admins = sys.argv[1], int(sys.argv[2]), sys.argv[3].lower() == "true"

payload = {
    "required_status_checks": {
        "strict": True,
        "contexts": [check_name],
    },
    "enforce_admins": enforce_admins,
    "required_pull_request_reviews": {
        "dismiss_stale_reviews": True,
        "require_code_owner_reviews": True,
        "required_approving_review_count": approvals,
    },
    "restrictions": None,
    "allow_force_pushes": False,
    "allow_deletions": False,
}
print(json.dumps(payload, indent=2, ensure_ascii=False))
PY
)"
fi

echo "======================================================================"
echo " FDE GitHub Guard Setup | Repo: ${REPO} | Branch: ${BRANCH} | Mode: ${MODE}"
echo " Check: \"${CHECK_NAME}\" | Approvals: ${REQUIRED_APPROVALS} | MergeQueue: ${ENABLE_MERGE_QUEUE}"
echo " Action: $([ "$APPLY_MODE" -eq 1 ] && echo 'APPLY (写入远端 GitHub)' || echo 'DRY-RUN (仅预览)')"
echo "======================================================================"
echo ""
echo "目标命令:"
echo "  gh api --method ${API_METHOD} -H \"Accept: application/vnd.github+json\" \"${API_ENDPOINT}\" --input -"
echo ""
echo "请求 JSON Payload:"
printf '%s\n' "$PAYLOAD"
echo ""

if [ "$APPLY_MODE" -eq 0 ]; then
  echo "[DRY-RUN] 未改动远端仓库。确认无误后附加 --apply 执行。"
  if [ "$MODE" = "rulesets" ]; then
    echo "提示（多人分级自动 PR 最佳实践）："
    echo "  1) 已在 CODEOWNERS 仅将 Tier 2（红区/黄区/迁移/依赖/治理）挂给团队 Owner，绿区不强制人工审批；"
    echo "  2) 设 --required-approvals 0 + require_code_owner_review=true 后：Tier 2 仍必经人工批准，Tier 0/1 过 FDE PR Gate 即可进 Merge Queue 自动合入；"
    echo "  3) 在仓库 Settings -> General 勾选 Allow auto-merge，并将仓库 Variable FDE_ENABLE_GREEN_AUTO_MERGE 设为 true；"
    echo "  4) 若需主干 CI 自动回推 .fde/state.md 与 .fde/feature-list.json，请在 Ruleset Bypass 列表加入维护者/App 或配置 FDE_STATE_SYNC_TOKEN。"
  fi
  exit 0
fi

if ! command -v gh >/dev/null 2>&1 || ! gh auth status >/dev/null 2>&1; then
  echo "[ERROR] --apply 需要已登录的 gh CLI（请执行 gh auth login）" >&2
  exit 1
fi

echo ">>> 正在应用 ${MODE} 规则至 ${REPO} (${BRANCH})..."
if printf '%s\n' "$PAYLOAD" | gh api --method "$API_METHOD" -H "Accept: application/vnd.github+json" "$API_ENDPOINT" --input - >/dev/null; then
  echo "[SUCCESS] ${MODE} 保护规则已生效：${REPO}@${BRANCH}"
  exit 0
else
  echo "[FAIL] 应用失败，请确认账号具 Admin 权限（Merge Queue 与 Rulesets 需 GitHub 组织/仓库支持对应计划）。" >&2
  exit 1
fi
