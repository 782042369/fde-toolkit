#!/usr/bin/env bash
set -euo pipefail

# FDE Agent Skills (v3.0) 跨宿主安全安装脚本
# 兼容 macOS (Bash 3.2+) 与 Linux，支持中文路径与空格路径，默认不静默覆盖已有同名目录。

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"

ALL_SKILLS=(
  "fde-kickoff"
  "fde-verify"
  "fde-shift-left"
  "fde-ui-craft"
)

LEGACY_SKILLS=(
  "fde-pstack-router"
  "fde-reverse-interview"
  "fde-repo-archaeology"
  "fde-boundary-architect"
  "fde-delusional-refactor"
  "fde-prose-to-lint"
  "fde-context-hygiene"
  "fde-adversarial-verify"
  "fde-feedback-flywheel"
)

TARGET=""
CUSTOM_PATH=""
MODE="symlink"
DRY_RUN=0
FORCE=0
PRUNE_LEGACY=0
SELECTED_SKILLS_RAW=""
LIST_ONLY=0

print_usage() {
  cat <<'EOF'
用法:
  ./install-skills.sh --target <宿主|path> [选项]

说明:
  将本目录中的 4 个通用 FDE Agent Skills (v3.0) 安全安装到目标宿主目录。
  默认采用防误覆盖策略：目标位置若已存在同名目录/文件/软链接，将跳过并提示，
  只有显式传入 --force 时才允许覆盖。

必选参数:
  --target <type>       目标宿主类型（必填，除非使用 --list 或 -h）：
                          antigravity  -> ~/.agents/skills
                          claude       -> ~/.claude/skills
                          cursor       -> ./.cursor/skills（当前工作目录项目级）
                          codex        -> ~/.codex/skills
                          path         -> 自定义目录（须配合 --path <目录>）

可选参数:
  --path <dir>          当 --target path 时指定目标安装目录（支持相对路径或 ~ 开头）
  --mode <mode>         安装方式：symlink（默认，推荐，便于跟随仓库同步更新）
                                  或 copy（独立拷贝，适合脱机/隔离项目）
  --skills <a,b,...>    仅安装指定的 Skill（逗号分隔，默认安装全部 4 个）
  --prune-legacy        安全清理目标目录中已退役的旧版 fde-* 软链接（搭配 --force 才会删实体目录）
  --dry-run             仅预览安装/跳过/覆盖/清理动作，不对文件系统做任何修改
  --force               允许覆盖目标目录中已存在的同名 Skill 目录或软链接
  --list                列出本套件包含的全部 Skill 名称与简介后退出
  -h, --help            显示此中文帮助信息

常用示例:
  # 1. 预览安装到 Antigravity（~/.agents/skills）并清理旧版软链接
  ./install-skills.sh --target antigravity --prune-legacy --dry-run

  # 2. 软链接安装到 Claude Code（~/.claude/skills）
  ./install-skills.sh --target claude --mode symlink --prune-legacy

  # 3. 独立拷贝到当前项目的 Cursor 技能目录（./.cursor/skills）
  ./install-skills.sh --target cursor --mode copy

  # 4. 安装到 Codex（~/.codex/skills），覆盖旧版本并清理旧软链
  ./install-skills.sh --target codex --force --prune-legacy

  # 5. 安装到自定义目录（如 Cursor 全局目录或项目内 .agents/skills）
  ./install-skills.sh --target path --path ~/.cursor/skills --mode symlink --prune-legacy

  # 6. 仅安装开工与验收两个高频技能
  ./install-skills.sh --target antigravity --skills fde-kickoff,fde-verify
EOF
}

die() {
  printf '[ERROR] %s\n' "$*" >&2
  exit 1
}

expand_tilde() {
  local p="$1"
  case "$p" in
    "~") printf '%s\n' "$HOME" ;;
    "~/"*) printf '%s/%s\n' "$HOME" "${p#~/}" ;;
    *) printf '%s\n' "$p" ;;
  esac
}

