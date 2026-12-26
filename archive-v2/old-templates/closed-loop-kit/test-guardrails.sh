#!/usr/bin/env bash
# ==============================================================================
# FDE Guardrail Self-Test Engine (坏必红 + 好必绿 + 故障注入反空转自检)
# ------------------------------------------------------------------------------
# 吸收自 epistex-dev/poteto-kit (guardrails.test.ts + verify/selftest.ts) 与
# michael-denyer/pstack-claude (#567 门禁首次运行必须人工植入故障变红才算生效)。
# 兼容 macOS Bash 3.2+ 与 Linux，零第三方依赖（依赖 python3 标准库；装有 sg 时走真 sg）。
# ==============================================================================

set -u
set -o pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
ROOT_DIR="$(pwd -P)"
RULES_FILE=""
FIXTURES_DIR=""
REQUIRE_SG=0
INJECT_BUG_MODE="${INJECT_BUG:-0}"

usage() {
  cat <<'EOF'
用法: test-guardrails.sh [选项]

选项:
  --root <dir>           仓库根目录（默认当前工作目录）
  --rules <yml>          ast-grep 规则 YAML 路径（别名: --ast-rules）
  --ast-rules <yml>      --rules 的兼容别名
  --fixtures <dir>       造红夹具目录（含 manifest.json、bad/、good/）
  --require-sg           要求必须安装 sg/ast-grep，缺失时直接 FAIL（别名: --strict）
  --strict               --require-sg 的兼容别名
  --inject-bug           启用故障注入反空转自检（证明本测试引擎真能拦住 FALSE_GREEN/FALSE_POSITIVE）
  -h, --help             显示本帮助信息

环境变量:
  INJECT_BUG=1           等价于 --inject-bug

退出码:
  0  全部 bad 夹具造红(RED) 且全部 good 夹具放行(GREEN)（以及 --inject-bug 反空转自检通过）
  1  存在假绿(FALSE_GREEN)、误杀(FALSE_POSITIVE)、缺必需 sg 二进制或自检失败
  2  参数错误或 manifest/规则文件缺失
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --root)
      shift
      [ $# -gt 0 ] || { echo "[ERROR] --root 需要目录参数" >&2; exit 2; }
      ROOT_DIR="$1"
      ;;
    --rules|--ast-rules)
      shift
      [ $# -gt 0 ] || { echo "[ERROR] --rules 需要文件路径" >&2; exit 2; }
      RULES_FILE="$1"
      ;;
    --fixtures)
      shift
      [ $# -gt 0 ] || { echo "[ERROR] --fixtures 需要目录路径" >&2; exit 2; }
      FIXTURES_DIR="$1"
      ;;
    --require-sg|--strict)
      REQUIRE_SG=1
      ;;
    --inject-bug)
      INJECT_BUG_MODE=1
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
  echo "[ERROR] --root 目录不存在: $ROOT_DIR" >&2
  exit 2
fi
ROOT_DIR="$(cd "$ROOT_DIR" && pwd -P)"

# 自动探测 fixtures 目录
if [ -z "$FIXTURES_DIR" ]; then
  for cand in \
    "${ROOT_DIR}/.fde/guardrail-fixtures" \
    "${ROOT_DIR}/guardrail-fixtures" \
    "${SCRIPT_DIR}/guardrail-fixtures" \
    "${SCRIPT_DIR}"; do
    if [ -f "${cand}/manifest.json" ]; then
      FIXTURES_DIR="$cand"
      break
    fi
  done
fi

if [ -z "$FIXTURES_DIR" ] || [ ! -f "${FIXTURES_DIR}/manifest.json" ]; then
  echo "[ERROR] 未找到包含 manifest.json 的夹具目录（可通过 --fixtures 指定）" >&2
  exit 2
fi

# 自动探测 ast-grep 规则文件
if [ -z "$RULES_FILE" ]; then
  for cand in \
    "${ROOT_DIR}/guardrails/ast-grep-rules.yml" \
    "${ROOT_DIR}/ast-grep-rules.yml" \
    "${ROOT_DIR}/.ast-grep/rules.yml" \
    "${ROOT_DIR}/.fde/guardrails/ast-grep-rules.yml" \
    "${SCRIPT_DIR}/../guardrails/ast-grep-rules.yml"; do
    if [ -f "$cand" ]; then
      RULES_FILE="$cand"
      break
    fi
  done
fi

if [ -z "$RULES_FILE" ] || [ ! -f "$RULES_FILE" ]; then
  echo "[ERROR] 未找到 ast-grep 规则文件（可通过 --rules 指定）" >&2
  exit 2
fi

if ! command -v python3 >/dev/null 2>&1; then
  echo "[ERROR] 需要 python3（仅用标准库）执行 manifest 与断言引擎" >&2
  exit 2
fi

