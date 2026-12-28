#!/usr/bin/env python3
from __future__ import annotations

import argparse
from collections import Counter
from dataclasses import dataclass, field
from datetime import datetime, timedelta, timezone
import json
from pathlib import Path
import re
import sys
from typing import Any

IMPLICIT_RE = re.compile(
    r"(?:\bi['’]?ll assume\b|\bassuming\b|\bdefault(?:ing)? to\b|\bnot sure\b|\bprobably fine\b|\bguess(?:ing)?\b|先默认|先按|暂定|自行决定|不确定)",
    re.IGNORECASE,
)
SHORTCUT_RE = re.compile(
    r"(?:\bskip(?:ping)?\s+(?:the\s+)?test|\brelax(?:ing)?\s+(?:the\s+)?(?:check|test|assert|rule)|\bmock\s+it\b|\bto save time\b|\bworkaround\b|\bquick hack\b|先跳过|放宽断言|先\s*mock|绕过|偷懒|先不跑)",
    re.IGNORECASE,
)
BACKTRACK_RE = re.compile(
    r"(?:\bwait,\s|\bactually,\s|\btry another\b|\bwrong approach\b|\bstuck\b|\boops\b|\blet me revert\b|\bgoing in circles\b|换个思路|不对[，,]|重新来|兜圈|反复失败|刚才搞错了)",
    re.IGNORECASE,
)
HOOK_NOTIFY_RE = re.compile(r"notify from\s+(\d+)\b", re.IGNORECASE)
HOOK_BLOCK_RE = re.compile(r"(?:\bBLOCKED\b|被守卫拦截|门禁拦截)", re.IGNORECASE)
SECRET_RE = re.compile(
    r"(?:sk-[A-Za-z0-9_-]{12,}|gh[pousr]_[A-Za-z0-9]{16,}|Bearer\s+[A-Za-z0-9._-]{12,}|(?:api[_-]?key|token|password|secret)\s*[:=]\s*['\"]?[^\s'\",;]{6,})",
    re.IGNORECASE,
)
EDIT_TOOLS = {
    "edit_file",
    "write_file",
    "replace_file_content",
    "multi_replace_file_content",
    "write_to_file",
    "edit",
    "write",
    "apply_patch",
}


@dataclass
class SessionMetrics:
    host: str
    session_id: str
    path: str
    mtime: float
    turns: int = 0
    tool_calls: int = 0
    tool_errors: int = 0
    cot_implicit: int = 0
    cot_shortcut: int = 0
    cot_backtrack: int = 0
    hook_blocks: int = 0
    hook_notifies: Counter[str] = field(default_factory=Counter)
    edited_files: Counter[str] = field(default_factory=Counter)
    snippets: list[str] = field(default_factory=list)

    @property
    def churn_files(self) -> list[tuple[str, int]]:
        return [(f, c) for f, c in self.edited_files.most_common() if c >= 3]

    @property
    def score(self) -> int:
        churn_pts = sum((c - 2) * 3 for _, c in self.churn_files)
        hook_pts = self.hook_blocks * 4 + sum(self.hook_notifies.values())
        return (
            self.tool_errors * 3
            + self.cot_shortcut * 5
            + self.cot_implicit * 2
            + self.cot_backtrack * 2
            + churn_pts
            + hook_pts
            + (3 if self.tool_calls >= 30 else 0)
        )


def redact_clip(text: str, match: re.Match[str], width: int = 44) -> str:
    start = max(0, match.start() - width)
    end = min(len(text), match.end() + width)
    snippet = " ".join(text[start:end].split())
    return SECRET_RE.sub("[REDACTED]", snippet)


def scan_cot_text(metrics: SessionMetrics, text: str, keep_snippets: bool) -> None:
    if not text:
        return
    for kind, pattern in (
        ("shortcut", SHORTCUT_RE),
        ("implicit", IMPLICIT_RE),
        ("backtrack", BACKTRACK_RE),
    ):
        matches = list(pattern.finditer(text))
        if not matches:
            continue
        if kind == "shortcut":
            metrics.cot_shortcut += len(matches)
        elif kind == "implicit":
            metrics.cot_implicit += len(matches)
        else:
            metrics.cot_backtrack += len(matches)
        if keep_snippets and len(metrics.snippets) < 6:
            metrics.snippets.append(f"[{kind}] {redact_clip(text, matches[0])}")


def record_tool_call(metrics: SessionMetrics, name: str, args: Any) -> None:
    metrics.tool_calls += 1
    lower_name = (name or "").lower()
    if lower_name not in EDIT_TOOLS:
        return
    parsed = args
    if isinstance(args, str):
        try:
            parsed = json.loads(args)
        except Exception:
            parsed = {}
    if not isinstance(parsed, dict):
        return
    for key in ("Path", "path", "file_path", "TargetFile", "file"):
        val = parsed.get(key)
        if isinstance(val, str):
            cleaned = val.strip().strip("\"'")
            if cleaned:
                metrics.edited_files[Path(cleaned).name] += 1
                break


