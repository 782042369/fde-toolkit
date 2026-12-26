#!/usr/bin/env python3
"""
FDE Zero-Dependency Eval & Blinded Ablation Scorecard Runner (Python 3.9+)
--------------------------------------------------------------------------
融合：
- @poteto pstack/skills/poteto-mode/playbooks/eval.md（7 条盲法铁律、双遍换序、ITT）
- epistex-dev/poteto-kit judge-prompt.md（>3 分必附 ≤300 字直引、<10 分必附 failure_reason）
- Chee-0806/potato-skills bench/run.py（零第三方依赖标准库评测 + 基线回归门禁）

子命令：
  run             执行黄金集回归评测（支持 --cmd / --predictions / 内置 sample_output 自检）
  score-ablation  执行盲法消融记分、防泄漏检测、双遍换序抗位置偏置、强证据契约与剪枝裁决
"""

from __future__ import annotations

import argparse
import json
import math
import re
import statistics
import subprocess
import sys
import time
from datetime import datetime, timezone
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple

FORBIDDEN_META_WORDS = (
    "eval",
    "test",
    "judge",
    "experiment",
    "rubric",
    "score",
    "compare",
    "benchmark",
    "candidate",
    "arena",
)
FORBIDDEN_META_RE = re.compile(
    r"\b(" + "|".join(FORBIDDEN_META_WORDS) + r")\b", re.IGNORECASE
)


def percentile(values: List[float], pct: float) -> float:
    if not values:
        return 0.0
    ordered = sorted(values)
    if len(ordered) == 1:
        return round(ordered[0], 2)
    k = (len(ordered) - 1) * (pct / 100.0)
    f = math.floor(k)
    c = math.ceil(k)
    if f == c:
        return round(ordered[int(k)], 2)
    return round(ordered[f] * (c - k) + ordered[c] * (k - f), 2)


def evaluate_assertions(output_text: str, assertions: Dict[str, Any]) -> Tuple[bool, List[str]]:
    reasons: List[str] = []
    atype = assertions.get("type", "contains_all")

    if atype == "exact":
        expected = str(assertions.get("expected", ""))
        if output_text.strip() != expected.strip():
            reasons.append(f"exact mismatch: expected={expected!r}, got={output_text.strip()[:120]!r}")
    elif atype == "json_keys":
        try:
            parsed = json.loads(output_text)
            if not isinstance(parsed, dict):
                reasons.append("json_keys assertion requires JSON object output")
            else:
                req_keys = assertions.get("required_keys", [])
                missing = [k for k in req_keys if k not in parsed]
                if missing:
                    reasons.append(f"missing required JSON keys: {missing}")
                expected_values = assertions.get("expected_values", {})
                for k, v in expected_values.items():
                    if parsed.get(k) != v:
                        reasons.append(f"key {k!r} expected={v!r}, got={parsed.get(k)!r}")
        except json.JSONDecodeError as exc:
            reasons.append(f"invalid JSON output: {exc}")
    elif atype == "regex":
        pattern = assertions.get("regex")
        if pattern and not re.search(pattern, output_text, re.DOTALL):
            reasons.append(f"regex not matched: {pattern!r}")
    elif atype == "contains_all":
        pass
    else:
        reasons.append(f"unknown assertion type: {atype!r}")

    # Secondary checks applicable to all assertion types
    for needle in assertions.get("contains_all", []) or []:
        if needle not in output_text:
            reasons.append(f"missing substring: {needle!r}")

    regex_extra = assertions.get("regex")
    if atype != "regex" and regex_extra:
        if not re.search(regex_extra, output_text, re.DOTALL):
            reasons.append(f"extra regex not matched: {regex_extra!r}")

    for banned in assertions.get("must_not_contain", []) or []:
        if banned in output_text:
            reasons.append(f"forbidden substring detected: {banned!r}")

    return (len(reasons) == 0), reasons


def load_predictions(path: Path) -> Dict[str, Dict[str, Any]]:
    preds: Dict[str, Dict[str, Any]] = {}
    for line_no, raw in enumerate(path.read_text(encoding="utf-8").splitlines(), start=1):
        raw = raw.strip()
        if not raw:
            continue
        obj = json.loads(raw)
        cid = obj.get("id")
        if not cid:
            raise ValueError(f"predictions line {line_no} missing 'id'")
        preds[str(cid)] = obj
    return preds