SG_BIN=""
if command -v ast-grep >/dev/null 2>&1; then
  SG_BIN="ast-grep"
elif command -v sg >/dev/null 2>&1 && sg --version 2>&1 | grep -qi "ast-grep"; then
  SG_BIN="sg"
fi

if [ -z "$SG_BIN" ] && [ "$REQUIRE_SG" -eq 1 ]; then
  echo "[FAIL] --require-sg 已启用，但本机未安装 sg / ast-grep。" >&2
  echo "       安装方式: brew install ast-grep  或  npm i -g @ast-grep/cli" >&2
  exit 1
fi

python3 - "$ROOT_DIR" "$RULES_FILE" "$FIXTURES_DIR" "$SG_BIN" "$INJECT_BUG_MODE" <<'PYEOF'
import ast
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

root_dir = Path(sys.argv[1]).resolve()
rules_file = Path(sys.argv[2]).resolve()
fixtures_dir = Path(sys.argv[3]).resolve()
sg_bin = sys.argv[4].strip()
inject_bug = str(sys.argv[5]).strip() not in ("", "0", "false", "False")

manifest_path = fixtures_dir / "manifest.json"
try:
    manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
except Exception as exc:
    print(f"[ERROR] 无法解析 manifest.json: {exc}", file=sys.stderr)
    sys.exit(2)

fixtures = manifest.get("fixtures", [])
if not isinstance(fixtures, list) or not fixtures:
    print("[ERROR] manifest.json 中 fixtures 为空", file=sys.stderr)
    sys.exit(2)


def parse_rule_metadata(yml_path: Path) -> dict:
    """Zero-dependency parser for ast-grep multi-doc YAML rule id & message blocks."""
    raw = yml_path.read_text(encoding="utf-8")
    docs = re.split(r"(?m)^---\s*$", raw)
    rules = {}
    for doc in docs:
        m_id = re.search(r"(?m)^id:\s*([^\s#]+)", doc)
        if not m_id:
            continue
        rid = m_id.group(1).strip().strip("'\"")
        # Capture message text (single-line or folded >- block)
        msg_lines = []
        lines = doc.splitlines()
        for idx, line in enumerate(lines):
            if re.match(r"^message:\s*", line):
                rest = re.sub(r"^message:\s*", "", line).strip()
                if rest in (">-", "|", ">", "|-"):
                    for nxt in lines[idx + 1 :]:
                        if nxt.startswith("  ") or nxt.strip() == "":
                            msg_lines.append(nxt.strip())
                        else:
                            break
                else:
                    msg_lines.append(rest.strip("'\""))
                break
        rules[rid] = {"id": rid, "message": " ".join(x for x in msg_lines if x), "raw": doc}
    return rules


RULE_META = parse_rule_metadata(rules_file)

SECRET_OR_PROD_RE = re.compile(
    r"(sk-[A-Za-z0-9]{20,}|ghp_[A-Za-z0-9]{30,}|AKIA[0-9A-Z]{16}|"
    r"Bearer [A-Za-z0-9._-]{24,}|https?://[a-z0-9.-]*(prod|production|erp-live)[a-z0-9.-]*)"
)
TS_CROSS_LAYER_RE = re.compile(
    r"""import\s+.*?from\s+['"](@prisma/client|prisma|pg|mysql2|ioredis|mongodb|.*/legacy/.*|.*/db/.*)['"]""",
    re.DOTALL,
)
GREEN_PATH_PREFIXES = (
    "src/workflows/",
    "src/ui/",
    "src/prompts/",
    "src/features/",
    "backend/src/workflows/",
    "backend/src/prompts/",
    "backend/src/features/",
    "frontend/src/",
)
BUILTIN_RULE_IDS = {
    "fde-ts-no-cross-layer-db-in-green",
    "fde-ts-no-empty-catch",
    "fde-ts-no-swallow-catch-return-null",
    "fde-ts-no-hardcoded-secrets-or-prod-endpoints",
    "fde-ts-fetch-requires-timeout-signal",
    "fde-py-no-cross-layer-db-in-green",
    "fde-py-no-bare-or-silent-except",
    "fde-py-no-hardcoded-secrets-or-prod-endpoints",
    "fde-py-requests-requires-timeout",
}
TS_EMPTY_CATCH_RE = re.compile(r"catch\s*\([^)]*\)\s*\{\s*\}")
TS_SWALLOW_CATCH_RE = re.compile(r"catch\s*\([^)]*\)\s*\{\s*return\s+(null|undefined|\[\])\s*;?\s*\}")


def strip_js_comments(code: str) -> str:
    code = re.sub(r"/\*.*?\*/", "", code, flags=re.DOTALL)
    code = re.sub(r"(?m)//.*$", "", code)
    return code


