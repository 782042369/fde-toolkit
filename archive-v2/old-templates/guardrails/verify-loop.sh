#!/usr/bin/env bash
# ==============================================================================
# FDE One-Command Verify Loop (v2.7 — Monorepo/Split-Stack + Anti-Bloat + Auto-State)
# ------------------------------------------------------------------------------
# 用途：作为客户项目仓库的唯一本地/CI 验证闭环入口，自动探测并执行：
#   1. Git Diff 卫生与敏感凭据/裸豁免检查（自动排除 guardrail-fixtures 违规样本）
#   2. 仓库硬规范检查（强制 pnpm 禁误提交 npm/yarn 锁文件、变更源码 ≤1000 行告警）
#   3. 中文 Conventional Commits 检查（scripts/check-commit-msg.sh）
#   4. 防篡改特性账本检查（自动以 merge-base main 为防多 Commit 篡改基线）
#   5. AGENTS.md ≤120 行 & .fde/ 防膨胀本地预警（passing>10 / >15KB / changes>3）
#   6. Node/TS（同时支持根目录与 frontend/ 子目录：typecheck、lint、depcruise、test）
#   7. Python（同时支持根目录与 backend/ 子目录：ruff、pyright/mypy、import-linter、pytest）
#   8. ast-grep 跨语言扫描（优先 ast-grep 规避 Ubuntu /usr/bin/sg 撞名）
#   9. 门禁造红自证 test-guardrails.sh、可选死代码、可选运行态冒烟与离线 Eval
#  10. 可选 --update-state 自动从 feature-list.json 与 incidents 派生同步 .fde/state.md
# 特性：
#   - 100% 向后兼容 v1/v2.0/v2.5 参数，兼容 macOS Bash 3.2+ 与 Linux Bash 4/5
# ==============================================================================

set -u
set -o pipefail

# ----------------------------- 默认参数 ---------------------------------------
CI_MODE=0
STRICT_GIT=0
SKIP_TESTS=0
RUN_EVAL=0
RUN_GUARDRAIL_SELFTEST=0
RUN_DEAD_CODE=0
RUN_RUNTIME_SMOKE=0
UPDATE_STATE=0
ROOT_DIR="${VERIFY_ROOT_DIR:-$(pwd)}"
AST_GREP_RULES="${AST_GREP_RULES:-}"
DEP_CRUISER_CFG="${DEP_CRUISER_CFG:-}"
EVAL_CMD="${FDE_EVAL_CMD:-}"
AGENTS_MAX_LINES="${FDE_AGENTS_MAX_LINES:-120}"
MAX_SOURCE_LINES="${FDE_MAX_SOURCE_LINES:-1000}"

# 结果记录数组（兼容 bash 3.2）
STEP_NAMES=()
STEP_STATUSES=()
STEP_DURATIONS=()
STEP_NOTES=()

PASS_COUNT=0
FAIL_COUNT=0
WARN_COUNT=0
SKIP_COUNT=0

# ----------------------------- 帮助与参数解析 ----------------------------------
usage() {
  cat <<'EOF'
用法: verify-loop.sh [选项]

选项:
  --root <dir>                   指定待检查仓库根目录（默认当前目录）
  --ci                           CI 严格模式（AGENTS.md >120 行拦截、自动跑门禁自证、缺 ast-grep 报错）
  --strict-git                   若工作区存在未提交改动则失败
  --skip-tests                   跳过单测，仅跑静态门禁（快速自查模式）
  --with-guardrail-self-test     执行 test-guardrails.sh 造红自证（坏必红 + 好必绿）
  --with-eval                    执行黄金集离线评测（支持 FDE_EVAL_CMD 或自动发现 .fde/evals/）
  --with-dead-code               执行确定性死代码扫描（检测到 knip / vulture 时运行，缺失则 SKIP）
  --with-runtime-smoke           执行运行态冒烟探针（scripts/smoke-runtime.sh，缺配置则 SKIP）
  --update-state                 自动同步验证状态、真实特性进度与未关闭错题至 .fde/state.md
  --ast-rules <file>             显式指定 ast-grep 规则文件路径
  --dep-config <file>            显式指定 dependency-cruiser 配置文件路径
  -h, --help                     显示本帮助信息

环境变量:
  FDE_EVAL_CMD                   自定义离线评测命令（优先级最高）
  FDE_EVAL_TARGET_CMD            配合自动发现的 eval-runner.py 传入 --cmd
  FDE_EVAL_PREDICTIONS           配合自动发现的 eval-runner.py 传入 --predictions
  FDE_AGENTS_MAX_LINES           AGENTS.md 行数红线（默认 120）
  FDE_MAX_SOURCE_LINES           单源码文件行数红线预警阈值（默认 1000）
  FDE_ALLOW_NPM_LOCK             设为 1 时放行 package-lock.json / yarn.lock
  FDE_FEATURE_BASE               显式覆盖 feature-list.json 防篡改 Git 基线
  AST_GREP_RULES                 自定义 ast-grep 规则 YAML 路径
  DEP_CRUISER_CFG                自定义 dependency-cruiser 配置文件路径
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --root)
      shift
      [ $# -gt 0 ] || { echo "[ERROR] --root 需要目录参数" >&2; exit 2; }
      ROOT_DIR="$1"
      ;;
    --ci)
      CI_MODE=1
      ;;
    --strict-git)
      STRICT_GIT=1
      ;;
    --skip-tests)
      SKIP_TESTS=1
      ;;
    --with-guardrail-self-test)
      RUN_GUARDRAIL_SELFTEST=1
      ;;
    --with-eval)
      RUN_EVAL=1
      ;;
    --with-dead-code)
      RUN_DEAD_CODE=1
      ;;
    --with-runtime-smoke)
      RUN_RUNTIME_SMOKE=1
      ;;
    --update-state)
      UPDATE_STATE=1
      ;;
    --ast-rules)
      shift
      [ $# -gt 0 ] || { echo "[ERROR] --ast-rules 需要文件路径" >&2; exit 2; }
      AST_GREP_RULES="$1"
      ;;
    --dep-config)
      shift
      [ $# -gt 0 ] || { echo "[ERROR] --dep-config 需要文件路径" >&2; exit 2; }
      DEP_CRUISER_CFG="$1"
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

if [ ! -d "$ROOT_DIR" ]; then
  echo "[ERROR] 目标根目录不存在: $ROOT_DIR" >&2
  exit 2
fi

cd "$ROOT_DIR" || exit 2
ROOT_DIR="$(pwd -P)"

# ----------------------------- 工具函数 ---------------------------------------
now_sec() {
  date +%s
}

record_step() {
  local name="$1"
  local status="$2"
  local duration="$3"
  local note="$4"

  STEP_NAMES+=("$name")
  STEP_STATUSES+=("$status")
  STEP_DURATIONS+=("${duration}s")
  STEP_NOTES+=("$note")

  case "$status" in
    PASS) PASS_COUNT=$((PASS_COUNT + 1)) ;;
    FAIL) FAIL_COUNT=$((FAIL_COUNT + 1)) ;;
    WARN) WARN_COUNT=$((WARN_COUNT + 1)) ;;
    SKIP) SKIP_COUNT=$((SKIP_COUNT + 1)) ;;
  esac
}

