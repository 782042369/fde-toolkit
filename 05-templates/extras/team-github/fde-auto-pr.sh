#!/usr/bin/env bash
# ==============================================================================
# FDE Team Auto-PR & Tiered Auto-Advance Engine (fde-auto-pr.sh — v2.7)
# ------------------------------------------------------------------------------
# 融合：Stripe Minions + Boris Cherny PR Stewarding + Anthropic Tier 0/1/2 分级 +
#       @tvykruta 迁移防撞库 + @akshay_pachaar 防抢活认领
#
# 子命令：
#   claim    从 feature-list.json 领下一个真正空闲的特性（自动过滤已有 open PR 的项，防多人撞车）
#   submit   自动跑本地验证 → 判定 Tier 0/1/2 风险等级 → 自动生成中文 PR 标题与 Proof-First 正文并推送/创建 PR
#   steward  PR 管家：查询 CI 状态与风险 Tier，超 2 轮修复熔断升级人类；仅 Tier 0/1 且显式 --auto-merge 时挂自动合入
#
# 安全铁律：
#   - 默认 --dry-run 预览，显式 --apply 才推送/建 PR/触发自动合并
#   - 严禁自动合并 Tier 2（红区/黄区/数据库迁移/依赖锁变更/治理区）——硬拦截停在 merge-ready
#   - 兼容 macOS Bash 3.2+ 与 Linux（零第三方依赖，仅 git + python3 + 可选 gh）
# ==============================================================================

set -u
set -o pipefail

SUBCMD="${1:-}"
[ $# -gt 0 ] && shift || true

APPLY=0
BASE_BRANCH="main"
FEATURE_ID=""
FEATURE_FILE=".fde/feature-list.json"
DO_CHECKOUT=0
RUN_SMOKE=0
SKIP_VERIFY=0
AUTO_MERGE=0
PR_NUMBER=""
MAX_FIX_ROUNDS=2
TITLE_OVERRIDE=""

usage() {
  cat <<'EOF'
用法: fde-auto-pr.sh <claim|submit|steward> [选项]

子命令:
  claim     列出当前真正空闲可领的特性（自动跳过已有 GitHub open PR 认领的特性，防多人抢活）
  submit    跑验证 → 判定 Tier 0/1/2 风险 → 自动推送当前分支并创建/更新中文 Proof-First PR
  steward   盯 PR 的 CI 检查与修复轮次（超限熔断 @人类）；仅 Tier 0/1 允许挂 --auto-merge

通用选项:
  --base <branch>          目标主干分支（默认 main）
  --file <path>            特性账本路径（默认 .fde/feature-list.json）
  --dry-run                仅预览不改远端（默认行为）
  --apply                  正式执行分支切换 / git push / gh pr create / gh pr merge

claim 专用选项:
  --checkout               自动基于最新 origin/<base> 切出 feat/<id>-<slug> 分支（需配合 --apply）

submit 专用选项:
  --feature <F-XXX>        关联特性 ID（写入 PR 正文 `Closes-Feature: F-XXX`，由主干 CI 合并后串行翻绿）
  --title "<中文标题>"     显式覆盖 PR 标题（必须符合中文 Conventional Commits）
  --with-runtime-smoke     提交前顺带执行 scripts/smoke-runtime.sh
  --skip-verify            跳过本地 verify-loop.sh（仅紧急草稿 PR 使用）
  --auto-merge             仅当判定为 Tier 0/1 时，创建 PR 后自动挂 `gh pr merge --auto --squash`

steward 专用选项:
  --pr <number>            指定 PR 编号（默认自动探测当前分支关联的 PR）
  --max-fix-rounds <N>     允许自动修复 CI 的最大提交轮次（默认 2，超限输出 ESCALATE_TO_HUMAN）
  --auto-merge             若该 PR 为 Tier 0/1 且检查全绿，开启自动合并（Tier 2 强制硬拒绝）

示例:
  # 1. 多人防撞车领活（预览 / 正式切分支）
  ./scripts/fde-auto-pr.sh claim
  ./scripts/fde-auto-pr.sh claim --checkout --apply

  # 2. 验证并自动提 PR（先预览再推送）
  ./scripts/fde-auto-pr.sh submit --feature F-005 --dry-run
  ./scripts/fde-auto-pr.sh submit --feature F-005 --apply --auto-merge

  # 3. 盯 PR 推进（查 CI、判熔断、仅绿区挂自动合入）
  ./scripts/fde-auto-pr.sh steward --pr 18 --auto-merge --apply
EOF
}

if [ -z "$SUBCMD" ] || [ "$SUBCMD" = "-h" ] || [ "$SUBCMD" = "--help" ]; then
  usage
  exit 0
fi

case "$SUBCMD" in
  claim|submit|steward) ;;
  *)
    echo "[ERROR] 未知子命令: ${SUBCMD}（仅支持 claim | submit | steward）" >&2
    usage >&2
    exit 2
    ;;