def scan_with_sg(target_file: Path, virtual_path: str) -> list:
    """Run real sg/ast-grep in an isolated temp sandbox mirroring virtual_path."""
    with tempfile.TemporaryDirectory(prefix="fde-sg-sandbox-") as tmp:
        sandbox = Path(tmp)
        staged = sandbox / virtual_path
        staged.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(target_file, staged)
        cmd = [sg_bin, "scan", "--rule", str(rules_file), "--json", virtual_path]
        proc = subprocess.run(cmd, cwd=str(sandbox), capture_output=True, text=True)
        stdout = proc.stdout.strip()
        if not stdout:
            return []
        try:
            parsed = json.loads(stdout)
            if isinstance(parsed, list):
                return [
                    {"ruleId": item.get("ruleId", ""), "message": item.get("message", "")}
                    for item in parsed
                ]
        except json.JSONDecodeError:
            findings = []
            for line in stdout.splitlines():
                line = line.strip()
                if not line:
                    continue
                try:
                    item = json.loads(line)
                    findings.append(
                        {"ruleId": item.get("ruleId", ""), "message": item.get("message", "")}
                    )
                except json.JSONDecodeError:
                    continue
            return findings
    return []


def scan_builtin(target_file: Path, virtual_path: str, rule_id: str) -> list:
    """Zero-dependency structural fallback engine (verifies rule exists in YAML + AST/syntax)."""
    meta = RULE_META.get(rule_id)
    if not meta:
        return []
    code = target_file.read_text(encoding="utf-8")
    msg = meta["message"]
    hits = []

    if rule_id == "fde-ts-no-cross-layer-db-in-green":
        clean = strip_js_comments(code)
        is_green = virtual_path.startswith(GREEN_PATH_PREFIXES)
        if is_green and TS_CROSS_LAYER_RE.search(clean):
            hits.append({"ruleId": rule_id, "message": msg})
    elif rule_id == "fde-ts-no-empty-catch":
        clean = strip_js_comments(code)
        if TS_EMPTY_CATCH_RE.search(clean):
            hits.append({"ruleId": rule_id, "message": msg})
    elif rule_id == "fde-ts-no-swallow-catch-return-null":
        clean = strip_js_comments(code)
        if TS_SWALLOW_CATCH_RE.search(clean):
            hits.append({"ruleId": rule_id, "message": msg})
    elif rule_id == "fde-ts-no-hardcoded-secrets-or-prod-endpoints":
        clean = strip_js_comments(code)
        if SECRET_OR_PROD_RE.search(clean):
            hits.append({"ruleId": rule_id, "message": msg})
    elif rule_id == "fde-ts-fetch-requires-timeout-signal":
        clean = strip_js_comments(code)
        for m in re.finditer(r"\bfetch\s*\(([^)]*)\)", clean, re.DOTALL):
            if "signal:" not in m.group(1):
                hits.append({"ruleId": rule_id, "message": msg})
                break
    elif rule_id.startswith("fde-py-"):
        tree = ast.parse(code, filename=str(target_file))
        if rule_id == "fde-py-no-cross-layer-db-in-green":
            is_green = virtual_path.startswith(GREEN_PATH_PREFIXES)
            bad_mod = re.compile(r"^(psycopg|psycopg2|pymysql|sqlalchemy|pymongo|redis|.*\.db\b|.*\.legacy\b|.*legacy.*)$")
            if is_green:
                for node in ast.walk(tree):
                    if isinstance(node, ast.Import):
                        if any(bad_mod.match(a.name) for a in node.names):
                            hits.append({"ruleId": rule_id, "message": msg})
                            break
                    elif isinstance(node, ast.ImportFrom) and node.module:
                        if bad_mod.match(node.module):
                            hits.append({"ruleId": rule_id, "message": msg})
                            break
        elif rule_id == "fde-py-no-bare-or-silent-except":
            for node in ast.walk(tree):
                if isinstance(node, ast.ExceptHandler):
                    if node.type is None:
                        hits.append({"ruleId": rule_id, "message": msg})
                        break
                    if len(node.body) == 1 and isinstance(node.body[0], ast.Pass):
                        hits.append({"ruleId": rule_id, "message": msg})
                        break
        elif rule_id == "fde-py-no-hardcoded-secrets-or-prod-endpoints":
            for node in ast.walk(tree):
                if isinstance(node, ast.Constant) and isinstance(node.value, str):
                    if SECRET_OR_PROD_RE.search(node.value):
                        hits.append({"ruleId": rule_id, "message": msg})
                        break
        elif rule_id == "fde-py-requests-requires-timeout":
            for node in ast.walk(tree):
                if isinstance(node, ast.Call) and isinstance(node.func, ast.Attribute):
                    if isinstance(node.func.value, ast.Name) and node.func.value.id in ("requests", "httpx"):
                        kw_names = {kw.arg for kw in node.keywords}
                        if "timeout" not in kw_names:
                            hits.append({"ruleId": rule_id, "message": msg})
                            break
    return hits


