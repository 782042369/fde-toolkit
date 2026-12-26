#!/usr/bin/env bash
# ==============================================================================
# FDE Closed-Loop Initializer (fde-init.sh)
# ------------------------------------------------------------------------------
# 用途：一键在目标客户项目仓库按 Gear 1 / 2 / 3 渐进初始化 FDE × Poteto 闭环骨架：
#   - 极薄 AGENTS.md（≤120 行）+ scripts/verify-loop.sh
#   - .fde/ 统一状态工件总线 + .fde/local/ 幂等 .gitignore 防泄漏
#   - Gear 2+: 造红自证夹具 (.fde/guardrail-fixtures/) + test-guardrails.sh + 护栏规则
#   - Gear 3:  黄金集 Eval (.fde/evals/) + eval-runner.py + 盲法消融与阶段门禁清单
# 安全承诺：
#   - 默认不覆盖已有文件（仅 --force 允许覆盖模板文件）
#   - 绝不修改客户业务源码文件
#   - 兼容 macOS Bash 3.2+ 与 Linux
# ==============================================================================

set -u
set -o pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
TEMPLATES_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd -P)"
GUARDRAILS_SRC="${TEMPLATES_ROOT}/guardrails"
TEAM_KIT_SRC="${TEMPLATES_ROOT}/team-github-kit"

TARGET_DIR=""
GEAR="2"
CLIENT_SLUG=""
STACK="auto"
TEAM_MODE=0
WITH_CLAUDE_HOOK=0
DRY_RUN=0
FORCE=0
LAYOUT_MODE="single"

CREATED_COUNT=0
SKIPPED_COUNT=0

usage() {
  cat <<'EOF'
用法: fde-init.sh --target <client-repo-dir> [选项]

必填:
  --target <dir>         目标客户仓库根目录（不存在时可自动创建）

选项:
  --gear <1|2|3>         渐进启动挡位（默认 2）：
                           1 = 极简 PoC 闭环（AGENTS.md + verify-loop + state + outcome-spec + local）
                           2 = 标准工程闭环（+ 02-05 工件 + ast-grep/dep-cruiser + 造红夹具自证引擎）
                           3 = 全量生产飞轮（+ eval-runner.py + 黄金集样例 + 盲法消融 + 5 阶段门禁）
  --client <slug>        客户/项目标识（默认取 --target 目录名）
  --stack <type>         技术栈：auto(默认) | ts | py | python | mixed
  --team                 启用多人协作 + GitHub Actions 闭环套件（别名: --with-github）
  --with-github          --team 的兼容别名
  --with-claude-hook     额外拷贝 scripts/check-dangerous-cmd.sh（供 Claude Code PreToolUse Hook 显式挂载；默认不拷未挂载脚本）
  --dry-run              仅预览将创建的目录与文件，不写入磁盘
  --force                允许覆盖已存在的模板文件（永不修改客户业务源码）
  -h, --help             显示本帮助信息

退出码:
  0  初始化成功
  1  运行错误（如源模板缺失或写盘失败）
  2  参数错误
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --target)
      shift
      [ $# -gt 0 ] || { echo "[ERROR] --target 需要目录参数" >&2; exit 2; }
      TARGET_DIR="$1"
      ;;
    --gear)
      shift
      [ $# -gt 0 ] || { echo "[ERROR] --gear 需要 1|2|3" >&2; exit 2; }
      GEAR="$1"
      ;;
    --client)
      shift
      [ $# -gt 0 ] || { echo "[ERROR] --client 需要项目名" >&2; exit 2; }
      CLIENT_SLUG="$1"
      ;;
    --stack)
      shift
      [ $# -gt 0 ] || { echo "[ERROR] --stack 需要 auto|ts|py|python|mixed" >&2; exit 2; }
      STACK="$1"
      ;;
    --team|--with-github)
      TEAM_MODE=1
      ;;
    --with-claude-hook)
      WITH_CLAUDE_HOOK=1
      ;;
    --dry-run)
      DRY_RUN=1
      ;;
    --force)
      FORCE=1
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

if [ -z "$TARGET_DIR" ]; then
  echo "[ERROR] 必须指定 --target <client-repo-dir>" >&2
  usage >&2
  exit 2
fi