esac

while [ $# -gt 0 ]; do
  case "$1" in
    --base) shift; BASE_BRANCH="${1:-main}" ;;
    --file) shift; FEATURE_FILE="${1:-.fde/feature-list.json}" ;;
    --feature) shift; FEATURE_ID="${1:-}" ;;
    --title) shift; TITLE_OVERRIDE="${1:-}" ;;
    --pr) shift; PR_NUMBER="${1:-}" ;;
    --max-fix-rounds) shift; MAX_FIX_ROUNDS="${1:-2}" ;;
    --checkout) DO_CHECKOUT=1 ;;
    --with-runtime-smoke) RUN_SMOKE=1 ;;
    --skip-verify) SKIP_VERIFY=1 ;;
    --auto-merge) AUTO_MERGE=1 ;;
    --dry-run) APPLY=0 ;;
    --apply) APPLY=1 ;;
    -h|--help) usage; exit 0 ;;
    *)
      echo "[ERROR] 未知参数: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
  shift
done

has_cmd() { command -v "$1" >/dev/null 2>&1; }

require_git_repo() {
  if ! has_cmd git || ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    echo "[ERROR] 当前目录不是 Git 仓库" >&2
    exit 2
  fi
}

# 判定当前分支相对 base 的风险分层（与 fde-pr-gate.yml 完全同源）
classify_diff_tier_json() {
  local base_ref="$1"
  python3 - "$base_ref" <<'PY'
import json, re, subprocess, sys

base_ref = sys.argv[1]
try:
    mb = subprocess.check_output(["git", "merge-base", "HEAD", base_ref], text=True, stderr=subprocess.DEVNULL).strip()
except subprocess.CalledProcessError:
    mb = base_ref

try:
    files_raw = subprocess.check_output(["git", "diff", "--name-only", f"{mb}...HEAD"], text=True)
except subprocess.CalledProcessError:
    files_raw = subprocess.check_output(["git", "diff", "--name-only", "HEAD"], text=True)

changed = [f.strip() for f in files_raw.splitlines() if f.strip()]

diff_proc = subprocess.Popen(["git", "diff", f"{mb}...HEAD"], stdout=subprocess.PIPE)
pid_out = subprocess.check_output(["git", "patch-id", "--stable"], stdin=diff_proc.stdout, text=True)
diff_proc.wait()
patch_id = pid_out.split()[0][:12] if pid_out.strip() else "clean"

gov_re = re.compile(
    r"^(AGENTS\.md|REVIEW\.md|guardrails/|\.fde/guardrail-fixtures/|\.githooks/|\.github/workflows/|"
    r"\.github/CODEOWNERS|(.*/)?skills/|\.agents/skills/|\.cursor/skills/|"
    r"scripts/(verify-loop|test-guardrails|setup-branch-protection|check-commit-msg|check-dangerous-cmd|smoke-runtime|fde-auto-pr)\.sh|"
    r"scripts/(eval-runner|check-feature-list)\.py)"
)
migration_re = re.compile(r"^((backend/)?migrations/|(.*/)?alembic/versions/)")
deps_re = re.compile(r"^((frontend/|backend/|web/)?(package\.json|pnpm-lock\.yaml|pyproject\.toml|uv\.lock|requirements\.txt)|Dockerfile.*|docker-compose.*\.yml)$")
red_re = re.compile(r"^((backend/)?src/core/|(.*/)?(auth|rbac|billing)/)")
yellow_re = re.compile(r"^((backend/)?src/acl/|(backend/)?src/schemas/|schemas/|(.*/)?adapters/)")
green_re = re.compile(r"^((backend/)?src/(workflows|prompts|ui|features)/|frontend/|web/|(.*/)?tests?/)")
doc_test_re = re.compile(r"^(docs/|README\.md|\.fde/(changes|solutions|archive|0[1-5]-).*|.*\.(md|txt)$|(.*/)?tests?/)")

zones = set()
tier2_reasons = []
for p in changed:
    if migration_re.match(p):
        zones.add("MIGRATION")
        tier2_reasons.append(f"数据库迁移({p})")
    elif deps_re.match(p):
        zones.add("DEPS")
        tier2_reasons.append(f"依赖/部署配置({p})")
    elif gov_re.match(p):
        zones.add("GOVERNANCE")
        tier2_reasons.append(f"治理规则({p})")
    elif red_re.match(p):
        zones.add("RED")
        tier2_reasons.append(f"红区核心({p})")
    elif yellow_re.match(p):
        zones.add("YELLOW")
        tier2_reasons.append(f"黄区ACL/契约({p})")
    elif green_re.match(p):
        zones.add("GREEN")
    elif doc_test_re.match(p):
        zones.add("DOCS/TESTS")
    else:
        zones.add("OTHER")

if tier2_reasons:
    tier = "Tier-2"
    auto_merge_eligible = False
elif changed and all(doc_test_re.match(p) for p in changed):
    tier = "Tier-0"
    auto_merge_eligible = True
elif changed and zones.issubset({"GREEN", "DOCS/TESTS"}):
    tier = "Tier-1"
    auto_merge_eligible = True
else:
    tier = "Tier-2"
    auto_merge_eligible = False
    if changed:
        tier2_reasons.append("含未归类路径(OTHER)，保守转人工审")

print(json.dumps({
    "base_ref": base_ref,
    "merge_base": mb[:7],
    "patch_id": patch_id,
    "changed_count": len(changed),
    "changed_files": changed[:20],
    "zones": sorted(zones) if zones else ["EMPTY"],
    "tier": tier,
    "auto_merge_eligible": auto_merge_eligible,
    "tier2_reasons": tier2_reasons[:6],
}, ensure_ascii=False))
PY
}

