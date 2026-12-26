#!/usr/bin/env bash
# ==============================================================================
# FDE Zero-Dependency Chinese Conventional Commits Checker (check-commit-msg.sh)
# ------------------------------------------------------------------------------
# 零外部依赖（无需 Node/husky/commitlint，仅用 Bash + Python3 标准库），通吃空仓/TS/Python/混合仓。
# 规则：
#   1. 首行匹配：^(feat|fix|docs|style|refactor|perf|test|build|ci|chore|revert)(\([a-z0-9][a-z0-9._/-]*\))?!?: .+$
#   2. 冒号后简述必须包含至少 1 个中文汉字（[\u4e00-\u9fff]），且长度 2–72 字符
#   3. 自动豁免系统合并与回滚提交（^Merge  / ^Revert "）
# 兼容 macOS Bash 3.2+ 与 Linux。
# ==============================================================================

set -u
set -o pipefail

MODE=""
TARGET_VAL=""
DISPLAY_LABEL=""

usage() {
  cat <<'EOF'
用法: check-commit-msg.sh [模式选项]

模式（三选一，另支持 --head）:
  --msg "<text>"         直接校验单条提交信息或 PR 标题
  --file <path>          校验提交信息文件（供 Git commit-msg hook 调用，自动忽略 # 注释行）
  --range <base..head>   批量校验 Git 提交区间内的全部提交（供 CI 校验 PR 全部 commits）
  --head                 校验当前仓库 HEAD 最近 1 条提交
  --label <name>         自定义显示名称（如 "PR 标题"）
  -h, --help             显示本帮助信息

示例:
  ./scripts/check-commit-msg.sh --msg "feat(monitor): 新增抖音达人 3h/6h/12h 分档监控接口"
  ./scripts/check-commit-msg.sh --file .git/COMMIT_EDITMSG
  ./scripts/check-commit-msg.sh --range origin/main..HEAD
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --msg)
      shift
      [ $# -gt 0 ] || { echo "[ERROR] --msg 需要文本参数" >&2; exit 2; }
      MODE="msg"
      TARGET_VAL="$1"
      ;;
    --file)
      shift
      [ $# -gt 0 ] || { echo "[ERROR] --file 需要文件路径" >&2; exit 2; }
      MODE="file"
      TARGET_VAL="$1"
      ;;
    --range)
      shift
      [ $# -gt 0 ] || { echo "[ERROR] --range 需要 base..head 区间" >&2; exit 2; }
      MODE="range"
      TARGET_VAL="$1"
      ;;
    --head)
      MODE="head"
      TARGET_VAL="HEAD"
      ;;
    --label)
      shift
      [ $# -gt 0 ] || { echo "[ERROR] --label 需要名称" >&2; exit 2; }
      DISPLAY_LABEL="$1"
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

if [ -z "$MODE" ]; then
  echo "[ERROR] 必须指定 --msg、--file、--range 或 --head 之一" >&2
  usage >&2
  exit 2
fi

if ! command -v python3 >/dev/null 2>&1; then
  echo "[ERROR] 需要 python3（仅用标准库）执行 UTF-8 中文提交规范校验" >&2
  exit 2
fi

python3 - "$MODE" "$TARGET_VAL" "$DISPLAY_LABEL" <<'PYEOF'
import pathlib
import re
import subprocess
import sys

mode, target_val, display_label = sys.argv[1], sys.argv[2], sys.argv[3]

ALLOWED_TYPES = "feat|fix|docs|style|refactor|perf|test|build|ci|chore|revert"
CONV_RE = re.compile(
    rf"^({ALLOWED_TYPES})(\([a-z0-9][a-z0-9._/-]*\))?!?: (.+)$"
)
CJK_RE = re.compile(r"[\u4e00-\u9fff]")
EXEMPT_RE = re.compile(r'^(Merge |Revert ")')


def extract_subject(raw_text: str) -> str:
    for line in raw_text.splitlines():
        stripped = line.strip()
        if not stripped or stripped.startswith("#"):
            continue
        return stripped
    return ""


def validate_subject(subject: str, label: str) -> list:
    errors = []
    if not subject:
        errors.append("提交首行为空（不能为空或仅含注释）。")
        return errors

    if EXEMPT_RE.match(subject):
        return []

    m = CONV_RE.match(subject)
    if not m:
        if "：" in subject:
            errors.append("使用了中文全角冒号 `：`；必须使用英文半角冒号加空格 `: `。")
        elif re.match(rf"^({ALLOWED_TYPES})(\([^)]*\))?!?:[^ ]", subject):
            errors.append("冒号 `:` 后缺少 1 个英文空格（应为 `: <中文简述>`）。")
        else:
            errors.append(
                f"首行不符合 Conventional Commits 格式：`^({ALLOWED_TYPES})(\\([a-z0-9][a-z0-9._/-]*\\))?!?: <中文简述>$`。"
            )
        return errors

    desc = m.group(3).strip()
    if not CJK_RE.search(desc):
        errors.append("冒号后的提交描述必须包含至少 1 个中文汉字（严禁纯英文提交）。")
    if len(desc) < 2 or len(desc) > 72:
        errors.append(f"冒号后的提交描述长度为 {len(desc)} 字符，必须控制在 2–72 字符以内。")
    return errors


def print_examples():
    print("", file=sys.stderr)
    print("正确替代写法（可直接照抄改写）：", file=sys.stderr)
    print("  1. feat(monitor): 新增抖音达人 3h/6h/12h 分档监控接口", file=sys.stderr)
    print("  2. fix(acl): 兼容小红书接口空值字段并补充造红夹具", file=sys.stderr)
    print("  3. chore(fde): 初始化多人闭环工作流与门禁骨架", file=sys.stderr)


items = []
if mode == "msg":
    items.append((display_label or "message", extract_subject(target_val)))
elif mode == "file":
    p = pathlib.Path(target_val)
    if not p.is_file():
        print(f"[ERROR] 提交信息文件不存在: {p}", file=sys.stderr)
        sys.exit(2)
    items.append((display_label or str(p), extract_subject(p.read_text(encoding="utf-8", errors="replace"))))
elif mode == "head":
    try:
        sha = subprocess.check_output(["git", "rev-parse", "--short", "HEAD"], text=True).strip()
        subj = subprocess.check_output(["git", "log", "-1", "--pretty=%s", "HEAD"], text=True).strip()
        items.append((f"HEAD({sha})", subj))
    except subprocess.CalledProcessError as exc:
        print(f"[ERROR] 无法读取 HEAD 提交: {exc}", file=sys.stderr)
        sys.exit(2)
elif mode == "range":
    try:
        revs = subprocess.check_output(["git", "rev-list", target_val], text=True).splitlines()
    except subprocess.CalledProcessError as exc:
        print(f"[ERROR] 无法解析 Git 提交区间 `{target_val}`: {exc}", file=sys.stderr)
        sys.exit(2)
    if not revs:
        print(f"[PASS] 提交区间 `{target_val}` 内无待检提交")
        sys.exit(0)
    for rev in revs:
        short_sha = rev[:7]
        subj = subprocess.check_output(["git", "log", "-1", "--pretty=%s", rev], text=True).strip()
        items.append((f"commit {short_sha}", subj))

failed = 0
for label, subj in items:
    errs = validate_subject(subj, label)
    if errs:
        failed += 1
        print(f"[FAIL] {label} 违反中文 Conventional Commits 规范：", file=sys.stderr)
        print(f"       实际内容: {subj!r}", file=sys.stderr)
        for e in errs:
            print(f"       - {e}", file=sys.stderr)

if failed > 0:
    print_examples()
    sys.exit(1)

print(f"[PASS] 中文 Conventional Commits 校验通过（共校验 {len(items)} 条）")
sys.exit(0)
PYEOF