run_step() {
  local name="$1"
  local cmd="$2"
  local start_ts end_ts elapsed rc

  echo ""
  echo ">>> [RUN] $name"
  echo "    cmd: $cmd"
  start_ts="$(now_sec)"
  bash -c "$cmd"
  rc=$?
  end_ts="$(now_sec)"
  elapsed=$((end_ts - start_ts))

  if [ "$rc" -eq 0 ]; then
    echo "<<< [PASS] $name (${elapsed}s)"
    record_step "$name" "PASS" "$elapsed" "exit=0"
  else
    echo "<<< [FAIL] $name (${elapsed}s, exit=$rc)"
    record_step "$name" "FAIL" "$elapsed" "exit=$rc"
  fi
}

skip_step() {
  local name="$1"
  local reason="$2"
  echo ">>> [SKIP] $name — $reason"
  record_step "$name" "SKIP" "0" "$reason"
}

has_cmd() {
  command -v "$1" >/dev/null 2>&1
}

detect_node_dir() {
  if [ -f "package.json" ]; then
    echo "."
  elif [ -f "frontend/package.json" ]; then
    echo "frontend"
  elif [ -f "web/package.json" ]; then
    echo "web"
  else
    echo ""
  fi
}

detect_py_dir() {
  if [ -f "pyproject.toml" ] || [ -f "requirements.txt" ] || [ -f "setup.py" ]; then
    echo "."
  elif [ -f "backend/pyproject.toml" ] || [ -f "backend/requirements.txt" ] || [ -f "backend/setup.py" ]; then
    echo "backend"
  else
    echo ""
  fi
}

detect_node_pm() {
  local dir="${1:-.}"
  if [ -f "${dir}/pnpm-lock.yaml" ] && has_cmd pnpm; then
    echo "pnpm"
  elif has_cmd pnpm && [ "${FDE_ALLOW_NPM_LOCK:-0}" != "1" ] && [ ! -f "${dir}/yarn.lock" ] && [ ! -f "${dir}/package-lock.json" ]; then
    echo "pnpm"
  elif [ -f "${dir}/yarn.lock" ] && has_cmd yarn; then
    echo "yarn"
  elif [ -f "${dir}/bun.lockb" ] || [ -f "${dir}/bun.lock" ]; then
    if has_cmd bun; then echo "bun"; else echo "npm"; fi
  else
    echo "npm"
  fi
}

has_pkg_script() {
  local script_name="$1"
  local pkg_file="${2:-package.json}"
  if [ ! -f "$pkg_file" ]; then
    return 1
  fi
  if has_cmd node; then
    node -e "const fs=require('fs'); const p=JSON.parse(fs.readFileSync(process.argv[1],'utf8')); process.exit(p.scripts && p.scripts[process.argv[2]] ? 0 : 1)" "$pkg_file" "$script_name" >/dev/null 2>&1
    return $?
  fi
  grep -q "\"${script_name}\"[[:space:]]*:" "$pkg_file"
}

resolve_py_tool() {
  local tool="$1"
  local py_dir="${2:-.}"
  if [ -x "${ROOT_DIR}/.venv/bin/${tool}" ]; then
    echo "${ROOT_DIR}/.venv/bin/${tool}"
    return 0
  fi
  if [ "$py_dir" != "." ] && [ -x "${ROOT_DIR}/${py_dir}/.venv/bin/${tool}" ]; then
    echo "${ROOT_DIR}/${py_dir}/.venv/bin/${tool}"
    return 0
  fi
  if has_cmd uv && ( [ -f "${py_dir}/uv.lock" ] || [ -f "uv.lock" ] ); then
    if ( cd "$py_dir" && uv run --no-sync sh -c 'command -v "$1" >/dev/null 2>&1' _ "$tool" >/dev/null 2>&1 ); then
      echo "uv run --no-sync ${tool}"
      return 0
    fi
  fi
  if has_cmd "$tool"; then
    echo "$tool"
    return 0
  fi
  return 1
}

resolve_feature_base_ref() {
  if [ -n "${FDE_FEATURE_BASE:-}" ]; then
    echo "${FDE_FEATURE_BASE}"
    return 0
  fi
  if ! has_cmd git || ! git rev-parse --verify HEAD >/dev/null 2>&1; then
    echo ""
    return 0
  fi
  local cur_branch
  cur_branch="$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo "")"
  if [ "$cur_branch" != "main" ] && [ "$cur_branch" != "master" ]; then
    local cand mb
    for cand in "origin/main" "main" "origin/master" "master"; do
      if git rev-parse --verify "$cand" >/dev/null 2>&1; then
        mb="$(git merge-base HEAD "$cand" 2>/dev/null || true)"
        if [ -n "$mb" ]; then
          echo "$mb"
          return 0
        fi
      fi
    done
  fi
  echo "HEAD"
}