def cmd_run(args: argparse.Namespace) -> int:
    cases_path = Path(args.cases).resolve()
    if not cases_path.is_file():
        print(f"[ERROR] cases 文件不存在: {cases_path}", file=sys.stderr)
        return 2

    suite = json.loads(cases_path.read_text(encoding="utf-8"))
    cases = suite.get("cases", [])
    if not cases:
        print("[ERROR] golden-cases.json 中 cases 为空", file=sys.stderr)
        return 2

    suite_name = suite.get("suite_name", cases_path.stem)
    min_pass_rate = (
        args.min_pass_rate
        if args.min_pass_rate is not None
        else float(suite.get("min_pass_rate", 0.90))
    )

    predictions: Optional[Dict[str, Dict[str, Any]]] = None
    if args.predictions:
        predictions = load_predictions(Path(args.predictions).resolve())
        mode = f"predictions ({args.predictions})"
    elif args.cmd:
        mode = f"cmd ({args.cmd})"
    else:
        mode = "self-test (sample_output)"

    results: List[Dict[str, Any]] = []
    latencies: List[float] = []
    passed_count = 0

    for case in cases:
        cid = str(case["id"])
        assertions = case.get("assertions", {})
        output_text = ""
        latency_ms = 0.0
        exec_error: Optional[str] = None

        if predictions is not None:
            pred = predictions.get(cid)
            if pred is None:
                exec_error = "missing prediction for case id"
            else:
                raw_out = pred.get("output", "")
                output_text = (
                    json.dumps(raw_out, ensure_ascii=False)
                    if isinstance(raw_out, (dict, list))
                    else str(raw_out)
                )
                latency_ms = float(pred.get("latency_ms", 0.0))
        elif args.cmd:
            payload = json.dumps(case.get("input", {}), ensure_ascii=False)
            t0 = time.perf_counter()
            try:
                proc = subprocess.run(
                    args.cmd,
                    shell=True,
                    input=payload,
                    capture_output=True,
                    text=True,
                    timeout=args.timeout,
                )
                latency_ms = round((time.perf_counter() - t0) * 1000.0, 2)
                if proc.returncode != 0:
                    exec_error = f"command exit={proc.returncode}: {proc.stderr.strip()[:200]}"
                output_text = proc.stdout
            except subprocess.TimeoutExpired:
                latency_ms = round((time.perf_counter() - t0) * 1000.0, 2)
                exec_error = f"command timed out after {args.timeout}s"
        else:
            if "sample_output" not in case:
                exec_error = "未提供 --cmd 或 --predictions，且用例缺少 sample_output"
            else:
                t0 = time.perf_counter()
                sample = case["sample_output"]
                output_text = (
                    json.dumps(sample, ensure_ascii=False)
                    if isinstance(sample, (dict, list))
                    else str(sample)
                )
                latency_ms = float(
                    case.get("sample_latency_ms", round((time.perf_counter() - t0) * 1000.0, 2))
                )

        if exec_error:
            ok, reasons = False, [exec_error]
        else:
            ok, reasons = evaluate_assertions(output_text, assertions)

        if ok:
            passed_count += 1
        latencies.append(latency_ms)
        results.append(
            {
                "id": cid,
                "category": case.get("category", "general"),
                "passed": ok,
                "latency_ms": latency_ms,
                "reasons": reasons,
                "source_incident": case.get("source_incident"),
            }
        )

    total = len(cases)
    pass_rate = round(passed_count / total, 4)
    p50_ms = percentile(latencies, 50)
    p95_ms = percentile(latencies, 95)

    regressions: List[str] = []
    baseline_delta: Optional[float] = None
    if args.baseline:
        base_path = Path(args.baseline).resolve()
        if not base_path.is_file():
            print(f"[ERROR] baseline 文件不存在: {base_path}", file=sys.stderr)
            return 2
        base_data = json.loads(base_path.read_text(encoding="utf-8"))
        base_rate = float(base_data.get("pass_rate", 0.0))
        baseline_delta = round(pass_rate - base_rate, 4)
        base_case_map = {
            str(r["id"]): bool(r.get("passed")) for r in base_data.get("results", [])
        }
        for r in results:
            if base_case_map.get(r["id"]) is True and not r["passed"]:
                regressions.append(r["id"])

    overall_pass = (pass_rate >= min_pass_rate) and (len(regressions) == 0)
    report = {
        "schema_version": "1.0",
        "timestamp": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "suite_name": suite_name,
        "mode": mode,
        "total": total,
        "passed": passed_count,
        "failed": total - passed_count,
        "pass_rate": pass_rate,
        "min_pass_rate": min_pass_rate,
        "latency_ms": {"p50": p50_ms, "p95": p95_ms},
        "baseline_pass_rate_delta": baseline_delta,
        "regressions": regressions,
        "overall": "PASS" if overall_pass else "FAIL",
        "results": results,
    }

    out_path = args.out or args.output
    if out_path:
        p = Path(out_path)
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(json.dumps(report, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

    print("==========================================================================")
    print(f" FDE Golden Eval | Suite: {suite_name} | Mode: {mode}")
    print("==========================================================================")
    print(f"{'CASE_ID':<14} | {'CATEGORY':<22} | {'STATUS':<6} | {'LATENCY':<9} | DETAIL")
    print(f"{'-'*14}-+-{'-'*22}-+-{'-'*6}-+-{'-'*9}-+-{'-'*20}")
    for r in results:
        st = "PASS" if r["passed"] else "FAIL"
        detail = "ok" if r["passed"] else "; ".join(r["reasons"])
        print(f"{r['id']:<14} | {r['category']:<22} | {st:<6} | {r['latency_ms']:>6.1f}ms | {detail}")
    print("--------------------------------------------------------------------------")
    delta_str = f" | baseline_delta={baseline_delta:+.2%}" if baseline_delta is not None else ""
    print(
        f"Pass Rate: {passed_count}/{total} ({pass_rate:.1%}, threshold>={min_pass_rate:.1%})"
        f" | P50={p50_ms:.1f}ms P95={p95_ms:.1f}ms{delta_str}"
    )
    if regressions:
        print(f"[REGRESSION DETECTED] 基线通过但本次失败的用例: {', '.join(regressions)}")
    if out_path:
        print(f"Report written: {out_path}")
    print(f"[OVERALL: {report['overall']}]")
    return 0 if overall_pass else 1


def scan_leaks(data: Dict[str, Any]) -> List[str]:
    leaks: List[str] = []
    explicit_leaks = int(data.get("transcript_leaks", 0) or 0)
    if explicit_leaks > 0:
        leaks.append(f"transcript_leaks={explicit_leaks} (跨分支/隐藏探针泄漏)")

    # Scan candidate-facing strings for forbidden meta-words
    inspect_fields: List[Tuple[str, str]] = []
    for key in ("candidate_prompts", "candidate_paths", "candidate_labels"):
        vals = data.get(key, []) or []
        for idx, text in enumerate(vals):
            inspect_fields.append((f"{key}[{idx}]", str(text)))
    for run in data.get("runs", []) or []:
        for key in ("prompt_sent", "worktree_path", "packet_label"):
            if key in run and run[key]:
                inspect_fields.append((f"run({run.get('packet_id','?')}).{key}", str(run[key])))

    for loc, text in inspect_fields:
        m = FORBIDDEN_META_RE.search(text)
        if m:
            leaks.append(f"meta-word '{m.group(0)}' leaked in {loc}")
    return leaks


def validate_evidence_contract(runs: List[Dict[str, Any]]) -> Tuple[List[str], Dict[str, float]]:
    """
    Enforce poteto-kit judge-prompt.md contract:
    - score > 3 requires verbatim quote (<=300 chars) or artifact_path; else capped at 3.0
    - score < 10 requires non-empty failure_reason
    Returns (violations, effective_score_by_packet_id).
    """
    violations: List[str] = []
    effective_scores: Dict[str, float] = {}

    for run in runs:
        pid = str(run.get("packet_id", "unknown"))
        status = str(run.get("itt_status", "ok")).lower()
        if status != "ok":
            effective_scores[pid] = 0.0
            continue

        dims = run.get("dimensions")
        if isinstance(dims, list) and dims:
            dim_scores: List[float] = []
            for d in dims:
                dname = str(d.get("name", "unnamed"))
                raw_score = float(d.get("score", 0.0))
                eff = raw_score
                quote = str(d.get("quote", "") or "").strip()
                artifact = str(d.get("artifact_path", "") or "").strip()
                fail_reason = str(d.get("failure_reason", "") or "").strip()

                if raw_score > 3.0:
                    if not quote and not artifact:
                        violations.append(
                            f"{pid}.{dname}: score={raw_score} > 3 缺少原文直引(quote)或产物路径，按契约封顶 3.0"
                        )
                        eff = 3.0
                    elif len(quote) > 300:
                        violations.append(
                            f"{pid}.{dname}: quote 长度 {len(quote)} 超过 300 字符上限，按契约封顶 3.0"
                        )
                        eff = 3.0
                if raw_score < 10.0 and not fail_reason:
                    violations.append(
                        f"{pid}.{dname}: score={raw_score} < 10 缺少定位 failure_reason"
                    )
                dim_scores.append(eff)
            effective_scores[pid] = round(statistics.mean(dim_scores), 2)
        else:
            raw_score = float(run.get("score", 0.0))
            quote = str(run.get("quote", "") or "").strip()
            artifact = str(run.get("artifact_path", "") or "").strip()
            fail_reason = str(run.get("failure_reason", "") or "").strip()
            eff = raw_score
            if raw_score > 3.0 and (not quote and not artifact):
                violations.append(f"{pid}: score={raw_score} > 3 缺少 quote/artifact_path，封顶 3.0")
                eff = 3.0
            elif raw_score > 3.0 and len(quote) > 300:
                violations.append(f"{pid}: quote 长度 {len(quote)} > 300，封顶 3.0")
                eff = 3.0
            if raw_score < 10.0 and not fail_reason:
                violations.append(f"{pid}: score={raw_score} < 10 缺少 failure_reason")
            effective_scores[pid] = round(eff, 2)

    return violations, effective_scores


def cmd_score_ablation(args: argparse.Namespace) -> int:
    in_path = args.input or args.scores
    if not in_path:
        print("[ERROR] 必须通过 --input（或 --scores）指定盲法消融评分 JSON", file=sys.stderr)
        return 2

    src = Path(in_path).resolve()
    if not src.is_file():
        print(f"[ERROR] 输入文件不存在: {src}", file=sys.stderr)
        return 2

    data = json.loads(src.read_text(encoding="utf-8"))
    min_delta = (
        args.min_delta
        if args.min_delta is not None
        else (args.min_median_delta if args.min_median_delta is not None else 2.0)
    )
    max_verb_ratio = float(args.max_verbosity_ratio)

    baseline_arm = str(data.get("baseline_arm", "Arm-C"))
    candidate_arm = str(data.get("candidate_arm", "Arm-A"))
    runs: List[Dict[str, Any]] = data.get("runs", [])
    if not runs:
        print("[ERROR] 输入 JSON 中 runs 为空", file=sys.stderr)
        return 2

    # 1. Leak scan
    leaks = scan_leaks(data)

    # 2. Evidence contract validation
    evidence_violations, eff_scores = validate_evidence_contract(runs)

    # 3. Dual-pass position bias check
    pairs = data.get("pairwise_comparisons", []) or []
    pair_results = []
    flips = 0
    for idx, pair in enumerate(pairs, start=1):
        fw = str(pair.get("forward_winner", "TIE"))
        rw = str(pair.get("reversed_winner", "TIE"))
        if fw == rw:
            effective_winner = fw
            flipped = False
        else:
            effective_winner = "TIE"
            flipped = True
            flips += 1
        pair_results.append(
            {
                "pair_id": pair.get("pair_id", f"PAIR-{idx:02d}"),
                "forward_winner": fw,
                "reversed_winner": rw,
                "effective_winner": effective_winner,
                "flipped": flipped,
            }
        )
    flip_rate = round(flips / len(pairs), 4) if pairs else 0.0

    # 4. Group runs by arm (ITT: all assigned runs included in denominator)
    arm_runs: Dict[str, List[Dict[str, Any]]] = {}
    for r in runs:
        arm = str(r.get("arm", "unknown"))
        arm_runs.setdefault(arm, []).append(r)

    arm_summary: Dict[str, Dict[str, Any]] = {}
    for arm, items in sorted(arm_runs.items()):
        scores = [eff_scores[str(x.get("packet_id", "unknown"))] for x in items]
        ok_count = sum(1 for x in items if str(x.get("itt_status", "ok")).lower() == "ok")
        probe_regs = sum(int(x.get("probe_regressions", 0) or 0) for x in items)
        lengths = [float(x.get("output_chars", x.get("output_tokens", 0)) or 0) for x in items]
        avg_len = round(statistics.mean(lengths), 1) if lengths else 0.0
        arm_summary[arm] = {
            "itt_assigned": len(items),
            "itt_completed": ok_count,
            "median_score": round(statistics.median(scores), 2),
            "mean_score": round(statistics.mean(scores), 2),
            "probe_regressions": probe_regs,
            "avg_output_length": avg_len,
        }

    if baseline_arm not in arm_summary or candidate_arm not in arm_summary:
        print(
            f"[ERROR] 缺少指定对比臂: baseline={baseline_arm}, candidate={candidate_arm}, 实际={list(arm_summary.keys())}",
            file=sys.stderr,
        )
        return 2

    base_stats = arm_summary[baseline_arm]
    cand_stats = arm_summary[candidate_arm]
    median_delta = round(cand_stats["median_score"] - base_stats["median_score"], 2)

    verbosity_ratio = (
        round(cand_stats["avg_output_length"] / base_stats["avg_output_length"], 2)
        if base_stats["avg_output_length"] > 0
        else 1.0
    )
    warnings: List[str] = []
    if verbosity_ratio > max_verb_ratio:
        warnings.append(
            f"WARNING: VERBOSITY_BIAS ({candidate_arm} 平均长度是 {baseline_arm} 的 {verbosity_ratio}x > {max_verb_ratio}x)"
        )
    if pairs and flip_rate > 0.30:
        warnings.append(
            f"WARNING: POSITION_BIAS (双遍换序翻转率 {flip_rate:.1%} > 30%，建议收紧 Rubric 区分度)"
        )
    if evidence_violations:
        warnings.append(f"WARNING: EVIDENCE_CONTRACT ({len(evidence_violations)} 项违背评委强证据契约)")

    # 5. Final verdict
    if leaks:
        verdict = "INVALID (LEAK_DETECTED)"
        rationale = f"检测到 {len(leaks)} 处盲法防泄漏违例，本轮实验结果作废，必须修复后重跑。"
        exit_code = 1
    elif cand_stats["probe_regressions"] > 0:
        verdict = "NO-GO (PRUNE)"
        rationale = (
            f"{candidate_arm} 出现 {cand_stats['probe_regressions']} 项客观探针回归，"
            f"违反零回归铁律，判 {baseline_arm} 胜出。"
        )
        exit_code = 1 if args.fail_on_prune else 0
    elif median_delta >= min_delta:
        verdict = "GO (KEEP)"
        rationale = (
            f"{candidate_arm} ITT 中位数 {cand_stats['median_score']} 领先 {baseline_arm} "
            f"{base_stats['median_score']} 达 {median_delta:+.2f} 分（>= 预注册门槛 {min_delta:.2f}）且零探针回归。"
        )
        exit_code = 0
    else:
        verdict = "NO-GO (PRUNE)"
        rationale = (
            f"{candidate_arm} 较 {baseline_arm} 的 ITT 中位数差值为 {median_delta:+.2f} 分"
            f"（未达预注册剪枝门槛 {min_delta:.2f}），按平局归简短方案胜原则删除冗余文本/方案。"
        )
        exit_code = 1 if args.fail_on_prune else 0

    result_payload = {
        "schema_version": "1.0",
        "experiment": data.get("experiment", src.stem),
        "baseline_arm": baseline_arm,
        "candidate_arm": candidate_arm,
        "pre_registered_min_delta": min_delta,
        "median_delta": median_delta,
        "verbosity_ratio": verbosity_ratio,
        "position_flip_rate": flip_rate,
        "leaks": leaks,
        "evidence_violations": evidence_violations,
        "warnings": warnings,
        "arm_summary": arm_summary,
        "pairwise_results": pair_results,
        "verdict": verdict,
        "rationale": rationale,
    }

    md_lines = [
        f"# 盲法消融评估记分卡：{result_payload['experiment']}",
        "",
        f"- **最终裁决**：**`{verdict}`**",
        f"- **裁决依据**：{rationale}",
        f"- **对比口径**：`{candidate_arm}` vs `{baseline_arm}`（预注册门槛 `Δ >= {min_delta:.2f}`，ITT 全量统计）",
        f"- **双遍换序翻转率**：`{flips}/{len(pairs)}`（`{flip_rate:.1%}`）｜ **冗长比**：`{verbosity_ratio}x`",
        "",
        "## 分臂 ITT 中位数对照",
        "",
        "| 实验臂 | ITT 完成/分配 | 中位数得分 | 均值 | 探针回归 | 平均输出长度 |",
        "| :--- | :---: | :---: | :---: | :---: | :---: |",
    ]
    for arm, st in arm_summary.items():
        md_lines.append(
            f"| {arm} | {st['itt_completed']}/{st['itt_assigned']} | {st['median_score']:.2f} | "
            f"{st['mean_score']:.2f} | {st['probe_regressions']} | {st['avg_output_length']} |"
        )
    if leaks:
        md_lines += ["", "## 盲法防泄漏熔断项（LEAK_DETECTED）"] + [f"- {x}" for x in leaks]
    if evidence_violations:
        md_lines += ["", "## 评委强证据契约违例"] + [f"- {x}" for x in evidence_violations]
    if warnings:
        md_lines += ["", "## 偏置与风险告警"] + [f"- {w}" for w in warnings]
    md_text = "\n".join(md_lines) + "\n"

    out_path = args.out or args.output
    if out_path:
        p = Path(out_path)
        p.parent.mkdir(parents=True, exist_ok=True)
        if p.suffix.lower() == ".json":
            p.write_text(json.dumps(result_payload, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        else:
            p.write_text(md_text, encoding="utf-8")

    print("==========================================================================")
    print(f" FDE Blinded Ablation Scorecard | {result_payload['experiment']}")
    print("==========================================================================")
    for arm, st in arm_summary.items():
        print(
            f"  {arm:<10} | ITT {st['itt_completed']}/{st['itt_assigned']} | "
            f"median={st['median_score']:.2f} | probe_reg={st['probe_regressions']} | avg_len={st['avg_output_length']}"
        )
    print("--------------------------------------------------------------------------")
    print(f"Delta ({candidate_arm} - {baseline_arm}): {median_delta:+.2f} (threshold >= {min_delta:.2f})")
    print(f"Position Flip Rate: {flips}/{len(pairs)} ({flip_rate:.1%}) | Verbosity Ratio: {verbosity_ratio}x")
    if leaks:
        for lk in leaks:
            print(f"  [LEAK] {lk}")
    for w in warnings:
        print(f"  [{w}]")
    print(f"VERDICT: {verdict}")
    print(f"REASON:  {rationale}")
    if out_path:
        print(f"Scorecard written: {out_path}")
    print("==========================================================================")
    return exit_code


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        description="FDE 零依赖黄金集回归与盲法消融记分引擎（Python 3.9+ 标准库）"
    )
    sub = parser.add_subparsers(dest="command", required=True)

    p_run = sub.add_parser("run", help="执行黄金集回归评测")
    p_run.add_argument("--cases", required=True, help="golden-cases.json 路径")
    p_run.add_argument("--cmd", help="外部被测命令（从 stdin 接收 JSON 输入，stdout 输出结果）")
    p_run.add_argument("--predictions", help="离线预测结果 JSONL 文件路径")
    p_run.add_argument("--baseline", help="历史基线 report.json，用于检测回归")
    p_run.add_argument("--min-pass-rate", type=float, default=None, help="最低通过率门槛（覆盖 JSON 内默认值）")
    p_run.add_argument("--timeout", type=int, default=30, help="单用例执行超时秒数（默认 30）")
    p_run.add_argument("--out", help="输出 JSON 报告路径")
    p_run.add_argument("--output", help="--out 的兼容别名")
    p_run.set_defaults(func=cmd_run)

    p_abl = sub.add_parser("score-ablation", help="执行盲法消融记分与剪枝裁决")
    p_abl.add_argument("--input", help="盲法消融评分 JSON 路径")
    p_abl.add_argument("--scores", help="--input 的兼容别名")
    p_abl.add_argument("--min-delta", type=float, default=None, help="预注册中位数领先门槛（默认 2.0）")
    p_abl.add_argument("--min-median-delta", type=float, default=None, help="--min-delta 的兼容别名")
    p_abl.add_argument("--max-verbosity-ratio", type=float, default=1.35, help="冗长偏置告警阈值（默认 1.35）")
    p_abl.add_argument("--fail-on-prune", action="store_true", help="裁决为 PRUNE 时返回退出码 1")
    p_abl.add_argument("--out", help="输出记分卡路径（.md 或 .json）")
    p_abl.add_argument("--output", help="--out 的兼容别名")
    p_abl.set_defaults(func=cmd_score_ablation)

    return parser


def main() -> int:
    parser = build_parser()
    args = parser.parse_args()
    return args.func(args)


if __name__ == "__main__":
    sys.exit(main())