case "$GEAR" in
  1|2|3) ;;
  *)
    echo "[ERROR] --gear 仅支持 1、2 或 3，收到: $GEAR" >&2
    exit 2
    ;;
esac

case "$STACK" in
  auto|ts|py|python|mixed) ;;
  *)
    echo "[ERROR] --stack 仅支持 auto|ts|py|python|mixed，收到: $STACK" >&2
    exit 2
    ;;
esac

if [ "$STACK" = "python" ]; then
  STACK="py"
fi

if [ -z "$CLIENT_SLUG" ]; then
  CLIENT_SLUG="$(basename "${TARGET_DIR%/}")"
fi

if [ "$DRY_RUN" -eq 0 ]; then
  mkdir -p "$TARGET_DIR" || { echo "[ERROR] 无法创建目录: $TARGET_DIR" >&2; exit 1; }
  TARGET_ABS="$(cd "$TARGET_DIR" && pwd -P)"
else
  if [ -d "$TARGET_DIR" ]; then
    TARGET_ABS="$(cd "$TARGET_DIR" && pwd -P)"
  else
    TARGET_ABS="$TARGET_DIR"
  fi
fi

# 自动探测目录形态（单仓 vs 前后端分离仓）与技术栈
if [ -d "${TARGET_ABS}/frontend" ] || [ -d "${TARGET_ABS}/backend" ]; then
  LAYOUT_MODE="split"
fi

if [ "$STACK" = "auto" ]; then
  has_ts=0
  has_py=0
  if [ -f "${TARGET_ABS}/package.json" ] || [ -f "${TARGET_ABS}/frontend/package.json" ]; then
    has_ts=1
  fi
  if [ -f "${TARGET_ABS}/pyproject.toml" ] || [ -f "${TARGET_ABS}/requirements.txt" ] || [ -f "${TARGET_ABS}/setup.py" ] \
    || [ -f "${TARGET_ABS}/backend/pyproject.toml" ] || [ -f "${TARGET_ABS}/backend/requirements.txt" ]; then
    has_py=1
  fi
  if [ "$has_ts" -eq 1 ] && [ "$has_py" -eq 0 ]; then
    STACK="ts"
  elif [ "$has_py" -eq 1 ] && [ "$has_ts" -eq 0 ]; then
    STACK="py"
  else
    STACK="mixed"
  fi
fi

TODAY="$(date +%Y-%m-%d)"

ensure_dir() {
  local dir_path="$1"
  if [ "$DRY_RUN" -eq 1 ]; then
    echo "  [DRY-RUN mkdir] $dir_path"
  else
    mkdir -p "$dir_path"
  fi
}

copy_file_safe() {
  local src="$1"
  local dst="$2"
  local make_exec="${3:-0}"

  if [ ! -f "$src" ]; then
    echo "[ERROR] 缺少源模板文件: $src" >&2
    exit 1
  fi

  if [ -e "$dst" ] && [ "$FORCE" -eq 0 ]; then
    echo "  [SKIP]    ${dst}（已存在，跳过；加 --force 可覆盖）"
    SKIPPED_COUNT=$((SKIPPED_COUNT + 1))
    return 0
  fi

  if [ "$DRY_RUN" -eq 1 ]; then
    if [ -e "$dst" ]; then
      echo "  [DRY-RUN overwrite] $dst"
    else
      echo "  [DRY-RUN create]    $dst"
    fi
    CREATED_COUNT=$((CREATED_COUNT + 1))
    return 0
  fi

  mkdir -p "$(dirname "$dst")"
  cp "$src" "$dst"
  if [ "$make_exec" -eq 1 ]; then
    chmod +x "$dst"
  fi
  echo "  [WRITE]   $dst"
  CREATED_COUNT=$((CREATED_COUNT + 1))
}

write_content_safe() {
  local dst="$1"
  local content="$2"

  if [ -e "$dst" ] && [ "$FORCE" -eq 0 ]; then
    echo "  [SKIP]    ${dst}（已存在，跳过；加 --force 可覆盖）"
    SKIPPED_COUNT=$((SKIPPED_COUNT + 1))
    return 0
  fi

  if [ "$DRY_RUN" -eq 1 ]; then
    if [ -e "$dst" ]; then
      echo "  [DRY-RUN overwrite] $dst"
    else
      echo "  [DRY-RUN create]    $dst"
    fi
    CREATED_COUNT=$((CREATED_COUNT + 1))
    return 0
  fi

  mkdir -p "$(dirname "$dst")"
  printf '%s\n' "$content" > "$dst"
  echo "  [WRITE]   $dst"
  CREATED_COUNT=$((CREATED_COUNT + 1))
}