# ----------------------------- 1. Git Diff 卫生检查 ----------------------------
check_git_hygiene() {
  local start_ts end_ts elapsed
  start_ts="$(now_sec)"

  if ! has_cmd git || ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    skip_step "git-diff-hygiene" "非 Git 仓库或未安装 git"
    return
  fi

  local problems=()
  local conflict_hits secret_hits tracked_env

  if ! git diff --check >/dev/null 2>&1; then
    problems+=("工作区存在合并冲突标记或尾随空白错误(git diff --check)")
  fi
  if ! git diff --cached --check >/dev/null 2>&1; then
    problems+=("暂存区存在合并冲突标记或尾随空白错误(git diff --cached --check)")
  fi

  tracked_env="$(git ls-files | grep -E '(^|/)\.env($|\.(local|prod|production)$)|\.pem$|\.key$|id_rsa' || true)"
  if [ -n "$tracked_env" ]; then
    problems+=("检测到敏感文件被 Git 跟踪: $(echo "$tracked_env" | tr '\n' ' ')")
  fi

  secret_hits="$(
    { git diff -U0 -- . ':(glob,exclude)**/verify-loop.sh' ':(exclude)scripts/verify-loop.sh' ':(glob,exclude)**/ast-grep-rules.yml' ':(glob,exclude)**/guardrail-fixtures/**' ':(glob,exclude)**/test-guardrails.sh'; \
      git diff --cached -U0 -- . ':(glob,exclude)**/verify-loop.sh' ':(exclude)scripts/verify-loop.sh' ':(glob,exclude)**/ast-grep-rules.yml' ':(glob,exclude)**/guardrail-fixtures/**' ':(glob,exclude)**/test-guardrails.sh'; } \
      | grep -E '^\+' \
      | grep -Ev '^\+\+\+' \
      | grep -E '(sk-[A-Za-z0-9]{20,}|ghp_[A-Za-z0-9]{30,}|AKIA[0-9A-Z]{16}|-----BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY-----)' || true
  )"
  if [ -n "$secret_hits" ]; then
    problems+=("Diff 新增行中检测到疑似明文密钥或私钥前缀")
  fi

  # 仅扫描真实源码文件扩展名，排除 Markdown 文档、脚本自身与造红夹具，杜绝假阳性
  conflict_hits="$(
    { git diff -U0 -- \
        ':(glob)**/*.ts' ':(glob)**/*.tsx' ':(glob)**/*.js' ':(glob)**/*.jsx' \
        ':(glob)**/*.mjs' ':(glob)**/*.cjs' ':(glob)**/*.py' ':(glob)**/*.go' \
        ':(glob)**/*.rs' ':(glob)**/*.java' ':(glob)**/*.kt' ':(glob)**/*.vue' ':(glob)**/*.svelte' \
        ':(glob,exclude)**/guardrail-fixtures/**'; \
      git diff --cached -U0 -- \
        ':(glob)**/*.ts' ':(glob)**/*.tsx' ':(glob)**/*.js' ':(glob)**/*.jsx' \
        ':(glob)**/*.mjs' ':(glob)**/*.cjs' ':(glob)**/*.py' ':(glob)**/*.go' \
        ':(glob)**/*.rs' ':(glob)**/*.java' ':(glob)**/*.kt' ':(glob)**/*.vue' ':(glob)**/*.svelte' \
        ':(glob,exclude)**/guardrail-fixtures/**'; } \
      | grep -E '^\+' \
      | grep -Ev '^\+\+\+' \
      | grep -E '(eslint-disable|@ts-ignore|@ts-nocheck|# *noqa|# *type: *ignore)' \
      | grep -Ev '(expires:|UNTIL:|20[0-9]{2}-[0-9]{2}-[0-9]{2})' || true
  )"
  if [ -n "$conflict_hits" ]; then
    problems+=("新增 Lint/Type 豁免注释缺少过期日期(YYYY-MM-DD)")
  fi

  if [ "$STRICT_GIT" -eq 1 ] && [ -n "$(git status --porcelain)" ]; then
    problems+=("--strict-git 启用但工作区存在未提交改动")
  fi

  end_ts="$(now_sec)"
  elapsed=$((end_ts - start_ts))

  if [ "${#problems[@]}" -eq 0 ]; then
    echo ">>> [PASS] git-diff-hygiene (${elapsed}s)"
    record_step "git-diff-hygiene" "PASS" "$elapsed" "clean"
  else
    echo ">>> [FAIL] git-diff-hygiene (${elapsed}s)"
    local p
    for p in "${problems[@]}"; do
      echo "    - $p"
    done
    record_step "git-diff-hygiene" "FAIL" "$elapsed" "${problems[0]}"
  fi
}