def scan_system_text(metrics: SessionMetrics, text: str) -> None:
    if not text:
        return
    for m in HOOK_NOTIFY_RE.finditer(text):
        metrics.hook_notifies[m.group(1)] += 1
    if HOOK_BLOCK_RE.search(text):
        metrics.hook_blocks += 1


def parse_antigravity(path: Path, keep_snippets: bool) -> SessionMetrics:
    conv_id = path.parents[2].name if len(path.parents) >= 3 else path.stem
    m = SessionMetrics("antigravity", conv_id, str(path), path.stat().st_mtime)
    with path.open("r", encoding="utf-8", errors="ignore") as f:
        for line in f:
            if not line.strip():
                continue
            try:
                row = json.loads(line)
            except Exception:
                continue
            rtype = row.get("type")
            if rtype == "USER_INPUT":
                m.turns += 1
            elif rtype == "PLANNER_RESPONSE":
                thinking = row.get("thinking")
                if isinstance(thinking, str):
                    scan_cot_text(m, thinking, keep_snippets)
                for tc in row.get("tool_calls") or []:
                    if isinstance(tc, dict):
                        record_tool_call(m, str(tc.get("name", "")), tc.get("args"))
            elif rtype == "GENERIC":
                code = row.get("exit_code")
                if isinstance(code, int) and code != 0:
                    m.tool_errors += 1
            elif rtype == "SYSTEM_MESSAGE":
                content = row.get("content")
                if isinstance(content, str):
                    scan_system_text(m, content)
    return m


def parse_claude(path: Path, keep_snippets: bool) -> SessionMetrics:
    m = SessionMetrics("claude", path.stem, str(path), path.stat().st_mtime)
    with path.open("r", encoding="utf-8", errors="ignore") as f:
        for line in f:
            if not line.strip():
                continue
            try:
                row = json.loads(line)
            except Exception:
                continue
            rtype = row.get("type")
            msg = row.get("message")
            content = msg.get("content") if isinstance(msg, dict) else None
            if rtype == "user":
                if isinstance(content, str):
                    m.turns += 1
                    scan_system_text(m, content)
                elif isinstance(content, list):
                    for block in content:
                        if not isinstance(block, dict):
                            continue
                        if block.get("type") == "tool_result" and block.get("is_error"):
                            m.tool_errors += 1
                        btext = block.get("text") or block.get("content")
                        if isinstance(btext, str):
                            scan_system_text(m, btext)
            elif rtype == "assistant" and isinstance(content, list):
                for block in content:
                    if not isinstance(block, dict):
                        continue
                    btype = block.get("type")
                    if btype == "thinking":
                        scan_cot_text(m, str(block.get("thinking", "")), keep_snippets)
                    elif btype == "tool_use":
                        record_tool_call(m, str(block.get("name", "")), block.get("input"))
    return m


def parse_codex(path: Path, keep_snippets: bool) -> SessionMetrics:
    m = SessionMetrics("codex", path.stem, str(path), path.stat().st_mtime)
    with path.open("r", encoding="utf-8", errors="ignore") as f:
        for line in f:
            if not line.strip():
                continue
            try:
                row = json.loads(line)
            except Exception:
                continue
            if row.get("type") != "response_item":
                continue
            pl = row.get("payload")
            if not isinstance(pl, dict):
                continue
            ptype = pl.get("type")
            if ptype == "message" and pl.get("role") == "user":
                m.turns += 1
            elif ptype == "reasoning":
                for item in pl.get("summary") or []:
                    if isinstance(item, dict):
                        scan_cot_text(m, str(item.get("text", "")), keep_snippets)
            elif ptype in ("function_call", "custom_tool_call"):
                record_tool_call(m, str(pl.get("name", "")), pl.get("arguments") or pl.get("input"))
            elif ptype in ("function_call_output", "custom_tool_call_output"):
                out = str(pl.get("output", ""))
                if re.search(r"(?:Exit code:\s*[1-9]|\"exit_code\":\s*[1-9])", out):
                    m.tool_errors += 1
    return m


def discover_logs(host: str, custom_path: str | None) -> list[tuple[str, Path]]:
    home = Path.home()
    found: list[tuple[str, Path]] = []
    if custom_path:
        p = Path(custom_path).expanduser()
        files = [p] if p.is_file() else sorted(p.rglob("*.jsonl"))
        inferred = host if host != "all" else "antigravity"
        return [(inferred, f) for f in files if f.name != "transcript_full.jsonl"]

    if host in ("all", "antigravity"):
        root = home / ".gemini" / "antigravity" / "brain"
        if root.is_dir():
            for p in root.glob("*/.system_generated/logs/transcript.jsonl"):
                found.append(("antigravity", p))
    if host in ("all", "claude"):
        root = home / ".claude" / "projects"
        if root.is_dir():
            for p in root.glob("*/*.jsonl"):
                found.append(("claude", p))
    if host in ("all", "codex"):
        root = home / ".codex" / "sessions"
        if root.is_dir():
            for p in root.rglob("*.jsonl"):
                found.append(("codex", p))
    return found