render_agents_md() {
  local src="${TEMPLATES_ROOT}/AGENTS.md.template"
  local dst="${TARGET_ABS}/AGENTS.md"
  if [ -e "$dst" ] && [ "$FORCE" -eq 0 ]; then
    echo "  [SKIP]    ${dst}（已存在，跳过；加 --force 可覆盖）"
    SKIPPED_COUNT=$((SKIPPED_COUNT + 1))
    return 0
  fi
  if [ "$DRY_RUN" -eq 1 ]; then
    echo "  [DRY-RUN create]    $dst (from AGENTS.md.template)"
    CREATED_COUNT=$((CREATED_COUNT + 1))
    return 0
  fi
  local eval_cmd="python3 .fde/evals/eval-runner.py run --cases .fde/evals/golden-cases.json"
  local red_paths="\`src/core/\`"
  local yellow_paths="\`src/acl/\`"
  local green_paths="\`src/workflows/\`, \`src/ui/\`"
  if [ "$LAYOUT_MODE" = "split" ]; then
    red_paths="\`backend/src/core/\`, \`backend/migrations/\`"
    yellow_paths="\`backend/src/acl/\`, \`backend/src/schemas/\`"
    green_paths="\`backend/src/features/\`, \`frontend/src/\`"
  fi
  sed \
    -e "s|\[CLIENT_PROJECT_NAME\]|${CLIENT_SLUG}|g" \
    -e "s|\[EVAL_COMMAND_E\.G\._pnpm_eval_OR_pytest_tests/evals\]|${eval_cmd}|g" \
    -e "s|__RED_ZONE_PATHS__|${red_paths}|g" \
    -e "s|__YELLOW_ZONE_PATHS__|${yellow_paths}|g" \
    -e "s|__GREEN_ZONE_PATHS__|${green_paths}|g" \
    "$src" > "$dst"
  echo "  [WRITE]   $dst (layout=${LAYOUT_MODE})"
  CREATED_COUNT=$((CREATED_COUNT + 1))
}

render_state_md() {
  local src="${SCRIPT_DIR}/state.md.template"
  local dst="${TARGET_ABS}/.fde/state.md"
  if [ -e "$dst" ] && [ "$FORCE" -eq 0 ]; then
    echo "  [SKIP]    ${dst}（已存在，跳过；加 --force 可覆盖）"
    SKIPPED_COUNT=$((SKIPPED_COUNT + 1))
    return 0
  fi
  local agents_lines="0"
  if [ -f "${TARGET_ABS}/AGENTS.md" ]; then
    agents_lines="$(wc -l < "${TARGET_ABS}/AGENTS.md" | tr -d ' ')"
  fi
  local mode_label="solo"
  [ "$TEAM_MODE" -eq 1 ] && mode_label="team"
  if [ "$DRY_RUN" -eq 1 ]; then
    echo "  [DRY-RUN create]    ${dst} (gear=${GEAR}, mode=${mode_label}, stack=${STACK})"
    CREATED_COUNT=$((CREATED_COUNT + 1))
    return 0
  fi
  mkdir -p "$(dirname "$dst")"
  sed \
    -e "s|__CLIENT_SLUG__|${CLIENT_SLUG}|g" \
    -e "s|__GEAR__|${GEAR}|g" \
    -e "s|__MODE__|${mode_label}|g" \
    -e "s|__STACK__|${STACK}|g" \
    -e "s|__AGENTS_LINES__|${agents_lines}|g" \
    -e "s|__DATE__|${TODAY}|g" \
    "$src" > "$dst"
  echo "  [WRITE]   $dst"
  CREATED_COUNT=$((CREATED_COUNT + 1))
}