is_known_skill() {
  local needle="$1"
  local s
  for s in "${ALL_SKILLS[@]}"; do
    if [ "$s" = "$needle" ]; then
      return 0
    fi
  done
  return 1
}

validate_skill_source() {
  local skill_name="$1"
  local skill_dir="${SCRIPT_DIR}/${skill_name}"
  local skill_file="${skill_dir}/SKILL.md"

  [ -d "$skill_dir" ] || die "缺少源目录：${skill_dir}"
  [ -f "$skill_file" ] || die "缺少 SKILL.md：${skill_file}"

  local first_line
  first_line="$(head -n 1 "$skill_file" || true)"
  [ "$first_line" = "---" ] || die "YAML frontmatter 非法（首行非 ---）：${skill_file}"

  local fm
  fm="$(awk 'NR==1 && $0=="---" {in_fm=1; next} in_fm && $0=="---" {exit} in_fm {print}' "$skill_file")"
  printf '%s\n' "$fm" | grep -Eq "^name:[[:space:]]*['\"]?${skill_name}['\"]?[[:space:]]*$" \
    || die "frontmatter 中的 name 与目录名不匹配：${skill_file}"
  printf '%s\n' "$fm" | grep -Eq "^description:[[:space:]]*.+$" \
    || die "frontmatter 缺少 description 字段：${skill_file}"
}

list_skills() {
  printf '本套件包含 %d 个通用 FDE Agent Skills（源目录：%s）：\n\n' "${#ALL_SKILLS[@]}" "$SCRIPT_DIR"
  local s desc
  for s in "${ALL_SKILLS[@]}"; do
    validate_skill_source "$s"
    desc="$(awk 'NR==1 && $0=="---" {in_fm=1; next} in_fm && $0=="---" {exit} in_fm && /^description:/ {sub(/^description:[[:space:]]*/, ""); gsub(/^"|"$|^'\''|'\''$/, ""); print; exit}' "${SCRIPT_DIR}/${s}/SKILL.md")"
    printf '  - %-25s %s\n' "$s" "$desc"
  done
}

# 参数解析
while [ "$#" -gt 0 ]; do
  case "$1" in
    --target)
      [ "$#" -ge 2 ] || die "--target 需要一个参数"
      TARGET="$2"
      shift 2
      ;;
    --target=*)
      TARGET="${1#--target=}"
      shift
      ;;
    --path)
      [ "$#" -ge 2 ] || die "--path 需要一个目录参数"
      CUSTOM_PATH="$2"
      shift 2
      ;;
    --path=*)
      CUSTOM_PATH="${1#--path=}"
      shift
      ;;
    --mode)
      [ "$#" -ge 2 ] || die "--mode 需要参数（symlink 或 copy）"
      MODE="$2"
      shift 2
      ;;
    --mode=*)
      MODE="${1#--mode=}"
      shift
      ;;
    --skills)
      [ "$#" -ge 2 ] || die "--skills 需要逗号分隔的技能名"
      SELECTED_SKILLS_RAW="$2"
      shift 2
      ;;
    --skills=*)
      SELECTED_SKILLS_RAW="${1#--skills=}"
      shift
      ;;
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    --force)
      FORCE=1
      shift
      ;;
    --prune-legacy)
      PRUNE_LEGACY=1
      shift
      ;;
    --list)
      LIST_ONLY=1
      shift
      ;;
    -h|--help)
      print_usage
      exit 0
      ;;
    *)
      die "未知参数：$1（运行 ./install-skills.sh --help 查看用法）"
      ;;
  esac
done

if [ "$LIST_ONLY" -eq 1 ]; then
  list_skills
  exit 0
fi

if [ -z "$TARGET" ]; then
  print_usage >&2
  printf '\n' >&2
  die "必须指定 --target（可选：antigravity | claude | cursor | codex | path）"
fi

case "$MODE" in
  symlink|copy) ;;
  *) die "--mode 仅支持 symlink 或 copy，当前传入：${MODE}" ;;
esac