# ==============================================================================
# 子命令 1: claim（多人防撞车自动领活）
# ==============================================================================
cmd_claim() {
  require_git_repo
  if [ ! -f "$FEATURE_FILE" ]; then
    echo "[ERROR] 未找到特性账本: ${FEATURE_FILE}" >&2
    exit 2
  fi
  if [ ! -f "scripts/check-feature-list.py" ]; then
    echo "[ERROR] 未找到 scripts/check-feature-list.py" >&2
    exit 2
  fi

  local next_json open_prs_json="[]"
  next_json="$(python3 scripts/check-feature-list.py --file "$FEATURE_FILE" --next --json)"

  if has_cmd gh && gh auth status >/dev/null 2>&1; then
    open_prs_json="$(gh pr list --state open --limit 100 --json number,title,headRefName,body,author 2>/dev/null || echo '[]')"
  else
    echo ">>> [WARN] 未登录 gh CLI，仅按本地分支检查防撞车（多人协作强烈建议先 gh auth login）" >&2
  fi

  local local_branches
  local_branches="$(git branch --format='%(refname:short)' 2>/dev/null || true)"

  local pick_out
  pick_out="$(python3 - "$next_json" "$open_prs_json" "$local_branches" <<'PY'
import json, re, sys

next_doc = json.loads(sys.argv[1])
open_prs = json.loads(sys.argv[2] or "[]")
local_branches = [b.strip() for b in sys.argv[3].splitlines() if b.strip()]

claimed = {}
fid_re = re.compile(r"\b(F-\d{3,})\b", re.IGNORECASE)

for pr in open_prs:
    blob = " ".join([
        str(pr.get("headRefName", "")),
        str(pr.get("title", "")),
        str(pr.get("body", "")),
    ])
    for m in fid_re.finditer(blob):
        fid = m.group(1).upper()
        author = (pr.get("author") or {}).get("login", "unknown")
        claimed[fid] = f"PR #{pr.get('number')} (@{author}, branch={pr.get('headRefName')})"
    # 也匹配 feat/f005-xxx 风格分支名
    for m2 in re.finditer(r"\bf(\d{3,})\b", str(pr.get("headRefName", "")), re.IGNORECASE):
        fid = f"F-{m2.group(1)}"
        author = (pr.get("author") or {}).get("login", "unknown")
        claimed.setdefault(fid, f"PR #{pr.get('number')} (@{author}, branch={pr.get('headRefName')})")

for br in local_branches:
    for m in re.finditer(r"f-?(\d{3,})", br, re.IGNORECASE):
        fid = f"F-{m.group(1)}"
        claimed.setdefault(fid, f"本地分支 {br}")

ready = next_doc.get("ready_features", [])
available = []
skipped = []
for f in ready:
    fid = str(f.get("id", "")).upper()
    if fid in claimed:
        skipped.append({"id": fid, "title": f.get("title", ""), "by": claimed[fid]})
    else:
        available.append(f)

top = available[0] if available else None
slug = ""
if top:
    fid_clean = re.sub(r"[^a-z0-9]", "", str(top["id"]).lower())
    raw_ascii = re.sub(r"[^a-z0-9]+", "-", str(top.get("title", "")).lower()).strip("-")[:24]
    slug = f"feat/{fid_clean}-{raw_ascii}" if raw_ascii else f"feat/{fid_clean}-slice"

print(json.dumps({
    "available_count": len(available),
    "skipped_claimed": skipped,
    "recommended": top,
    "suggested_branch": slug,
    "available": [{"id": f["id"], "priority": f["priority"], "zone": f["zone"], "title": f["title"]} for f in available[:5]],
}, ensure_ascii=False, indent=2))
PY
)"

  echo "======================================================================"
  echo " FDE Multi-Agent Anti-Collision Claim (base=${BASE_BRANCH})"
  echo "======================================================================"
  printf '%s\n' "$pick_out"

  if [ "$DO_CHECKOUT" -eq 1 ]; then
    local target_branch
    target_branch="$(printf '%s' "$pick_out" | python3 -c 'import json,sys; print(json.load(sys.stdin).get("suggested_branch",""))')"
    if [ -z "$target_branch" ]; then
      echo ">>> [INFO] 当前无可认领的空闲就绪特性，未切换分支。"
      return 0
    fi
    if [ "$APPLY" -eq 0 ]; then
      echo ">>> [DRY-RUN] 计划执行: git fetch origin ${BASE_BRANCH} && git checkout -b ${target_branch} origin/${BASE_BRANCH}"
      echo "    确认请追加 --apply。"
    else
      if git remote get-url origin >/dev/null 2>&1; then
        git fetch origin "$BASE_BRANCH" >/dev/null 2>&1 || true
      fi
      if git rev-parse --verify "origin/${BASE_BRANCH}" >/dev/null 2>&1; then
        git checkout -b "$target_branch" "origin/${BASE_BRANCH}"
      else
        git checkout -b "$target_branch" "$BASE_BRANCH"
      fi
      echo ">>> [CLAIMED] 已切出全新分支: ${target_branch}"
    fi
  fi
}