# ----------------------------- 1.2 仓库硬规范检查（pnpm 锁 + 单文件 ≤1000 行） -
check_repo_standards() {
  local problems=()
  local warns=()

  # 1. 前端强制 pnpm（检测误生成的 package-lock.json / yarn.lock）
  if [ "${FDE_ALLOW_NPM_LOCK:-0}" != "1" ]; then
    local lock_file
    for lock_file in "package-lock.json" "yarn.lock" "frontend/package-lock.json" "frontend/yarn.lock" "web/package-lock.json" "web/yarn.lock"; do
      if [ -f "$lock_file" ]; then
        problems+=("检测到禁止的包锁文件 ${lock_file}（前端统一使用 pnpm 与 pnpm-lock.yaml）")
      fi
    done
  fi

  # 2. 检查变更中的源码文件是否超过 MAX_SOURCE_LINES（默认 1000 行）
  if has_cmd git && git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    local changed_src f lc
    changed_src="$(
      { git diff --name-only 2>/dev/null || true; git diff --cached --name-only 2>/dev/null || true; } \
        | sort -u \
        | grep -E '\.(ts|tsx|js|jsx|py|go|rs|java|kt|vue|svelte)$' \
        | grep -Ev '(^|/)guardrail-fixtures/' || true
    )"
    if [ -n "$changed_src" ]; then
      while IFS= read -r f; do
        [ -f "$f" ] || continue
        lc="$(wc -l < "$f" | tr -d ' ')"
        if [ "$lc" -gt "$MAX_SOURCE_LINES" ]; then
          warns+=("${f} 为 ${lc} 行（超过单文件 ${MAX_SOURCE_LINES} 行红线，建议拆模块）")
        fi
      done <<< "$changed_src"
    fi
  fi

  if [ "${#problems[@]}" -gt 0 ]; then
    echo ">>> [FAIL] repo-standards"
    local p
    for p in "${problems[@]}"; do
      echo "    - $p"
    done
    record_step "repo-standards" "FAIL" "0" "${problems[0]}"
  elif [ "${#warns[@]}" -gt 0 ]; then
    echo ">>> [WARN] repo-standards"
    local w
    for w in "${warns[@]}"; do
      echo "    - $w"
    done
    record_step "repo-standards" "WARN" "0" "${warns[0]}"
  else
    echo ">>> [PASS] repo-standards (pnpm-lock & file-size <=${MAX_SOURCE_LINES})"
    record_step "repo-standards" "PASS" "0" "clean"
  fi
}

# ----------------------------- 1.5 中文 Conventional Commits 检查 --------------
check_commit_convention() {
  if ! has_cmd git || ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    skip_step "commit-convention" "非 Git 仓库或未安装 git"
    return
  fi

  if ! git rev-parse --verify HEAD >/dev/null 2>&1; then
    skip_step "commit-convention" "no commits yet"
    return
  fi

  local checker=""
  for cand in "scripts/check-commit-msg.sh" "guardrails/check-commit-msg.sh"; do
    if [ -f "$cand" ]; then
      checker="$cand"
      break
    fi
  done

  if [ -z "$checker" ]; then
    skip_step "commit-convention" "未检测到 scripts/check-commit-msg.sh"
    return
  fi

  if [ -n "${FDE_COMMIT_RANGE:-}" ]; then
    run_step "commit-convention" "bash \"${checker}\" --range \"${FDE_COMMIT_RANGE}\""
  else
    run_step "commit-convention" "bash \"${checker}\" --head"
  fi
}

# ----------------------------- 1.6 防篡改特性账本检查 --------------------------
check_feature_list_integrity() {
  if [ ! -f ".fde/feature-list.json" ]; then
    skip_step "feature-list-integrity" "未检测到 .fde/feature-list.json"
    return
  fi

  local checker=""
  for cand in "scripts/check-feature-list.py" ".fde/check-feature-list.py"; do
    if [ -f "$cand" ]; then
      checker="$cand"
      break
    fi
  done

  if [ -z "$checker" ] || ! has_cmd python3; then
    skip_step "feature-list-integrity" "未检测到 scripts/check-feature-list.py 或 python3"
    return
  fi

  local extra_args=""
  local base_ref
  base_ref="$(resolve_feature_base_ref)"
  if [ "${FDE_ALLOW_SPEC_EDIT:-0}" = "1" ]; then
    extra_args=" --allow-spec-edit"
  elif [ -n "$base_ref" ] && has_cmd git && git rev-parse --verify "$base_ref" >/dev/null 2>&1; then
    extra_args=" --base \"${base_ref}\""
  fi

  run_step "feature-list-integrity" "python3 \"${checker}\" --file .fde/feature-list.json${extra_args}"
}

# ----------------------------- 1.65 .fde/ 防膨胀本地预警 -----------------------
check_fde_bloat() {
  if [ ! -d ".fde" ] || ! has_cmd python3; then
    return
  fi

  local out
  out="$(python3 - <<'PY'
import json, pathlib

alerts = []
fl = pathlib.Path(".fde/feature-list.json")
if fl.is_file():
    sz_kb = round(fl.stat().st_size / 1024.0, 1)
    try:
        doc = json.loads(fl.read_text(encoding="utf-8"))
        passing = sum(1 for f in (doc.get("features") or []) if isinstance(f, dict) and f.get("status") == "passing")
    except Exception:
        passing = 0
    if passing > 10:
        alerts.append(f"feature-list passing={passing}(>10)")
    if sz_kb > 15.0:
        alerts.append(f"feature-list={sz_kb}KB(>15KB)")

ch = pathlib.Path(".fde/changes")
if ch.is_dir():
    cdirs = [d for d in ch.iterdir() if d.is_dir() and not d.name.startswith(".") and d.name != "archive"]
    if len(cdirs) > 3:
        alerts.append(f"changes={len(cdirs)} dirs(>3)")

print("; ".join(alerts))
PY
)"
  if [ -n "$out" ]; then
    echo ">>> [WARN] fde-bloat-budget — ${out}（建议冷归档：python3 scripts/check-feature-list.py --archive --dry-run）"
    record_step "fde-bloat-budget" "WARN" "0" "${out}"
  else
    echo ">>> [PASS] fde-bloat-budget (passing<=10, <=15KB, changes<=3)"
    record_step "fde-bloat-budget" "PASS" "0" "compact"
  fi
}

# ----------------------------- 1.7 可选确定性死代码检查 ------------------------
check_dead_code() {
  if [ "$RUN_DEAD_CODE" -eq 0 ]; then
    return
  fi

  local ran_any=0
  local node_dir py_dir
  node_dir="$(detect_node_dir)"
  if [ -n "$node_dir" ]; then
    local cd_n=""
    [ "$node_dir" != "." ] && cd_n="cd \"${node_dir}\" && "
    if [ -x "${node_dir}/node_modules/.bin/knip" ]; then
      run_step "dead-code:knip" "${cd_n}./node_modules/.bin/knip"
      ran_any=1
    elif has_cmd knip; then
      run_step "dead-code:knip" "${cd_n}knip"
      ran_any=1
    fi
  fi

  py_dir="$(detect_py_dir)"
  if [ -n "$py_dir" ]; then
    local vulture_cmd=""
    if vulture_cmd="$(resolve_py_tool vulture "$py_dir")"; then
      local cd_p="" py_target="src"
      [ "$py_dir" != "." ] && cd_p="cd \"${py_dir}\" && "
      [ -d "${py_dir}/src" ] || py_target="."
      run_step "dead-code:vulture" "${cd_p}${vulture_cmd} \"${py_target}\" --min-confidence 80"
      ran_any=1
    fi
  fi

  if [ "$ran_any" -eq 0 ]; then
    skip_step "dead-code" "已启用 --with-dead-code 但未安装 knip 或 vulture"
  fi
}