# 解析目标根目录
DEST_ROOT=""
case "$TARGET" in
  antigravity)
    DEST_ROOT="${HOME}/.agents/skills"
    ;;
  claude)
    DEST_ROOT="${HOME}/.claude/skills"
    ;;
  cursor)
    DEST_ROOT="$(pwd -P)/.cursor/skills"
    ;;
  codex)
    DEST_ROOT="${HOME}/.codex/skills"
    ;;
  path)
    [ -n "$CUSTOM_PATH" ] || die "当 --target path 时，必须同时传入 --path <目标目录>"
    DEST_ROOT="$(expand_tilde "$CUSTOM_PATH")"
    ;;
  *)
    die "不支持的 --target 值：${TARGET}（合法值：antigravity | claude | cursor | codex | path）"
    ;;
esac

# 解析待安装技能列表
INSTALL_LIST=()
if [ -z "$SELECTED_SKILLS_RAW" ]; then
  INSTALL_LIST=("${ALL_SKILLS[@]}")
else
  IFS=',' read -r -a raw_items <<< "$SELECTED_SKILLS_RAW"
  for item in "${raw_items[@]}"; do
    # 去除首尾空白
    trimmed="$(printf '%s' "$item" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"
    [ -n "$trimmed" ] || continue
    is_known_skill "$trimmed" || die "未知技能名：${trimmed}（运行 --list 查看全部合法技能名）"
    INSTALL_LIST+=("$trimmed")
  done
  [ "${#INSTALL_LIST[@]}" -gt 0 ] || die "--skills 未解析到任何有效技能名"
fi

# 预先校验全部待安装源 Skill 的完整性
for skill in "${INSTALL_LIST[@]}"; do
  validate_skill_source "$skill"
done

printf '============================================================\n'
printf 'FDE Agent Skills (v3.0) 安装程序\n'
printf '============================================================\n'
printf '源目录   : %s\n' "$SCRIPT_DIR"
printf '目标宿主 : %s\n' "$TARGET"
printf '目标路径 : %s\n' "$DEST_ROOT"
printf '安装模式 : %s\n' "$MODE"
printf '演练模式 : %s\n' "$([ "$DRY_RUN" -eq 1 ] && printf '开启 (--dry-run，不修改磁盘)' || printf '关闭（实际写入）')"
printf '强制覆盖 : %s\n' "$([ "$FORCE" -eq 1 ] && printf '开启 (--force)' || printf '关闭（默认保护已有目录）')"
printf '清理旧版 : %s\n' "$([ "$PRUNE_LEGACY" -eq 1 ] && printf '开启 (--prune-legacy)' || printf '关闭')"
printf '待装数量 : %d 个\n' "${#INSTALL_LIST[@]}"
printf '%s\n' '------------------------------------------------------------'

# 确保目标根目录存在
if [ ! -d "$DEST_ROOT" ]; then
  if [ "$DRY_RUN" -eq 1 ]; then
    printf '[DRY-RUN] MKDIR      %s\n' "$DEST_ROOT"
  else
    mkdir -p "$DEST_ROOT"
    printf '[MKDIR]              %s\n' "$DEST_ROOT"
  fi
fi

DEST_ROOT_REAL="$DEST_ROOT"
if [ -d "$DEST_ROOT" ]; then
  DEST_ROOT_REAL="$(cd -- "$DEST_ROOT" && pwd -P)"
fi

INSTALLED_COUNT=0
OVERWRITTEN_COUNT=0
SKIPPED_COUNT=0
PRUNED_COUNT=0