update_gitignore_idempotent() {
  local gi="${TARGET_ABS}/.gitignore"
  local start_marker="# >>> fde-closed-loop >>>"
  local end_marker="# <<< fde-closed-loop <<<"

  if [ -f "$gi" ] && grep -Fq "$start_marker" "$gi"; then
    echo "  [SKIP]    ${gi}（已存在 fde-closed-loop 忽略区块）"
    return 0
  fi

  if [ "$DRY_RUN" -eq 1 ]; then
    echo "  [DRY-RUN append]    $gi (.fde/local/ 忽略区块)"
    return 0
  fi

  {
    [ -f "$gi" ] && echo ""
    echo "$start_marker"
    echo "# FDE 本地私有目录（严禁提交客户原始样本、个人切换卡与盲法消融临时产物）"
    echo ".fde/local/"
    echo "$end_marker"
  } >> "$gi"
  echo "  [UPDATE]  ${gi}（已幂等注入 .fde/local/ 忽略块）"
}

echo "======================================================================"
echo " FDE Closed-Loop Init | Target: ${TARGET_ABS}"
echo " Client: ${CLIENT_SLUG} | Gear: ${GEAR} | Stack: ${STACK} | Team: ${TEAM_MODE} | DryRun: ${DRY_RUN}"
echo "======================================================================"

# -------------------------- Gear 1（所有挡位基础） ------------------------------
ensure_dir "${TARGET_ABS}/.fde/local/raw-samples"
ensure_dir "${TARGET_ABS}/.fde/local/traces"
ensure_dir "${TARGET_ABS}/.fde/local/blind-runs"
ensure_dir "${TARGET_ABS}/scripts"

render_agents_md
copy_file_safe "${GUARDRAILS_SRC}/verify-loop.sh" "${TARGET_ABS}/scripts/verify-loop.sh" 1
copy_file_safe "${GUARDRAILS_SRC}/check-commit-msg.sh" "${TARGET_ABS}/scripts/check-commit-msg.sh" 1
copy_file_safe "${SCRIPT_DIR}/githooks/pre-commit" "${TARGET_ABS}/.githooks/pre-commit" 1
copy_file_safe "${SCRIPT_DIR}/githooks/commit-msg" "${TARGET_ABS}/.githooks/commit-msg" 1
render_state_md
copy_file_safe "${TEMPLATES_ROOT}/client-context-switch-card.md" "${TARGET_ABS}/.fde/local/client-context-switch-card.md" 0

# 自动激活版本化 Git Hook（若目标已是 Git 仓且未设置 core.hooksPath）
HOOKS_ACTIVATED=0
if [ "$DRY_RUN" -eq 0 ] && [ -d "${TARGET_ABS}/.git" ] && command -v git >/dev/null 2>&1; then
  cur_hooks="$(git -C "${TARGET_ABS}" config --local --get core.hooksPath 2>/dev/null || true)"
  if [ -z "$cur_hooks" ]; then
    git -C "${TARGET_ABS}" config core.hooksPath .githooks
    echo "  [GIT]     已自动设置 core.hooksPath=.githooks（激活中文 Conventional Commits 本地门禁）"
    HOOKS_ACTIVATED=1
  else
    echo "  [GIT]     保留已有 core.hooksPath=${cur_hooks}"
    [ "$cur_hooks" = ".githooks" ] && HOOKS_ACTIVATED=1
  fi
fi

OUTCOME_SPEC_BODY="# 01 目标契约（Outcome Spec）— ${CLIENT_SLUG}

## 1. 一句话业务终态（Goal, Not Process）
- [用业务结果定义终态，而非客户当前手工工序]

## 2. 五问门禁裁决表（未答清不写业务代码）
| 门禁问题 | 裁决结论 | 状态 |
| :--- | :--- | :---: |
| 1. 误判代价矩阵（假阳性 vs 假阴性 → 自动 vs HITL） | [待填写] | BLOCKER |
| 2. 人工现状基线（耗时 / 出错率 / 成本） | [待填写] | BLOCKER |
| 3. 真实脏数据样本（15–30 条生产脱敏样本是否已拿到） | [待填写] | BLOCKER |
| 4. 写操作半径（只读 vs 外部写库/幂等键/审批门禁） | [待填写] | BLOCKER |
| 5. Kill Switch 应急回退（<1 分钟切回人工方案） | [待填写] | BLOCKER |

## 3. 量化验收 KPI
| 指标名称 | 人工基线 | 上线验收门槛 | 测量方法与样本量 |
| :--- | :---: | :---: | :--- |
| [主准确率/一致率] | [待测] | [待锁定] | [黄金集 + Shadow Mode] |