# ----------------------------- 2. AGENTS.md ≤120 行检查 ------------------------
check_agents_md_lines() {
  if [ ! -f "AGENTS.md" ]; then
    skip_step "agents-md-budget" "根目录未检测到 AGENTS.md"
    return
  fi

  local line_count
  line_count="$(wc -l < "AGENTS.md" | tr -d ' ')"

  if [ "$line_count" -le "$AGENTS_MAX_LINES" ]; then
    echo ">>> [PASS] agents-md-budget (${line_count}/${AGENTS_MAX_LINES} lines)"
    record_step "agents-md-budget" "PASS" "0" "${line_count}/${AGENTS_MAX_LINES} lines"
  elif [ "$CI_MODE" -eq 1 ]; then
    echo ">>> [FAIL] agents-md-budget — AGENTS.md 为 ${line_count} 行（超出红线 ${AGENTS_MAX_LINES} 行），请运行 fde-context-hygiene 清淤！"
    record_step "agents-md-budget" "FAIL" "0" "${line_count} > ${AGENTS_MAX_LINES} lines (CI block)"
  else
    echo ">>> [WARN] agents-md-budget — AGENTS.md 为 ${line_count} 行（超出建议红线 ${AGENTS_MAX_LINES} 行），建议运行 fde-context-hygiene 精简"
    record_step "agents-md-budget" "WARN" "0" "${line_count} > ${AGENTS_MAX_LINES} lines (local warn)"
  fi
}

# ----------------------------- 3. Node / TS 探测与门禁 -------------------------
check_node_stack() {
  local node_dir
  node_dir="$(detect_node_dir)"

  if [ -z "$node_dir" ]; then
    skip_step "node-stack" "未检测到 package.json 或 frontend/package.json"
    return
  fi

  local pkg_file="${node_dir}/package.json"
  if [ ! -d "${node_dir}/node_modules" ]; then
    skip_step "node-stack" "检测到 ${pkg_file} 但未安装 node_modules（请运行 pnpm install）"
    return
  fi

  local pm cd_prefix=""
  pm="$(detect_node_pm "$node_dir")"
  [ "$node_dir" != "." ] && cd_prefix="cd \"${node_dir}\" && "

  if has_pkg_script "typecheck" "$pkg_file"; then
    run_step "node:typecheck" "${cd_prefix}${pm} run typecheck"
  elif [ -f "${node_dir}/tsconfig.json" ] && [ -x "${node_dir}/node_modules/.bin/tsc" ]; then
    run_step "node:tsc-noEmit" "${cd_prefix}./node_modules/.bin/tsc --noEmit"
  else
    skip_step "node:typecheck" "未检测到 typecheck 脚本或本地 tsc"
  fi

  if has_pkg_script "lint" "$pkg_file"; then
    run_step "node:lint" "${cd_prefix}${pm} run lint"
  elif [ -x "${node_dir}/node_modules/.bin/eslint" ]; then
    run_step "node:eslint" "${cd_prefix}./node_modules/.bin/eslint ."
  else
    skip_step "node:lint" "未检测到 lint 脚本或本地 eslint"
  fi

  local dc_cfg="$DEP_CRUISER_CFG"
  if [ -z "$dc_cfg" ]; then
    for candidate in ".dependency-cruiser.cjs" ".dependency-cruiser.js" "dependency-cruiser.cjs" "guardrails/dependency-cruiser.cjs"; do
      if [ -f "$candidate" ]; then
        dc_cfg="$candidate"
        break
      fi
    done
  fi

  if [ -n "$dc_cfg" ] && [ -f "$dc_cfg" ]; then
    local dc_bin=""
    if [ -x "./node_modules/.bin/depcruise" ]; then
      dc_bin="./node_modules/.bin/depcruise"
    elif [ -x "${node_dir}/node_modules/.bin/depcruise" ]; then
      dc_bin="${node_dir}/node_modules/.bin/depcruise"
    fi
    if [ -n "$dc_bin" ]; then
      local dc_target="${node_dir}/src"
      [ -d "$dc_target" ] || dc_target="${node_dir}"
      run_step "node:depcruise" "\"$dc_bin\" --config \"$dc_cfg\" \"$dc_target\""
    elif has_pkg_script "arch:check" "$pkg_file"; then
      run_step "node:arch-check" "${cd_prefix}${pm} run arch:check"
    else
      skip_step "node:depcruise" "发现 $dc_cfg 但未安装 dependency-cruiser"
    fi
  else
    skip_step "node:depcruise" "未检测到 dependency-cruiser 配置"
  fi

  if [ "$SKIP_TESTS" -eq 1 ]; then
    skip_step "node:test" "已指定 --skip-tests"
  elif has_pkg_script "test" "$pkg_file"; then
    if [ "$CI_MODE" -eq 1 ]; then
      run_step "node:test" "${cd_prefix}CI=true ${pm} test"
    else
      run_step "node:test" "${cd_prefix}${pm} test"
    fi
  else
    skip_step "node:test" "${pkg_file} 未定义 test 脚本"
  fi
}