if [ "$PRUNE_LEGACY" -eq 1 ] && [ -d "$DEST_ROOT" ] && [ "$DEST_ROOT_REAL" != "$SCRIPT_DIR" ]; then
  for legacy in "${LEGACY_SKILLS[@]}"; do
    legacy_path="${DEST_ROOT}/${legacy}"
    if [ -L "$legacy_path" ]; then
      if [ "$DRY_RUN" -eq 1 ]; then
        printf '[DRY-RUN] PRUNE     %-25s (旧软链接 -> %s)\n' "$legacy" "$(readlink "$legacy_path" || true)"
      else
        rm -f "$legacy_path"
        printf '[PRUNE]             %-25s (已移除旧软链接)\n' "$legacy"
      fi
      PRUNED_COUNT=$((PRUNED_COUNT + 1))
    elif [ -e "$legacy_path" ]; then
      if [ "$FORCE" -eq 1 ]; then
        if [ "$DRY_RUN" -eq 1 ]; then
          printf '[DRY-RUN] PRUNE     %-25s (旧实体目录，--force 将删除)\n' "$legacy"
        else
          rm -rf "$legacy_path"
          printf '[PRUNE]             %-25s (已移除旧实体目录)\n' "$legacy"
        fi
        PRUNED_COUNT=$((PRUNED_COUNT + 1))
      else
        printf '[SKIP]    %-25s 为旧版实体目录（如需删除请同时加 --force）\n' "$legacy"
      fi
    fi
  done
fi

for skill in "${INSTALL_LIST[@]}"; do
  src="${SCRIPT_DIR}/${skill}"
  dest="${DEST_ROOT}/${skill}"

  # 防自覆盖保护：目标目录恰好就是源目录本身
  if [ "$DEST_ROOT_REAL" = "$SCRIPT_DIR" ]; then
    printf '[SKIP]    %-25s 目标路径与源目录相同，已跳过以防自删\n' "$skill"
    SKIPPED_COUNT=$((SKIPPED_COUNT + 1))
    continue
  fi

  exists=0
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    exists=1
  fi

  if [ "$exists" -eq 1 ] && [ "$FORCE" -eq 0 ]; then
    if [ -L "$dest" ]; then
      link_target="$(readlink "$dest" || true)"
      printf '[SKIP]    %-25s 已存在软链接 -> %s（如需覆盖请加 --force）\n' "$skill" "$link_target"
    else
      printf '[SKIP]    %-25s 目标目录/文件已存在（如需覆盖请加 --force）\n' "$skill"
    fi
    SKIPPED_COUNT=$((SKIPPED_COUNT + 1))
    continue
  fi

  action_label="INSTALL"
  if [ "$exists" -eq 1 ] && [ "$FORCE" -eq 1 ]; then
    action_label="OVERWRITE"
  fi

  if [ "$DRY_RUN" -eq 1 ]; then
    printf '[DRY-RUN] %-9s %-25s (%s) -> %s\n' "$action_label" "$skill" "$MODE" "$dest"
    if [ "$action_label" = "OVERWRITE" ]; then
      OVERWRITTEN_COUNT=$((OVERWRITTEN_COUNT + 1))
    else
      INSTALLED_COUNT=$((INSTALLED_COUNT + 1))
    fi
    continue
  fi

  # 实际执行安装
  if [ "$exists" -eq 1 ] && [ "$FORCE" -eq 1 ]; then
    rm -rf "$dest"
  fi

  if [ "$MODE" = "symlink" ]; then
    ln -s "$src" "$dest"
  else
    cp -R "$src" "$dest"
  fi

  printf '[%-9s] %-25s (%s) -> %s\n' "$action_label" "$skill" "$MODE" "$dest"
  if [ "$action_label" = "OVERWRITE" ]; then
    OVERWRITTEN_COUNT=$((OVERWRITTEN_COUNT + 1))
  else
    INSTALLED_COUNT=$((INSTALLED_COUNT + 1))
  fi
done

printf '%s\n' '------------------------------------------------------------'
printf '汇总：新增 %d | 覆盖 %d | 跳过 %d | 清理旧版 %d\n' "$INSTALLED_COUNT" "$OVERWRITTEN_COUNT" "$SKIPPED_COUNT" "$PRUNED_COUNT"
if [ "$DRY_RUN" -eq 1 ]; then
  printf '提示：当前为 --dry-run 演练模式，未实际写入任何文件。去掉 --dry-run 即可正式安装。\n'
else
  printf '完成！重启或新开宿主会话后即可触发使用（新需求/摸底建议从 fde-kickoff 开始）。\n'
fi
