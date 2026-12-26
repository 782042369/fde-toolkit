#!/usr/bin/env bash
# FDE v3.0 轻装项目初始化脚本（只落盘最小核心骨架，不塞重型框架）
# 兼容 macOS (Bash 3.2+) 与 Linux。
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
EXTRAS_DIR="$(cd -- "${SCRIPT_DIR}/../extras" && pwd -P)"

TARGET=""
PROJECT_NAME=""
WITH_UI=0
WITH_TEAM=0
DRY_RUN=0
FORCE=0

usage() {
  cat <<'EOF'
用法: ./fde-init-lite.sh --target <项目目录> [选项]

选项:
  --target <dir>    目标项目仓库路径（必填）
  --name <name>     写入 AGENTS.md 的项目名（默认取目标目录名）
  --with-ui         额外落盘 DESIGN.md 模板
  --with-team       额外从 extras/team-github/ 落盘 REVIEW.md、CODEOWNERS、PR 模板与精简 CI
  --dry-run         仅预览将创建的文件，不写入磁盘
  --force           覆盖已存在的同名模板文件
  -h, --help        显示帮助
EOF
}

die() {
  echo "[ERROR] $*" >&2
  exit 1
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --target) [ "$#" -ge 2 ] || die "--target 需要路径"; TARGET="$2"; shift 2 ;;
    --name) [ "$#" -ge 2 ] || die "--name 需要名称"; PROJECT_NAME="$2"; shift 2 ;;
    --with-ui) WITH_UI=1; shift ;;
    --with-team) WITH_TEAM=1; shift ;;
    --dry-run) DRY_RUN=1; shift ;;
    --force) FORCE=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) die "未知参数: $1" ;;
  esac
done

[ -n "$TARGET" ] || { usage >&2; die "必须指定 --target"; }
[ -d "$TARGET" ] || die "目标目录不存在: $TARGET"
TARGET="$(cd -- "$TARGET" && pwd -P)"
[ -n "$PROJECT_NAME" ] || PROJECT_NAME="$(basename -- "$TARGET")"

copy_file() {
  local src="$1"
  local rel="$2"
  local make_exec="${3:-0}"
  local dest="${TARGET}/${rel}"

  [ -f "$src" ] || die "缺少源模板: $src"
  if [ -e "$dest" ] && [ "$FORCE" -eq 0 ]; then
    echo "[SKIP]    $rel (已存在，覆盖请加 --force)"
    return 0
  fi
  if [ "$DRY_RUN" -eq 1 ]; then
    echo "[DRY-RUN] WRITE $rel"
    return 0
  fi
  mkdir -p "$(dirname -- "$dest")"
  cp "$src" "$dest"
  [ "$make_exec" -eq 1 ] && chmod +x "$dest"
  echo "[WRITE]   $rel"
}

write_agents_md() {
  local dest="${TARGET}/AGENTS.md"
  if [ -e "$dest" ] && [ "$FORCE" -eq 0 ]; then
    echo "[SKIP]    AGENTS.md (已存在，覆盖请加 --force)"
    return 0
  fi
  if [ "$DRY_RUN" -eq 1 ]; then
    echo "[DRY-RUN] WRITE AGENTS.md (project=${PROJECT_NAME})"
    return 0
  fi
  python3 - "$SCRIPT_DIR/AGENTS.md.template" "$dest" "$PROJECT_NAME" <<'PY'
import pathlib, sys
src, dst, name = sys.argv[1], sys.argv[2], sys.argv[3]
text = pathlib.Path(src).read_text(encoding="utf-8").replace("[PROJECT_NAME]", name)
pathlib.Path(dst).write_text(text, encoding="utf-8")
PY
  echo "[WRITE]   AGENTS.md"
}

ensure_gitignore() {
  local gi="${TARGET}/.gitignore"
  if [ -f "$gi" ] && grep -Fxq ".fde/local/" "$gi"; then
    echo "[SKIP]    .gitignore (已包含 .fde/local/)"
    return 0
  fi
  if [ "$DRY_RUN" -eq 1 ]; then
    echo "[DRY-RUN] APPEND .fde/local/ -> .gitignore"
    return 0
  fi
  if [ -f "$gi" ] && [ -s "$gi" ] && [ -n "$(tail -c 1 "$gi")" ]; then
    printf '\n' >> "$gi"
  fi
  printf '.fde/local/\n' >> "$gi"
  echo "[UPDATE]  .gitignore (+ .fde/local/)"
}

echo "=== FDE v3.0 轻装初始化: $TARGET (name=$PROJECT_NAME) ==="

write_agents_md
copy_file "$SCRIPT_DIR/acceptance.md.template" ".fde/acceptance.md" 0
if [ "$DRY_RUN" -eq 1 ]; then
  echo "[DRY-RUN] MKDIR .fde/local/"
else
  mkdir -p "$TARGET/.fde/local"
  [ -f "$TARGET/.fde/local/.gitkeep" ] || touch "$TARGET/.fde/local/.gitkeep"
fi
copy_file "$SCRIPT_DIR/check.sh.template" "scripts/check.sh" 1
copy_file "$SCRIPT_DIR/smoke-runtime.sh" "scripts/smoke-runtime.sh" 1
copy_file "$SCRIPT_DIR/check-commit-msg.sh" "scripts/check-commit-msg.sh" 1
copy_file "$SCRIPT_DIR/githooks/pre-commit" ".githooks/pre-commit" 1
copy_file "$SCRIPT_DIR/githooks/commit-msg" ".githooks/commit-msg" 1
ensure_gitignore

if [ "$WITH_UI" -eq 1 ]; then
  copy_file "$SCRIPT_DIR/DESIGN.md.template" "DESIGN.md" 0
fi

if [ "$WITH_TEAM" -eq 1 ]; then
  TEAM_DIR="$EXTRAS_DIR/team-github"
  copy_file "$TEAM_DIR/REVIEW.md.template" "REVIEW.md" 0
  copy_file "$TEAM_DIR/CODEOWNERS" ".github/CODEOWNERS" 0
  copy_file "$TEAM_DIR/pull_request_template.md" ".github/pull_request_template.md" 0
  copy_file "$TEAM_DIR/pr-check.yml" ".github/workflows/pr-check.yml" 0
fi

echo "------------------------------------------------------------"
if [ "$DRY_RUN" -eq 1 ]; then
  echo "预览完成（未写入文件）。去掉 --dry-run 执行正式初始化。"
else
  echo "下一步："
  echo "  1) cd \"$TARGET\" && git config core.hooksPath .githooks"
  echo "  2) 按实际技术栈编辑 AGENTS.md 和 scripts/check.sh（多人仓请替换 .github/CODEOWNERS 账号）"
fi