def run_suite(fault_mode: str = "none"):
    """Run all bad/good fixture assertions. fault_mode: none | drop_bad | false_good."""
    rows = []
    failed = 0

    for idx, entry in enumerate(fixtures):
        rid = entry["rule_id"]
        bad_file = fixtures_dir / entry["bad"]
        good_file = fixtures_dir / entry["good"]
        bad_vpath = entry.get("bad_virtual_path", entry["bad"])
        good_vpath = entry.get("good_virtual_path", entry["good"])
        expect_sub = entry.get("expect_message_contains", "")

        if not bad_file.is_file() or not good_file.is_file():
            rows.append((rid, "MISSING", "MISSING", "FAIL(FILE_MISSING)"))
            failed += 1
            continue

        if rid not in RULE_META:
            rows.append((rid, "NO_RULE", "NO_RULE", "FAIL(RULE_NOT_IN_YAML)"))
            failed += 1
            continue

        if sg_bin:
            bad_hits = [h for h in scan_with_sg(bad_file, bad_vpath) if h["ruleId"] == rid]
            good_hits = [h for h in scan_with_sg(good_file, good_vpath) if h["ruleId"] == rid]
        else:
            if rid not in BUILTIN_RULE_IDS:
                rows.append((rid, "NEED_AST_GREP", "NEED_AST_GREP", "FAIL(CUSTOM_RULE_NEEDS_AST_GREP)"))
                failed += 1
                continue
            bad_hits = scan_builtin(bad_file, bad_vpath, rid)
            good_hits = scan_builtin(good_file, good_vpath, rid)

        # Simulated fault injection for anti-vacuous selftest
        if fault_mode == "drop_bad" and idx == 0:
            bad_hits = []
        if fault_mode == "false_good" and idx == 0:
            good_hits = [{"ruleId": rid, "message": "injected false positive"}]

        bad_ok = len(bad_hits) > 0 and (
            not expect_sub or any(expect_sub in h.get("message", "") for h in bad_hits)
        )
        good_ok = len(good_hits) == 0

        bad_label = "RED(OK)" if bad_ok else "MISS(FALSE_GREEN)"
        good_label = "GREEN(OK)" if good_ok else "HIT(FALSE_POS)"

        if bad_ok and good_ok:
            res = "PASS"
        elif not bad_ok:
            res = "FAIL(FALSE_GREEN)"
            failed += 1
        else:
            res = "FAIL(FALSE_POSITIVE)"
            failed += 1

        rows.append((rid, bad_label, good_label, res))

    return failed, rows


mode_label = f"ast-grep ({sg_bin})" if sg_bin else "builtin-structural-fallback (未安装 sg；生产 CI 请加 --require-sg)"
print("==========================================================================")
print(f" FDE Guardrail Self-Test | Mode: {mode_label}")
print(f" Rules:    {rules_file}")
print(f" Fixtures: {fixtures_dir}")
print("==========================================================================")

fail_count, table_rows = run_suite("none")
print(f"{'RULE_ID':<46} | {'BAD(RED?)':<17} | {'GOOD(GREEN?)':<14} | RESULT")
print(f"{'-'*46}-+-{'-'*17}-+-{'-'*14}-+-{'-'*18}")
for rid, b_lbl, g_lbl, res in table_rows:
    print(f"{rid:<46} | {b_lbl:<17} | {g_lbl:<14} | {res}")
print("--------------------------------------------------------------------------")

if fail_count > 0:
    print(f"[OVERALL: FAIL] {fail_count} 项门禁自证未通过（存在假绿漏拦或误杀），严禁删除原散文！")
    sys.exit(1)

print(f"[BASELINE: PASS] 全部 {len(table_rows)} 项门禁双断言自证通过（坏必红 + 好必绿）")

if inject_bug:
    print("")
    print(">>> [SELFTEST] 启动 --inject-bug 故障注入反空转自检（验证引擎非永绿空壳）...")
    fg_fail, _ = run_suite("drop_bad")
    fp_fail, _ = run_suite("false_good")
    if fg_fail > 0 and fp_fail > 0:
        print(f"    - 注入漏拦故障(FALSE_GREEN): 成功拦截 (detected={fg_fail})")
        print(f"    - 注入误杀故障(FALSE_POSITIVE): 成功拦截 (detected={fp_fail})")
        print("[SELFTEST: PASS] 反空转自检通过：测试引擎已实证会为坏规则报错，绝非 vacuously true！")
    else:
        print("[SELFTEST: FAIL] VACUOUS_HARNESS — 故障注入未被引擎拦截！", file=sys.stderr)
        sys.exit(1)

sys.exit(0)
PYEOF