## 4. 明确不做（Non-goals，≥3 条）
1. [边界红线 1]
2. [边界红线 2]
3. [边界红线 3]

## 5. 干系人确认记录
- 业务接口人：[NAME] ｜ 确认日期：[YYYY-MM-DD]"

write_content_safe "${TARGET_ABS}/.fde/01-outcome-spec.md" "$OUTCOME_SPEC_BODY"
update_gitignore_idempotent

# -------------------------- Gear 2（标准闭环与自证） ----------------------------
if [ "$GEAR" -ge 2 ]; then
  REPO_MAP_BODY="# 02 老仓考古与脏数据画像（Repo Map）— ${CLIENT_SLUG}

## 1. 实测技术栈与真实命令
- 构建命令：[实测命令与退出码]
- 测试命令：[实测命令与退出码]

## 2. 目录拓扑与核心入口
- [核心业务入口文件路径与职责]

## 3. Git 热点与历史脆弱区（高频 fix/revert Top 10）
- [运行 git log 统计结果]

## 4. 脏数据画像摘要（原始样本仅留 .fde/local/raw-samples/）
- 样本量：[N] ｜ 关键脏字段与空值/异常编码分布：[摘要]

## 5. 外部平台与合规怪癖（HOLD 清单 — 清淤严禁误删）
| 位置 | 外部约束/怪癖描述 | 核验来源 | 状态 |
| :--- | :--- | :--- | :---: |
| [path:line] | [外部接口/协议限制] | [文档/抓包] | HOLD |"

  B_RED="\`src/core/\`"
  B_YELLOW="\`src/acl/\`"
  B_GREEN="\`src/workflows/\`, \`src/prompts/\`, \`src/ui/\`"
  if [ "$LAYOUT_MODE" = "split" ]; then
    B_RED="\`backend/src/core/\`"
    B_YELLOW="\`backend/src/acl/\`, \`backend/src/schemas/\`"
    B_GREEN="\`backend/src/features/\`, \`backend/src/prompts/\`, \`frontend/src/\`"
  fi

  BOUNDARY_BODY="# 03 红/黄/绿三区与 ACL 边界契约 — ${CLIENT_SLUG}

## 1. 红/黄/绿三区物理目录映射表（布局：${LAYOUT_MODE}）
| 分区 | 物理目录 | 允许导入 | 严禁导入 |
| :--- | :--- | :--- | :--- |
| 红区（Core） | ${B_RED} | shared / contracts | 黄区 ACL、绿区应用层 |
| 黄区（ACL） | ${B_YELLOW} | 红区 contracts / shared | 绿区应用层 |
| 绿区（App） | ${B_GREEN} | 红区公开入口、黄区 ACL | 底层 DB/ORM/legacy 客户端、红区内部实现 |

## 2. 黄区 ACL 与强类型 Schema 契约
- [指向 Zod / Pydantic 边界 Schema 文件路径]

## 3. 显式禁止清单
- 禁止绿区跨层直连 DB；禁止空 catch 吞异常；禁止硬编码密钥/生产端点；禁止无超时网络调用。