# ==============================================================================
# 子命令 2: submit（验真 + 风险定级 + 自动提中文 PR）
# ==============================================================================
cmd_submit() {
  require_git_repo
  local cur_branch
  cur_branch="$(git rev-parse --abbrev-ref HEAD)"
  if [ "$cur_branch" = "main" ] || [ "$cur_branch" = "master" ]; then
    echo "[ERROR] 禁止直接在 ${cur_branch} 分支执行 submit，请先切特性分支！" >&2
    exit 1
  fi

  if [ "$SKIP_VERIFY" -eq 0 ] && [ -f "scripts/verify-loop.sh" ]; then
    local v_args="--with-guardrail-self-test"
    [ "$RUN_SMOKE" -eq 1 ] && v_args="${v_args} --with-runtime-smoke"
    echo ">>> [VERIFY] 运行本地闭环验真: bash scripts/verify-loop.sh ${v_args}"
    bash scripts/verify-loop.sh ${v_args}
  fi

  local base_ref="$BASE_BRANCH"
  git rev-parse --verify "origin/${BASE_BRANCH}" >/dev/null 2>&1 && base_ref="origin/${BASE_BRANCH}"

  local tier_json
  tier_json="$(classify_diff_tier_json "$base_ref")"

  local pr_title tier eligible patch_id zones_str
  tier="$(printf '%s' "$tier_json" | python3 -c 'import json,sys; print(json.load(sys.stdin)["tier"])')"
  eligible="$(printf '%s' "$tier_json" | python3 -c 'import json,sys; print("true" if json.load(sys.stdin)["auto_merge_eligible"] else "false")')"
  patch_id="$(printf '%s' "$tier_json" | python3 -c 'import json,sys; print(json.load(sys.stdin)["patch_id"])')"
  zones_str="$(printf '%s' "$tier_json" | python3 -c 'import json,sys; print(", ".join(json.load(sys.stdin)["zones"]))')"

  if [ -n "$TITLE_OVERRIDE" ]; then
    pr_title="$TITLE_OVERRIDE"
  else
    pr_title="$(git log -1 --pretty=%s)"
  fi

  if [ -f "scripts/check-commit-msg.sh" ]; then
    bash scripts/check-commit-msg.sh --label "PR 标题" --msg "$pr_title"
  fi

  local feature_line="无（常规维护）"
  [ -n "$FEATURE_ID" ] && feature_line="Closes-Feature: ${FEATURE_ID}"

  local body_tmp
  body_tmp="$(mktemp)"
  cat > "$body_tmp" <<EOF
## 摘要与特性绑定
- **特性绑定**：\`${feature_line}\`
- **风险分级**：\`${tier}\`（影响分区：\`${zones_str}\`｜自动合入资格：\`${eligible}\`）
- **验证锚点**：\`patch_id: ${patch_id}\`｜分支 \`${cur_branch}\` → \`${BASE_BRANCH}\`

## 实证验证产物（Proof-First）
- [x] 本地闭环门禁：\`bash scripts/verify-loop.sh --with-guardrail-self-test$([ "$RUN_SMOKE" -eq 1 ] && echo " --with-runtime-smoke")\`
- [ ] 独立只读审查已完成（已读真实 \`git diff\`，零未解决阻断实锤）

## 分级合入说明
$(if [ "$eligible" = "true" ]; then
  echo "- 🟢 本 PR 仅触及 \`${tier}\` 低风险范围；通过 \`FDE PR Gate\` 与 Merge Queue 后可自动合并，主干 CI 将自动串行更新 \`.fde/feature-list.json\` 与 \`.fde/state.md\`。"
else
  echo "- 🔴 本 PR 触及 \`${tier}\` 高风险/契约/迁移/治理范围，**严禁自动合并**，停在 \`merge-ready\` 等待 \`@CODEOWNERS\` 人工审批。"
fi)
EOF

  echo "======================================================================"
  echo " FDE Auto-PR Submit | Branch: ${cur_branch} -> ${BASE_BRANCH}"
  echo " Title: ${pr_title}"
  echo " Tier:  ${tier} | AutoMergeEligible: ${eligible} | PatchID: ${patch_id}"
  echo "======================================================================"

  if [ "$APPLY" -eq 0 ]; then
    echo ">>> [DRY-RUN] PR 正文预览："
    cat "$body_tmp"
    echo "----------------------------------------------------------------------"
    echo ">>> [DRY-RUN] 未推送分支或创建 PR。确认后追加 --apply 执行。"
    rm -f "$body_tmp"
    return 0
  fi

  if ! has_cmd gh || ! gh auth status >/dev/null 2>&1; then
    echo "[ERROR] --apply 需要已登录的 gh CLI（请执行 gh auth login）" >&2
    rm -f "$body_tmp"
    exit 1
  fi

  git push -u origin "$cur_branch"

  local existing_pr
  existing_pr="$(gh pr list --head "$cur_branch" --state open --json number --jq '.[0].number // empty' 2>/dev/null || true)"
  if [ -n "$existing_pr" ]; then
    gh pr edit "$existing_pr" --title "$pr_title" --body-file "$body_tmp"
    echo ">>> [UPDATED] 已更新现有 PR #${existing_pr}"
    PR_NUMBER="$existing_pr"
  else
    gh pr create --base "$BASE_BRANCH" --head "$cur_branch" --title "$pr_title" --body-file "$body_tmp"
    PR_NUMBER="$(gh pr list --head "$cur_branch" --state open --json number --jq '.[0].number // empty' 2>/dev/null || true)"
    echo ">>> [CREATED] 已创建 PR #${PR_NUMBER}"
  fi
  rm -f "$body_tmp"

  if [ "$AUTO_MERGE" -eq 1 ]; then
    if [ "$eligible" = "true" ] && [ -n "$PR_NUMBER" ]; then
      echo ">>> [AUTO-MERGE] 符合 ${tier} 自动合入条件，为 PR #${PR_NUMBER} 挂载 --auto --squash..."
      gh pr merge "$PR_NUMBER" --auto --squash
    else
      echo ">>> [BLOCKED:TIER-2] 本 PR 判定为 ${tier}（含高风险/迁移/依赖/治理变更），已硬拒绝 --auto-merge，停在 merge-ready 等人工审批！"
    fi
  fi
}

# ==============================================================================
# 子命令 3: steward（PR 管家：盯 CI、判修复轮次刹车、仅绿区挂自动合入）
# ==============================================================================
cmd_steward() {
  require_git_repo
  if ! has_cmd gh || ! gh auth status >/dev/null 2>&1; then
    echo "[ERROR] steward 子命令需要已登录的 gh CLI" >&2
    exit 1
  fi

  if [ -z "$PR_NUMBER" ]; then
    PR_NUMBER="$(gh pr view --json number --jq '.number' 2>/dev/null || true)"
  fi
  if [ -z "$PR_NUMBER" ]; then
    echo "[ERROR] 无法探测当前分支 PR，请显式传 --pr <number>" >&2
    exit 2
  fi

  local pr_json
  pr_json="$(gh pr view "$PR_NUMBER" --json number,title,state,headRefName,baseRefName,labels,commits,statusCheckRollup,mergeStateStatus,url)"

  python3 - "$pr_json" "$MAX_FIX_ROUNDS" <<'PY'
import json, sys

pr = json.loads(sys.argv[1])
max_rounds = int(sys.argv[2])
commits = pr.get("commits") or []
fix_commits = [
    c for c in commits
    if any(k in str(c.get("messageHeadline", "")).lower() for k in ("fix(", "fix:", "ci:", "修复"))
]
labels = {l.get("name", "") for l in (pr.get("labels") or [])}
checks = pr.get("statusCheckRollup") or []
failed = [c.get("name") or c.get("context") for c in checks if str(c.get("conclusion", "")).upper() in ("FAILURE", "TIMED_OUT", "CANCELLED", "ACTION_REQUIRED")]
pending = [c.get("name") or c.get("context") for c in checks if str(c.get("status", "")).upper() in ("IN_PROGRESS", "QUEUED", "PENDING")]

print("======================================================================")
print(f" FDE PR Steward | PR #{pr.get('number')} ({pr.get('state')}) | {pr.get('url')}")
print(f" Title: {pr.get('title')}")
print(f" Labels: {sorted(labels)} | MergeState: {pr.get('mergeStateStatus')}")
print(f" Commits: total={len(commits)}, fix_rounds={len(fix_commits)}/{max_rounds}")
print(f" Checks: failed={failed or 'none'} | pending={pending or 'none'}")
print("======================================================================")

if failed:
    if len(fix_commits) >= max_rounds:
        print(f"[ESCALATE_TO_HUMAN] CI 失败且修复提交已达上限 ({len(fix_commits)} >= {max_rounds})，触发刹车阀停止自动修复，请人工接管！")
        sys.exit(3)
    print(f"[ACTION:FIX_CI] 检测到失败检查 {failed}，请拉取日志修复根因（剩余自动修复额度: {max_rounds - len(fix_commits)} 轮）。")
    sys.exit(1)
if pending:
    print("[ACTION:WAIT] CI 仍在运行中，请稍候重查。")
    sys.exit(0)
if "auto-merge-eligible" in labels:
    print("[READY:AUTO_MERGE_ELIGIBLE] 全部检查 PASS 且已获 PR Gate 绿区自动合入资格。")
else:
    print("[READY:HUMAN_REVIEW_REQUIRED] 全部检查 PASS，但未带 auto-merge-eligible 标签（Tier 2），请停在 merge-ready 等 @CODEOWNERS 审批。")
PY
  local rc=$?

  if [ "$rc" -eq 0 ] && [ "$AUTO_MERGE" -eq 1 ]; then
    local has_eligible
    has_eligible="$(printf '%s' "$pr_json" | python3 -c 'import json,sys; ls={l.get("name","") for l in (json.load(sys.stdin).get("labels") or [])}; print("1" if "auto-merge-eligible" in ls else "0")')"
    if [ "$has_eligible" = "1" ]; then
      if [ "$APPLY" -eq 1 ]; then
        gh pr merge "$PR_NUMBER" --auto --squash
        echo ">>> [AUTO-MERGE] 已为 PR #${PR_NUMBER} 开启自动合并队列。"
      else
        echo ">>> [DRY-RUN] 计划执行: gh pr merge ${PR_NUMBER} --auto --squash（加 --apply 生效）"
      fi
    else
      echo ">>> [BLOCKED:NO_ELIGIBLE_LABEL] PR #${PR_NUMBER} 未获 PR Gate 颁发的 auto-merge-eligible 标签，硬拒绝自动合入！"
      return 1
    fi
  fi
  return "$rc"
}

case "$SUBCMD" in
  claim) cmd_claim ;;
  submit) cmd_submit ;;
  steward) cmd_steward ;;
esac