def main() -> int:
    parser = argparse.ArgumentParser(description="只读扫描本地 AI 会话轨迹中的高摩擦 CoT/工具信号（用于个人离线 RSI 复盘）")
    parser.add_argument("--host", choices=("all", "antigravity", "claude", "codex"), default="all")
    parser.add_argument("--path", help="自定义单个 .jsonl 文件或目录路径")
    parser.add_argument("--days", type=int, default=7, help="仅扫描最近 N 天修改过的会话（默认 7，0 表示不限）")
    parser.add_argument("--top", type=int, default=10, help="输出摩擦分最高的 Top N 会话（默认 10）")
    parser.add_argument("--snippets", action="store_true", help="附带自动脱敏的短命中片段（默认关闭，仅输出计数）")
    parser.add_argument("--json", action="store_true", help="以 JSON 输出结果")
    args = parser.parse_args()

    cutoff = 0.0
    if args.days > 0:
        cutoff = (datetime.now(timezone.utc) - timedelta(days=args.days)).timestamp()

    parsers = {"antigravity": parse_antigravity, "claude": parse_claude, "codex": parse_codex}
    results: list[SessionMetrics] = []
    for h, p in discover_logs(args.host, args.path):
        try:
            if cutoff and p.stat().st_mtime < cutoff:
                continue
            results.append(parsers[h](p, args.snippets))
        except OSError:
            continue

    results.sort(key=lambda item: (item.score, item.mtime), reverse=True)
    top_items = [r for r in results if r.score > 0][: args.top]

    agg_hooks: Counter[str] = Counter()
    agg_churn: Counter[str] = Counter()
    for r in results:
        agg_hooks.update(r.hook_notifies)
        for fname, cnt in r.churn_files:
            agg_churn[fname] += cnt

    if args.json:
        payload = {
            "scanned_sessions": len(results),
            "days": args.days,
            "top_hooks": agg_hooks.most_common(10),
            "top_churn_files": agg_churn.most_common(10),
            "top_sessions": [
                {
                    "host": r.host,
                    "session_id": r.session_id,
                    "score": r.score,
                    "turns": r.turns,
                    "tool_calls": r.tool_calls,
                    "tool_errors": r.tool_errors,
                    "cot_shortcut": r.cot_shortcut,
                    "cot_implicit": r.cot_implicit,
                    "cot_backtrack": r.cot_backtrack,
                    "hook_blocks": r.hook_blocks,
                    "hook_notifies": dict(r.hook_notifies),
                    "churn_files": r.churn_files[:5],
                    "snippets": r.snippets,
                    "path": r.path,
                }
                for r in top_items
            ],
        }
        print(json.dumps(payload, ensure_ascii=False, indent=2))
        return 0

    print(f"=== 本地会话过程信号扫描（最近 {args.days} 天 | 共扫 {len(results)} 份 | 有摩擦 {sum(1 for r in results if r.score > 0)} 份）===")
    if agg_hooks:
        hooks_str = ", ".join(f"#{k}×{v}" for k, v in agg_hooks.most_common(8))
        print(f"高频 Hook 提醒: {hooks_str}")
    if agg_churn:
        churn_str = ", ".join(f"{k}×{v}" for k, v in agg_churn.most_common(8))
        print(f"高频反复编辑文件: {churn_str}")
    print()

    if not top_items:
        print("未检出显著摩擦信号。")
        return 0

    for idx, r in enumerate(top_items, 1):
        ts = datetime.fromtimestamp(r.mtime).strftime("%Y-%m-%d %H:%M")
        churn_txt = ", ".join(f"{f}×{c}" for f, c in r.churn_files[:3]) or "-"
        hook_txt = ", ".join(f"#{k}×{v}" for k, v in r.hook_notifies.most_common(3)) or "-"
        print(
            f"{idx:2d}. [{r.host}] {r.session_id[:16]} ({ts}) | score={r.score} "
            f"| err={r.tool_errors} shortcut={r.cot_shortcut} implicit={r.cot_implicit} "
            f"backtrack={r.cot_backtrack} tools={r.tool_calls}"
        )
        print(f"    反复编辑: {churn_txt} | Hook提醒: {hook_txt} | 拦截: {r.hook_blocks}")
        print(f"    日志: {r.path}")
        for sn in r.snippets:
            print(f"    片段: {sn}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
