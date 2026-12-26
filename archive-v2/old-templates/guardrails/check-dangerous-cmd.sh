#!/usr/bin/env bash
# ==============================================================================
# FDE Destructive Command Guard (check-dangerous-cmd.sh)
# ------------------------------------------------------------------------------
# 零外部依赖破坏性命令防呆守卫（兼容 Agent PreToolUse Hook stdin JSON 与 --cmd 传参）。
# 拦截清单：
#   - rm -rf / 、rm -rf . 、rm -rf ~ 、rm -rf $HOME（及 -fr 变体）
#   - git push --force / -f（放行 --force-with-lease 保护非主干分支）
#   - git reset --hard
#   - git commit --no-verify / -n（禁止绕过 .githooks/commit-msg）
#   - DROP TABLE / DROP DATABASE / TRUNCATE TABLE
#   - chmod -R 777
# 退出码：0=放行；2=拦截高危命令（兼容 Claude Code PreToolUse 阻断约定）；1=参数错误。
# ==============================================================================

set -u
set -o pipefail

CMD_INPUT=""

usage() {
  cat <<'EOF'
用法:
  1) 直接命令行校验:
     check-dangerous-cmd.sh --cmd "<shell command>"

  2) Agent PreToolUse Hook 模式（从 stdin 读取 JSON 或纯文本命令）:
     echo '{"tool_input":{"command":"git push --force"}}' | check-dangerous-cmd.sh

选项:
  --cmd "<text>"         显式传入待检 Shell 命令
  -h, --help             显示本帮助信息

退出码:
  0  命令安全，放行
  2  命中高危破坏性命令，已硬拦截并输出安全替代建议
  1  参数错误
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --cmd)
      shift
      [ $# -gt 0 ] || { echo "[ERROR] --cmd 需要命令字符串" >&2; exit 1; }
      CMD_INPUT="$1"
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "[ERROR] 未知参数: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
  shift
done

if ! command -v python3 >/dev/null 2>&1; then
  echo "[ERROR] 需要 python3（仅用标准库）解析待检命令" >&2
  exit 1
fi

STDIN_PAYLOAD=""
if [ -z "$CMD_INPUT" ] && [ ! -t 0 ]; then
  STDIN_PAYLOAD="$(cat)"
fi

FDE_CMD_INPUT="$CMD_INPUT" FDE_STDIN_PAYLOAD="$STDIN_PAYLOAD" python3 - <<'PYEOF'
import json
import os
import re
import sys

cmd = os.environ.get("FDE_CMD_INPUT", "")
if not cmd:
    raw = os.environ.get("FDE_STDIN_PAYLOAD", "").strip()
    if not raw:
        sys.exit(0)
    try:
        parsed = json.loads(raw)
        if isinstance(parsed, dict):
            ti = parsed.get("tool_input") or parsed.get("input") or {}
            if isinstance(ti, dict) and ti.get("command"):
                cmd = str(ti["command"])
            elif parsed.get("command"):
                cmd = str(parsed["command"])
            else:
                cmd = ""
        else:
            cmd = raw
    except json.JSONDecodeError:
        cmd = raw

if not cmd.strip():
    sys.exit(0)

RULES = [
    (
        "rm-rf-root-or-cwd",
        re.compile(
            r"""(^|[;&|(\s])rm\s+[^\n;|&]*-[a-zA-Z]*[rR][a-zA-Z]*f[a-zA-Z]*\s+(/(\*|\s|$|;|&|\|)|\./?(\s|$|;|&|\|)|~/?(\s|$|;|&|\|)|\$HOME/?(\s|$|;|&|\|))|(^|[;&|(\s])rm\s+[^\n;|&]*-[a-zA-Z]*f[a-zA-Z]*[rR][a-zA-Z]*\s+(/(\*|\s|$|;|&|\|)|\./?(\s|$|;|&|\|)|~/?(\s|$|;|&|\|)|\$HOME/?(\s|$|;|&|\|))"""
        ),
        "禁止对根目录 `/`、当前目录 `.` 或用户主目录 `~` 执行 `rm -rf`。",
        "正确替代写法：仅对明确的临时子目录执行删除（例如 `rm -rf /tmp/fde-test-123` 或 `rm -rf ./dist`）。",
    ),
    (
        "git-push-force",
        re.compile(r"(^|[;&|(\s])git\s+[^\n;|&]*\bpush\b[^\n;|&]*(\s--force(\s|$|;|&|\|)|\s-f(\s|$|;|&|\|))"),
        "禁止执行 `git push --force` / `-f` 强推覆盖远端历史。",
        "正确替代写法：在个人特性分支如确需变基推送，请改用带租约校验的 `git push --force-with-lease origin <feature-branch>`（主干严禁强推）。",
    ),
    (
        "git-reset-hard",
        re.compile(r"(^|[;&|(\s])git\s+[^\n;|&]*\breset\b[^\n;|&]*\s--hard(\s|$|;|&|\|)"),
        "禁止直接执行 `git reset --hard` 不可逆丢弃未提交工作。",
        "正确替代写法：先执行 `git stash push -u -m \"wip-backup\"` 备份，或使用 `git restore <具体文件>` 精准回退。",
    ),
    (
        "git-commit-no-verify",
        re.compile(r"(^|[;&|(\s])git\s+[^\n;|&]*\bcommit\b[^\n;|&]*(\s--no-verify(\s|$|;|&|\|)|\s-n(\s|$|;|&|\|))"),
        "禁止使用 `git commit --no-verify` / `-n` 绕过本地中文提交规范与门禁 Hook。",
        "正确替代写法：按提示修正提交信息或根因后正常执行 `git commit -m \"<type>(<scope>): <中文简述>\"`。",
    ),
    (
        "sql-destructive-drop",
        re.compile(r"\b(DROP\s+(TABLE|DATABASE|SCHEMA)|TRUNCATE\s+TABLE)\b", re.IGNORECASE),
        "检测到破坏性 SQL 指令（DROP TABLE / DROP DATABASE / TRUNCATE TABLE），已拦截。",
        "正确替代写法：数据库结构变更必须通过受评审的迁移脚本执行，并提前确认备份与回滚预案。",
    ),
    (
        "chmod-recursive-777",
        re.compile(r"(^|[;&|(\s])chmod\s+[^\n;|&]*(-R\s+[^\n;|&]*777|777\s+[^\n;|&]*-R)(\s|$|;|&|\|)"),
        "禁止执行 `chmod -R 777` 开放全局可写权限。",
        "正确替代写法：按最小权限原则设置，例如脚本仅用 `chmod +x <script>`，目录用 `chmod 755` / 文件用 `chmod 644`。",
    ),
]

for rule_id, pattern, reason, fix in RULES:
    if pattern.search(cmd):
        print(f"[BLOCKED:{rule_id}] {reason}", file=sys.stderr)
        print(f"  拦截命令: {cmd}", file=sys.stderr)
        print(f"  {fix}", file=sys.stderr)
        sys.exit(2)

sys.exit(0)
PYEOF