# ----------------------------- 4. Python 探测与门禁 ----------------------------
check_python_stack() {
  local py_dir
  py_dir="$(detect_py_dir)"

  if [ -z "$py_dir" ]; then
    skip_step "python-stack" "未检测到 Python 项目标识文件（根目录或 backend/）"
    return
  fi

  local cd_prefix=""
  [ "$py_dir" != "." ] && cd_prefix="cd \"${py_dir}\" && "

  local tool_cmd=""

  if tool_cmd="$(resolve_py_tool ruff "$py_dir")"; then
    run_step "python:ruff" "${cd_prefix}${tool_cmd} check ."
  else
    skip_step "python:ruff" "未安装 ruff（.venv / uv / PATH 均未检测到）"
  fi

  local has_py_env=0
  if [ -d "${ROOT_DIR}/.venv" ] || [ -d "${ROOT_DIR}/${py_dir}/.venv" ] || [ -n "${VIRTUAL_ENV:-}" ] || [ -f "${py_dir}/uv.lock" ] || [ -f "uv.lock" ]; then
    has_py_env=1
  fi

  if tool_cmd="$(resolve_py_tool pyright "$py_dir")"; then
    if [ "$has_py_env" -eq 0 ] && [ "$tool_cmd" = "pyright" ]; then
      skip_step "python:typecheck" "检测到全局 pyright 但缺少本地 .venv（Docker 后端请在容器内执行）"
    else
      run_step "python:pyright" "${cd_prefix}${tool_cmd}"
    fi
  elif tool_cmd="$(resolve_py_tool mypy "$py_dir")"; then
    if [ "$has_py_env" -eq 0 ] && [ "$tool_cmd" = "mypy" ]; then
      skip_step "python:typecheck" "检测到全局 mypy 但缺少本地 .venv（Docker 后端请在容器内执行）"
    else
      run_step "python:mypy" "${cd_prefix}${tool_cmd} ."
    fi
  else
    skip_step "python:typecheck" "未安装 pyright 或 mypy"
  fi

  if [ -f "${py_dir}/.importlinter" ] || ( [ -f "${py_dir}/pyproject.toml" ] && grep -q '\[tool\.importlinter\]' "${py_dir}/pyproject.toml" ); then
    if tool_cmd="$(resolve_py_tool lint-imports "$py_dir")"; then
      run_step "python:import-linter" "${cd_prefix}${tool_cmd}"
    else
      skip_step "python:import-linter" "发现配置但未安装 import-linter"
    fi
  fi

  if [ "$SKIP_TESTS" -eq 1 ]; then
    skip_step "python:pytest" "已指定 --skip-tests"
  elif tool_cmd="$(resolve_py_tool pytest "$py_dir")"; then
    run_step "python:pytest" "${cd_prefix}${tool_cmd} -q"
  else
    skip_step "python:pytest" "未安装 pytest"
  fi
}

# ----------------------------- 5. ast-grep 跨语言扫描 --------------------------
check_ast_grep() {
  local sg_bin=""
  # 优先 ast-grep，规避 Ubuntu /usr/bin/sg (shadow-utils) 撞名坑
  if has_cmd ast-grep; then
    sg_bin="ast-grep"
  elif has_cmd sg && sg --version 2>&1 | grep -qi "ast-grep"; then
    sg_bin="sg"
  fi

  local rules_file="$AST_GREP_RULES"
  if [ -z "$rules_file" ]; then
    for candidate in "ast-grep-rules.yml" "guardrails/ast-grep-rules.yml" ".ast-grep/rules.yml" "sgconfig.yml"; do
      if [ -f "$candidate" ]; then
        rules_file="$candidate"
        break
      fi
    done
  fi

  if [ -z "$rules_file" ]; then
    skip_step "ast-grep" "未检测到 ast-grep 规则文件或 sgconfig.yml"
    return
  fi

  if [ -z "$sg_bin" ]; then
    if [ "$CI_MODE" -eq 1 ]; then
      echo ">>> [FAIL] ast-grep — CI 模式下检测到 $rules_file 但未安装 ast-grep"
      record_step "ast-grep" "FAIL" "0" "missing ast-grep binary in CI"
    else
      skip_step "ast-grep" "检测到 $rules_file 但本机未安装 ast-grep（brew install ast-grep）"
    fi
    return
  fi

  if [ "$(basename "$rules_file")" = "sgconfig.yml" ]; then
    run_step "ast-grep:scan" "$sg_bin scan --config \"$rules_file\""
  else
    run_step "ast-grep:rules" "$sg_bin scan --rule \"$rules_file\" ."
  fi
}

# ----------------------------- 6. 门禁造红自证 ---------------------------------
check_guardrail_self_test() {
  local tester=""
  for cand in ".fde/guardrail-fixtures/test-guardrails.sh" "scripts/test-guardrails.sh" "guardrails/test-guardrails.sh"; do
    if [ -f "$cand" ]; then
      tester="$cand"
      break
    fi
  done

  if [ "$RUN_GUARDRAIL_SELFTEST" -eq 0 ] && [ "$CI_MODE" -eq 0 ]; then
    skip_step "guardrail-self-test" "未启用 --with-guardrail-self-test"
    return
  fi

  if [ -z "$tester" ]; then
    if [ "$RUN_GUARDRAIL_SELFTEST" -eq 1 ]; then
      echo ">>> [FAIL] guardrail-self-test — 已指定 --with-guardrail-self-test 但未找到 test-guardrails.sh"
      record_step "guardrail-self-test" "FAIL" "0" "test-guardrails.sh missing"
    else
      skip_step "guardrail-self-test" "未检测到 test-guardrails.sh"
    fi
    return
  fi

  local extra_args=""
  [ -n "$AST_GREP_RULES" ] && extra_args=" --rules \"$AST_GREP_RULES\""
  run_step "guardrail-self-test" "bash \"$tester\" --root \"$PWD\"${extra_args}"
}

# ----------------------------- 6.5 可选运行态冒烟探针 --------------------------
check_runtime_smoke() {
  if [ "$RUN_RUNTIME_SMOKE" -eq 0 ]; then
    return
  fi
  if [ -f "scripts/smoke-runtime.sh" ]; then
    run_step "runtime-smoke" "bash scripts/smoke-runtime.sh"
  else
    skip_step "runtime-smoke" "已启用 --with-runtime-smoke 但未找到 scripts/smoke-runtime.sh"
  fi
}