## 4. 配套静态门禁索引
- \`guardrails/ast-grep-rules.yml\`
- \`guardrails/dependency-cruiser.cjs\`（TS/mixed 项目）
- \`.fde/guardrail-fixtures/test-guardrails.sh\`"

  BASELINES_BODY="# 04 客观基线与重构消融台账（Baselines）— ${CLIENT_SLUG}

## 1. 冻结基准表（无基线严禁启动 10x 重构）
| 指标 | 实测基线值 | 复现命令 | Commit SHA | 环境说明 |
| :--- | :---: | :--- | :---: | :--- |
| [P95 延迟 / Token / LOC] | [待测] | [基准命令] | [SHA] | [冷热状态] |

## 2. 10x 重构与消融实验记录
| 日期 | 唯一放大轴 | 锁定硬不变量 | Before → After | 7 问核查结论 | 裁决（GO/RESET） |
| :--- | :--- | :--- | :---: | :--- | :---: |"

  write_content_safe "${TARGET_ABS}/.fde/02-repo-map.md" "$REPO_MAP_BODY"
  write_content_safe "${TARGET_ABS}/.fde/03-boundary-contract.md" "$BOUNDARY_BODY"
  write_content_safe "${TARGET_ABS}/.fde/04-baselines.md" "$BASELINES_BODY"
  copy_file_safe "${SCRIPT_DIR}/incidents-and-lessons.md.template" "${TARGET_ABS}/.fde/05-incidents-and-lessons.md" 0

  copy_file_safe "${GUARDRAILS_SRC}/ast-grep-rules.yml" "${TARGET_ABS}/guardrails/ast-grep-rules.yml" 0
  if [ "$STACK" = "ts" ] || [ "$STACK" = "mixed" ]; then
    copy_file_safe "${GUARDRAILS_SRC}/dependency-cruiser.cjs" "${TARGET_ABS}/guardrails/dependency-cruiser.cjs" 0
  fi

  # 造红自证夹具与双入口脚本
  copy_file_safe "${SCRIPT_DIR}/guardrail-fixtures/manifest.json" "${TARGET_ABS}/.fde/guardrail-fixtures/manifest.json" 0
  for f in "${SCRIPT_DIR}/guardrail-fixtures/bad/"*; do
    [ -f "$f" ] && copy_file_safe "$f" "${TARGET_ABS}/.fde/guardrail-fixtures/bad/$(basename "$f")" 0
  done
  for f in "${SCRIPT_DIR}/guardrail-fixtures/good/"*; do
    [ -f "$f" ] && copy_file_safe "$f" "${TARGET_ABS}/.fde/guardrail-fixtures/good/$(basename "$f")" 0
  done
  copy_file_safe "${SCRIPT_DIR}/test-guardrails.sh" "${TARGET_ABS}/.fde/guardrail-fixtures/test-guardrails.sh" 1
  copy_file_safe "${SCRIPT_DIR}/test-guardrails.sh" "${TARGET_ABS}/scripts/test-guardrails.sh" 1

  # v2.5 轻量化增强：防篡改特性账本、破坏性命令守卫、棕地 Delta Spec / 排障卡目录与 .worktreeinclude
  if [ -e "${TARGET_ABS}/.fde/feature-list.json" ] && [ "$FORCE" -eq 0 ]; then
    echo "  [SKIP]    ${TARGET_ABS}/.fde/feature-list.json（已存在，跳过；加 --force 可覆盖）"
    SKIPPED_COUNT=$((SKIPPED_COUNT + 1))
  elif [ "$DRY_RUN" -eq 1 ]; then
    echo "  [DRY-RUN create]    ${TARGET_ABS}/.fde/feature-list.json"
    CREATED_COUNT=$((CREATED_COUNT + 1))
  else
    mkdir -p "${TARGET_ABS}/.fde"
    sed -e "s|__CLIENT_SLUG__|${CLIENT_SLUG}|g" "${SCRIPT_DIR}/feature-list.json.template" > "${TARGET_ABS}/.fde/feature-list.json"
    echo "  [WRITE]   ${TARGET_ABS}/.fde/feature-list.json"
    CREATED_COUNT=$((CREATED_COUNT + 1))
  fi
  copy_file_safe "${SCRIPT_DIR}/check-feature-list.py" "${TARGET_ABS}/scripts/check-feature-list.py" 1
  copy_file_safe "${GUARDRAILS_SRC}/smoke-runtime.sh" "${TARGET_ABS}/scripts/smoke-runtime.sh" 1
  if [ "$WITH_CLAUDE_HOOK" -eq 1 ]; then
    copy_file_safe "${GUARDRAILS_SRC}/check-dangerous-cmd.sh" "${TARGET_ABS}/scripts/check-dangerous-cmd.sh" 1
  fi
  copy_file_safe "${SCRIPT_DIR}/worktreeinclude.template" "${TARGET_ABS}/.worktreeinclude" 0
  ensure_dir "${TARGET_ABS}/.fde/changes"
  ensure_dir "${TARGET_ABS}/.fde/solutions"
  write_content_safe "${TARGET_ABS}/.fde/changes/.gitkeep" ""
  write_content_safe "${TARGET_ABS}/.fde/solutions/.gitkeep" ""
fi

# -------------------------- Gear 3（全量生产飞轮） ------------------------------
if [ "$GEAR" -ge 3 ]; then
  copy_file_safe "${SCRIPT_DIR}/eval-runner.py" "${TARGET_ABS}/.fde/evals/eval-runner.py" 1
  copy_file_safe "${SCRIPT_DIR}/eval-runner.py" "${TARGET_ABS}/scripts/eval-runner.py" 1
  copy_file_safe "${SCRIPT_DIR}/sample-golden-cases.json" "${TARGET_ABS}/.fde/evals/golden-cases.json" 0
  copy_file_safe "${SCRIPT_DIR}/sample-ablation-input.json" "${TARGET_ABS}/.fde/evals/sample-ablation-input.json" 0
  copy_file_safe "${GUARDRAILS_SRC}/ablation-eval-template.md" "${TARGET_ABS}/guardrails/ablation-eval-template.md" 0
  copy_file_safe "${GUARDRAILS_SRC}/fde-stage-gates-checklist.md" "${TARGET_ABS}/guardrails/fde-stage-gates-checklist.md" 0
fi

# -------------------------- Team 模式（多人协作 + GitHub Actions） --------------
if [ "$TEAM_MODE" -eq 1 ]; then
  copy_file_safe "${TEAM_KIT_SRC}/.github/workflows/fde-pr-gate.yml" "${TARGET_ABS}/.github/workflows/fde-pr-gate.yml" 0
  copy_file_safe "${TEAM_KIT_SRC}/.github/workflows/fde-main-state-sync.yml" "${TARGET_ABS}/.github/workflows/fde-main-state-sync.yml" 0
  copy_file_safe "${TEAM_KIT_SRC}/.github/workflows/fde-weekly-hygiene.yml" "${TARGET_ABS}/.github/workflows/fde-weekly-hygiene.yml" 0
  copy_file_safe "${TEAM_KIT_SRC}/.github/CODEOWNERS" "${TARGET_ABS}/.github/CODEOWNERS" 0
  copy_file_safe "${TEAM_KIT_SRC}/.github/pull_request_template.md" "${TARGET_ABS}/.github/pull_request_template.md" 0
  copy_file_safe "${TEAM_KIT_SRC}/.github/ISSUE_TEMPLATE/bug-to-guardrail.md" "${TARGET_ABS}/.github/ISSUE_TEMPLATE/bug-to-guardrail.md" 0
  copy_file_safe "${TEAM_KIT_SRC}/REVIEW.md.template" "${TARGET_ABS}/REVIEW.md" 0
  copy_file_safe "${TEAM_KIT_SRC}/fde-auto-pr.sh" "${TARGET_ABS}/scripts/fde-auto-pr.sh" 1
  copy_file_safe "${TEAM_KIT_SRC}/setup-branch-protection.sh" "${TARGET_ABS}/scripts/setup-branch-protection.sh" 1
fi

echo "----------------------------------------------------------------------"
echo "完成统计: 写入/计划=${CREATED_COUNT}  跳过=${SKIPPED_COUNT}"
if [ "$DRY_RUN" -eq 0 ]; then
  step_num=1
  echo "下一步建议："
  if [ "$HOOKS_ACTIVATED" -eq 0 ]; then
    echo "  ${step_num}. 在目标仓执行 git init -b main && git config core.hooksPath .githooks（激活中文提交规范 Hook）"
    step_num=$((step_num + 1))
  fi
  echo "  ${step_num}. cd \"${TARGET_ABS}\" && ./scripts/verify-loop.sh"
  step_num=$((step_num + 1))
  if [ "$GEAR" -ge 2 ]; then
    echo "  ${step_num}. ./scripts/test-guardrails.sh --inject-bug"
    step_num=$((step_num + 1))
  fi
  if [ "$GEAR" -ge 3 ]; then
    echo "  ${step_num}. python3 .fde/evals/eval-runner.py run --cases .fde/evals/golden-cases.json"
    step_num=$((step_num + 1))
  fi
  if [ "$TEAM_MODE" -eq 1 ]; then
    echo "  ${step_num}. 编辑 .github/CODEOWNERS 替换 @your-org/... 并预览分支保护："
    echo "     ./scripts/setup-branch-protection.sh --repo <owner/repo> --dry-run"
  fi
fi
echo "======================================================================"
exit 0