# ----------------------------- 7. 离线 Eval 回归门禁 ---------------------------
check_eval_gate() {
  if [ "$RUN_EVAL" -eq 0 ]; then
    skip_step "eval-gate" "未启用 --with-eval（修改 Prompt/Workflow 时建议开启）"
    return
  fi

  if [ -n "$EVAL_CMD" ]; then
    run_step "eval-gate" "$EVAL_CMD"
    return
  fi

  local node_dir
  node_dir="$(detect_node_dir)"
  if [ -n "$node_dir" ] && has_pkg_script "eval" "${node_dir}/package.json"; then
    local pm cd_prefix=""
    pm="$(detect_node_pm "$node_dir")"
    [ "$node_dir" != "." ] && cd_prefix="cd \"${node_dir}\" && "
    run_step "eval-gate" "${cd_prefix}${pm} run eval"
    return
  fi

  # 自动发现 .fde/evals/eval-runner.py + .fde/evals/golden-cases.json
  local runner=""
  for cand in ".fde/evals/eval-runner.py" "scripts/eval-runner.py"; do
    if [ -f "$cand" ]; then
      runner="$cand"
      break
    fi
  done

  if [ -n "$runner" ] && [ -f ".fde/evals/golden-cases.json" ] && has_cmd python3; then
    local cmd="python3 \"$runner\" run --cases .fde/evals/golden-cases.json"
    if [ -n "${FDE_EVAL_TARGET_CMD:-}" ]; then
      cmd="${cmd} --cmd \"${FDE_EVAL_TARGET_CMD}\""
    elif [ -n "${FDE_EVAL_PREDICTIONS:-}" ]; then
      cmd="${cmd} --predictions \"${FDE_EVAL_PREDICTIONS}\""
    fi
    if [ -f ".fde/evals/baseline-report.json" ]; then
      cmd="${cmd} --baseline .fde/evals/baseline-report.json"
    fi
    run_step "eval-gate" "$cmd"
    return
  fi

  echo ">>> [FAIL] eval-gate — 已开启 --with-eval 但未设置 FDE_EVAL_CMD 且未发现 .fde/evals/golden-cases.json"
  record_step "eval-gate" "FAIL" "0" "no eval suite configured"
}

# ----------------------------- 8. 自动派生回写 .fde/state.md -------------------
update_fde_state() {
  local overall_status="$1"
  if [ "$UPDATE_STATE" -eq 0 ]; then
    return 0
  fi
  if [ ! -f ".fde/state.md" ]; then
    echo ">>> [SKIP] update-state — 未找到 .fde/state.md"
    return 0
  fi
  if ! has_cmd python3; then
    echo ">>> [WARN] update-state — 缺少 python3，跳过回写 .fde/state.md"
    return 0
  fi

  local sha="untracked"
  local patch_id="clean"
  if has_cmd git && git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    sha="$(git rev-parse --short HEAD 2>/dev/null || echo 'no-commit')"
    local diff_out
    diff_out="$(git diff HEAD 2>/dev/null || git diff 2>/dev/null || true)"
    if [ -n "$diff_out" ]; then
      patch_id="$(printf '%s\n' "$diff_out" | git patch-id --stable 2>/dev/null | awk '{print substr($1,1,12)}')"
      [ -n "$patch_id" ] || patch_id="dirty"
    fi
  fi

  local agents_lines="0"
  if [ -f "AGENTS.md" ]; then
    agents_lines="$(wc -l < "AGENTS.md" | tr -d ' ')"
  fi

  local today
  today="$(date +%Y-%m-%d)"

  python3 - ".fde/state.md" "$sha" "$patch_id" "$overall_status" "$agents_lines" "$today" <<'PYEOF'
import json
import re
import sys
from pathlib import Path

VALID_SKILLS = {
    "fde-pstack-router",
    "fde-reverse-interview",
    "fde-repo-archaeology",
    "fde-boundary-architect",
    "fde-delusional-refactor",
    "fde-prose-to-lint",
    "fde-context-hygiene",
    "fde-adversarial-verify",
    "fde-feedback-flywheel",
    "none",
}

state_path = Path(sys.argv[1])
sha, patch_id, status, agents_lines, today = sys.argv[2:7]
text = state_path.read_text(encoding="utf-8")

# 1. 自动统计未关闭 incidents
open_incidents = 0
inc_path = Path(".fde/05-incidents-and-lessons.md")
if inc_path.is_file():
    for ln in inc_path.read_text(encoding="utf-8").splitlines():
        if ln.startswith("| INC-") and any(tok in ln for tok in ("| open ", "| `open` ", "| fixture_ready ", "| `fixture_ready` ")):
            open_incidents += 1

# 2. 自动从 feature-list.json 派生真实进度与活跃特性（杜绝手写正文僵死漂移）
fl_summary = ""
derived_gate = ""
derived_skill = ""
fl_path = Path(".fde/feature-list.json")
if fl_path.is_file():
    try:
        doc = json.loads(fl_path.read_text(encoding="utf-8"))
        feats = [f for f in (doc.get("features") or []) if isinstance(f, dict)]
        passing = [f for f in feats if f.get("status") == "passing"]
        in_prog = [f for f in feats if f.get("status") == "in_progress"]
        todos = [f for f in feats if f.get("status") == "todo"]
        blocked = [f for f in feats if f.get("status") == "blocked"]
        active_ids = [str(f.get("id")) for f in (in_prog + todos)[:3]]
        fl_summary = (
            f"活跃特性 passing={len(passing)}/{len(feats)}｜in_progress={len(in_prog)}｜"
            f"todo={len(todos)}｜blocked={len(blocked)}"
            + (f"｜队列: {', '.join(active_ids)}" if active_ids else "｜全部活跃项已 passing")
        )
        if in_prog:
            derived_gate = str(in_prog[0].get("id"))
            derived_skill = "fde-adversarial-verify"
        elif todos:
            derived_gate = str(todos[0].get("id"))
            derived_skill = "fde-pstack-router"
        elif feats:
            derived_gate = "MERGE-READY"
            derived_skill = "none"
    except Exception:
        pass

def set_fm_field(fm: str, key: str, value: str, quoted: bool = True) -> str:
    formatted = f'"{value}"' if quoted else str(value)
    pattern = re.compile(rf"(?m)^{re.escape(key)}:\s*.*$")
    if pattern.search(fm):
        return pattern.sub(f"{key}: {formatted}", fm, count=1)
    return fm.rstrip("\n") + f"\n{key}: {formatted}\n"

def get_fm_field(fm: str, key: str) -> str:
    m_k = re.search(rf'(?m)^{re.escape(key)}:\s*"?([^"\n]+)"?\s*$', fm)
    return m_k.group(1).strip() if m_k else ""

m = re.match(r"^---\n(.*?)\n---\n(.*)$", text, flags=re.DOTALL)
if m:
    fm, body = m.group(1), m.group(2)
    fm = set_fm_field(fm, "last_verified_sha", sha, True)
    fm = set_fm_field(fm, "last_verified_patch_id", patch_id, True)
    fm = set_fm_field(fm, "last_verified_status", status, True)
    fm = set_fm_field(fm, "agents_md_lines", agents_lines, False)
    fm = set_fm_field(fm, "open_incidents", str(open_incidents), False)
    fm = set_fm_field(fm, "updated_at", today, True)
    if derived_gate:
        fm = set_fm_field(fm, "active_gate", derived_gate, True)
    cur_skill = get_fm_field(fm, "next_recommended_skill")
    if cur_skill not in VALID_SKILLS:
        fm = set_fm_field(fm, "next_recommended_skill", derived_skill or "fde-pstack-router", True)
    elif derived_skill and cur_skill in ("none", "fde-reverse-interview") and derived_gate not in ("", "Gate-1"):
        fm = set_fm_field(fm, "next_recommended_skill", derived_skill, True)
else:
    fm = ""
    body = text

# 3. 更新正文里的机器派生进度行（不破坏手写活跃阻塞）
if fl_summary:
    auto_line = f"- **自动派生进度（来自 `feature-list.json`）**：{fl_summary}"
    if re.search(r"(?m)^- \*\*自动派生进度（来自 `feature-list\.json`）\*\*：.*$", body):
        body = re.sub(r"(?m)^- \*\*自动派生进度（来自 `feature-list\.json`）\*\*：.*$", auto_line, body, count=1)
    elif "## 当前目标与活跃阻塞" in body:
        body = body.replace("## 当前目标与活跃阻塞\n", f"## 当前目标与活跃阻塞\n{auto_line}\n", 1)

# 4. 更新最近闭环流水（仅保留最近 5 条）
new_row = f"| {today} | Loop 1 | `verify-loop.sh` (patch:{patch_id}) | {status} | {sha} |"
lines = body.splitlines()
out_lines = []
idx = 0
updated_table = False
while idx < len(lines):
    line = lines[idx]
    out_lines.append(line)
    if line.strip().startswith("| :---") and not updated_table:
        data_rows = []
        j = idx + 1
        while j < len(lines) and lines[j].strip().startswith("|"):
            data_rows.append(lines[j])
            j += 1
        merged = [new_row] + data_rows
        out_lines.extend(merged[:5])
        idx = j
        updated_table = True
        continue
    idx += 1

final_text = f"---\n{fm.strip()}\n---\n" + "\n".join(out_lines).lstrip("\n") + "\n"
state_path.write_text(final_text, encoding="utf-8")
print(
    f">>> [STATE] 已回写 .fde/state.md "
    f"(sha={sha}, patch_id={patch_id}, status={status}, agents_lines={agents_lines}, open_incidents={open_incidents})"
)
PYEOF
}

# ----------------------------- 主流程执行 -------------------------------------
TOTAL_START="$(now_sec)"
echo "======================================================================"
echo " FDE Verify Loop v2.7 | Root: $ROOT_DIR | CI=$CI_MODE"
echo "======================================================================"

check_git_hygiene
check_repo_standards
check_commit_convention
check_feature_list_integrity
check_fde_bloat
check_agents_md_lines
check_node_stack
check_python_stack
check_ast_grep
check_dead_code
check_guardrail_self_test
check_runtime_smoke
check_eval_gate

TOTAL_END="$(now_sec)"
TOTAL_ELAPSED=$((TOTAL_END - TOTAL_START))

# ----------------------------- 结构化汇总输出 ----------------------------------
echo ""
echo "======================================================================"
echo " VERIFY LOOP SUMMARY (Total: ${TOTAL_ELAPSED}s)"
echo "======================================================================"
printf "%-24s | %-6s | %-6s | %s\n" "CHECK" "STATUS" "TIME" "DETAIL"
printf "%-24s-+-%-6s-+-%-6s-+-%s\n" "------------------------" "------" "------" "--------------------------"

i=0
while [ "$i" -lt "${#STEP_NAMES[@]}" ]; do
  printf "%-24s | %-6s | %-6s | %s\n" \
    "${STEP_NAMES[$i]}" \
    "${STEP_STATUSES[$i]}" \
    "${STEP_DURATIONS[$i]}" \
    "${STEP_NOTES[$i]}"
  i=$((i + 1))
done

echo "----------------------------------------------------------------------"
echo "RESULT: PASS=${PASS_COUNT}  FAIL=${FAIL_COUNT}  WARN=${WARN_COUNT}  SKIP=${SKIP_COUNT}"
echo "======================================================================"

if [ "$FAIL_COUNT" -gt 0 ]; then
  update_fde_state "FAIL"
  echo "[OVERALL: FAIL] 请按上述报错修复根因后重跑 ./scripts/verify-loop.sh"
  exit 1
fi

update_fde_state "PASS"
echo "[OVERALL: PASS] 所有已启用确定性门禁均已通过"
exit 0
