#!/usr/bin/env python3
"""
FDE Anti-Tamper Feature List Validator, Cold Archiver & Dispatch Helper (Python 3.9+)
-------------------------------------------------------------------------------------
融合：
- Anthropic (2025-11) feature_list.json 防篡改验收账本（抗 Agent 偷删/放宽验收标准）
- Stripe Minions / superpowers / noodle 确定性依赖就绪调度（--next）
- 防膨胀冷归档（--archive / --archive-change <slug>）：已验证 passing 项按季度入 .fde/archive/，
  防作弊 Diff 自动识别合法冷归档并继续硬拦未完成项偷删或归档篡改。
"""

from __future__ import annotations

import argparse
import json
import os
import re
import shutil
import subprocess
import sys
from datetime import datetime, timezone
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple

VALID_ZONES = {"red", "yellow", "green"}
VALID_PRIORITIES = {"P0", "P1", "P2"}
VALID_STATUSES = {"todo", "in_progress", "passing", "blocked"}
PRIORITY_ORDER = {"P0": 0, "P1": 1, "P2": 2}
INVALID_PATCH_IDS = {"", "unverified", "pending", "tbd", "none"}


def has_valid_evidence(feat: Dict[str, Any]) -> Tuple[bool, List[str]]:
    reasons: List[str] = []
    pid = str(feat.get("verified_patch_id", "") or "").strip()
    ev = feat.get("evidence", "")
    ev_ok = (isinstance(ev, str) and bool(ev.strip())) or (isinstance(ev, list) and len(ev) > 0)
    if pid.lower() in INVALID_PATCH_IDS:
        reasons.append(f"`verified_patch_id` 为空或无效 ({pid!r})")
    if not ev_ok:
        reasons.append("`evidence` 为空")
    return (len(reasons) == 0), reasons


def load_json_file(path: Path) -> Dict[str, Any]:
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
    except Exception as exc:
        raise ValueError(f"无法解析 JSON 文件 {path}: {exc}") from exc
    if not isinstance(data, dict):
        raise ValueError(f"{path} 顶层必须是 JSON 对象")
    return data


def load_archived_features(archive_dir: Path) -> Dict[str, Dict[str, Any]]:
    """Load all archived features from <archive_dir>/feature-list-*.json."""
    archived: Dict[str, Dict[str, Any]] = {}
    if not archive_dir.is_dir():
        return archived
    for jf in sorted(archive_dir.glob("feature-list-*.json")):
        try:
            data = load_json_file(jf)
        except ValueError:
            continue
        feats = data.get("features", [])
        if not isinstance(feats, list):
            continue
        for feat in feats:
            if isinstance(feat, dict):
                fid = str(feat.get("id", "")).strip()
                if fid:
                    archived[fid] = feat
    return archived


def load_git_base_json(file_path: Path, base_ref: str) -> Optional[Dict[str, Any]]:
    try:
        repo_root = subprocess.check_output(
            ["git", "rev-parse", "--show-toplevel"],
            cwd=str(file_path.parent),
            text=True,
            stderr=subprocess.DEVNULL,
        ).strip()
        rel_path = os.path.relpath(str(file_path.resolve()), repo_root).replace("\\", "/")
        raw = subprocess.check_output(
            ["git", "show", f"{base_ref}:{rel_path}"],
            cwd=repo_root,
            text=True,
            stderr=subprocess.DEVNULL,
        )
        return json.loads(raw)
    except subprocess.CalledProcessError:
        return None
    except json.JSONDecodeError as exc:
        raise ValueError(f"基线 {base_ref} 中的 feature-list.json 无法解析: {exc}") from exc


def detect_dependency_cycle(dep_map: Dict[str, List[str]]) -> Optional[List[str]]:
    state: Dict[str, int] = {}
    stack: List[str] = []

    def dfs(node: str) -> Optional[List[str]]:
        state[node] = 1
        stack.append(node)
        for nxt in dep_map.get(node, []):
            if nxt not in dep_map:
                continue
            st = state.get(nxt, 0)
            if st == 1:
                idx = stack.index(nxt)
                return stack[idx:] + [nxt]
            if st == 0:
                cyc = dfs(nxt)
                if cyc:
                    return cyc
        stack.pop()
        state[node] = 2
        return None

    for nid in dep_map:
        if state.get(nid, 0) == 0:
            cyc = dfs(nid)
            if cyc:
                return cyc
    return None


def validate_schema_and_evidence(
    data: Dict[str, Any], archived_map: Dict[str, Dict[str, Any]]
) -> Tuple[List[str], Dict[str, Dict[str, Any]]]:
    errors: List[str] = []
    feature_map: Dict[str, Dict[str, Any]] = {}

    if not data.get("project") or not isinstance(data.get("project"), str):
        errors.append("顶层缺少非空字符串字段 `project`。")

    features = data.get("features")
    if not isinstance(features, list):
        errors.append("顶层 `features` 必须为数组。")
        return errors, feature_map
    if len(features) == 0 and not archived_map:
        errors.append("顶层 `features` 为空且 `.fde/archive/` 中无已归档特性。")
        return errors, feature_map

    dep_map: Dict[str, List[str]] = {}
    for idx, feat in enumerate(features):
        if not isinstance(feat, dict):
            errors.append(f"features[{idx}] 必须是 JSON 对象。")
            continue

        fid = str(feat.get("id", "")).strip()
        if not fid:
            errors.append(f"features[{idx}] 缺少非空 `id`。")
            continue
        if fid in feature_map:
            errors.append(f"特性 ID 重复: `{fid}`。")
            continue
        feature_map[fid] = feat

        if not str(feat.get("title", "")).strip():
            errors.append(f"{fid}: 缺少非空 `title`。")

        zone = feat.get("zone")
        if zone not in VALID_ZONES:
            errors.append(f"{fid}: `zone` 无效 ({zone!r})，仅允许 {sorted(VALID_ZONES)}。")

        priority = feat.get("priority")
        if priority not in VALID_PRIORITIES:
            errors.append(f"{fid}: `priority` 无效 ({priority!r})，仅允许 {sorted(VALID_PRIORITIES)}。")

        status = feat.get("status")
        if status not in VALID_STATUSES:
            errors.append(f"{fid}: `status` 无效 ({status!r})，仅允许 {sorted(VALID_STATUSES)}。")

        if not isinstance(feat.get("locked"), bool):
            errors.append(f"{fid}: `locked` 必须为布尔值 (true/false)。")

        ac = feat.get("acceptance_criteria")
        if not isinstance(ac, list) or len(ac) == 0 or any(not str(x).strip() for x in ac):
            errors.append(f"{fid}: `acceptance_criteria` 必须为非空字符串数组。")

        if not str(feat.get("verify_cmd", "")).strip():
            errors.append(f"{fid}: 缺少非空 `verify_cmd`。")

        deps = feat.get("depends_on", [])
        if not isinstance(deps, list):
            errors.append(f"{fid}: `depends_on` 必须为数组。")
            deps = []
        dep_map[fid] = [str(d) for d in deps]

        rulings = feat.get("rulings", [])
        if not isinstance(rulings, list):
            errors.append(f"{fid}: `rulings` 必须为数组。")

        if status == "passing":
            ev_ok, ev_reasons = has_valid_evidence(feat)
            if not ev_ok:
                errors.append(
                    f"{fid}: [PASSING_WITHOUT_EVIDENCE] status='passing' 但 {'、'.join(ev_reasons)}，严禁无实证自填通过！"
                )

    for fid, deps in dep_map.items():
        for d in deps:
            if d == fid:
                errors.append(f"{fid}: `depends_on` 不可依赖自身。")
            elif d in feature_map:
                continue
            elif d in archived_map:
                af = archived_map[d]
                ev_ok, _ = has_valid_evidence(af)
                if af.get("status") != "passing" or not ev_ok:
                    errors.append(
                        f"{fid}: `depends_on` 引用的归档特性 `{d}` 状态非有效 passing。"
                    )
            else:
                errors.append(f"{fid}: `depends_on` 引用了不存在的特性 ID `{d}`。")

    cycle = detect_dependency_cycle(dep_map)
    if cycle:
        errors.append(f"特性依赖图存在循环依赖: {' -> '.join(cycle)}。")

    return errors, feature_map


def validate_anti_tamper(
    base_data: Dict[str, Any],
    cur_map: Dict[str, Dict[str, Any]],
    archived_map: Dict[str, Dict[str, Any]],
) -> Tuple[List[str], List[str]]:
    """
    Return (errors, legitimately_archived_ids).
    Allows disappearance of a locked feature from active feature-list.json ONLY when:
      1. In base, it was already status=='passing' with valid verified_patch_id & evidence;
      2. It exists intact in .fde/archive/feature-list-*.json with identical locked/criteria/verify_cmd/patch_id/evidence.
    """
    errors: List[str] = []
    legit_archived: List[str] = []
    base_features = base_data.get("features", [])
    if not isinstance(base_features, list):
        return errors, legit_archived

    for bfeat in base_features:
        if not isinstance(bfeat, dict):
            continue
        fid = str(bfeat.get("id", "")).strip()
        if not fid or not bfeat.get("locked", False):
            continue

        cfeat = cur_map.get(fid)
        if cfeat is None:
            afeat = archived_map.get(fid)
            base_ev_ok, _ = has_valid_evidence(bfeat)
            if afeat is None:
                errors.append(
                    f"{fid}: [LOCKED_FEATURE_DELETED] 严禁静默删除已锁定 (`locked: true`) 特性！"
                    " 若确需变更规格，请走独立治理 PR 并加 `--allow-spec-edit` / `governance-allowed` 标签。"
                )
                continue

            if bfeat.get("status") != "passing" or not base_ev_ok:
                errors.append(
                    f"{fid}: [ILLEGAL_ARCHIVE_NON_PASSING] 基线中该特性状态为 {bfeat.get('status')!r}（非带完整证据的 passing），"
                    "严禁通过塞入 `.fde/archive/` 绕过未完成特性！"
                )
                continue

            tamper_diffs = []
            if afeat.get("status") != "passing":
                tamper_diffs.append("status!=passing")
            if afeat.get("locked") is not True:
                tamper_diffs.append("locked!=true")
            if afeat.get("acceptance_criteria") != bfeat.get("acceptance_criteria"):
                tamper_diffs.append("acceptance_criteria 被篡改")
            if str(afeat.get("verify_cmd", "")).strip() != str(bfeat.get("verify_cmd", "")).strip():
                tamper_diffs.append("verify_cmd 被篡改")
            if str(afeat.get("verified_patch_id", "")).strip() != str(bfeat.get("verified_patch_id", "")).strip():
                tamper_diffs.append("verified_patch_id 被篡改")
            if afeat.get("evidence") != bfeat.get("evidence"):
                tamper_diffs.append("evidence 被篡改")

            if tamper_diffs:
                errors.append(
                    f"{fid}: [ARCHIVED_FEATURE_TAMPERED] 归档副本与基线不一致（{', '.join(tamper_diffs)}），已硬拦截！"
                )
            else:
                legit_archived.append(fid)
            continue

        if cfeat.get("locked") is not True:
            errors.append(
                f"{fid}: [LOCKED_FLAG_REMOVED] 严禁将已锁定特性的 `locked` 改为 false！"
            )

        if cfeat.get("acceptance_criteria") != bfeat.get("acceptance_criteria"):
            errors.append(
                f"{fid}: [LOCKED_ACCEPTANCE_CRITERIA_MODIFIED] 严禁修改或削弱已锁定特性的 `acceptance_criteria`！"
            )

        if str(cfeat.get("verify_cmd", "")).strip() != str(bfeat.get("verify_cmd", "")).strip():
            errors.append(
                f"{fid}: [LOCKED_VERIFY_CMD_MODIFIED] 严禁修改已锁定特性的 `verify_cmd`"
                f"（基线: {bfeat.get('verify_cmd')!r} -> 当前: {cfeat.get('verify_cmd')!r}）！"
            )

    return errors, legit_archived


def find_ready_features(
    feature_map: Dict[str, Dict[str, Any]], archived_map: Dict[str, Dict[str, Any]]
) -> List[Dict[str, Any]]:
    ready: List[Dict[str, Any]] = []
    for feat in feature_map.values():
        if feat.get("status") != "todo":
            continue
        deps = feat.get("depends_on", []) or []
        all_met = True
        for d in deps:
            if d in feature_map:
                if feature_map[d].get("status") != "passing":
                    all_met = False
                    break
            elif d in archived_map:
                ev_ok, _ = has_valid_evidence(archived_map[d])
                if archived_map[d].get("status") != "passing" or not ev_ok:
                    all_met = False
                    break
            else:
                all_met = False
                break
        if all_met:
            ready.append(feat)
    ready.sort(key=lambda f: (PRIORITY_ORDER.get(str(f.get("priority", "P2")), 9), str(f.get("id", ""))))
    return ready


def cmd_archive_features(
    file_path: Path, archive_dir: Path, keep_recent: int, dry_run: bool, as_json: bool
) -> int:
    if keep_recent < 0:
        print("[ERROR] --keep-recent 不能为负数", file=sys.stderr)
        return 2

    data = load_json_file(file_path)
    archived_map = load_archived_features(archive_dir)
    errors, _ = validate_schema_and_evidence(data, archived_map)
    if errors:
        print(f"[FAIL] 归档前校验失败，请先修复 {file_path}：", file=sys.stderr)
        for err in errors:
            print(f"  - {err}", file=sys.stderr)
        return 1

    features: List[Dict[str, Any]] = data.get("features", [])
    eligible_indices: List[int] = []
    for idx, feat in enumerate(features):
        if feat.get("status") == "passing":
            ev_ok, _ = has_valid_evidence(feat)
            if ev_ok:
                eligible_indices.append(idx)

    if keep_recent > 0:
        to_archive_indices = eligible_indices[:-keep_recent] if len(eligible_indices) > keep_recent else []
    else:
        to_archive_indices = eligible_indices

    to_archive_set = set(to_archive_indices)
    to_archive = [features[i] for i in to_archive_indices]
    remaining = [f for i, f in enumerate(features) if i not in to_archive_set]

    now = datetime.now(timezone.utc)
    quarter = (now.month - 1) // 3 + 1
    quarter_label = f"{now.year}-Q{quarter}"
    archive_file = archive_dir / f"feature-list-{quarter_label}.json"
    archived_at = now.strftime("%Y-%m-%dT%H:%M:%SZ")

    if not to_archive:
        payload = {
            "ok": True,
            "dry_run": dry_run,
            "archived_count": 0,
            "remaining_count": len(remaining),
            "archive_file": str(archive_file),
            "archived_ids": [],
        }
        if as_json:
            print(json.dumps(payload, ensure_ascii=False, indent=2))
        else:
            print(f"[INFO] 无符合归档条件的 passing 特性（keep_recent={keep_recent}，活跃剩余 {len(remaining)} 项）。")
        return 0

    if not dry_run:
        archive_dir.mkdir(parents=True, exist_ok=True)
        if archive_file.is_file():
            archive_doc = load_json_file(archive_file)
            existing_list = archive_doc.get("features", [])
            if not isinstance(existing_list, list):
                existing_list = []
        else:
            archive_doc = {
                "schema_version": "1.0",
                "project": data.get("project", ""),
                "quarter": quarter_label,
                "features": [],
            }
            existing_list = []

        by_id: Dict[str, Dict[str, Any]] = {}
        order_ids: List[str] = []
        for item in existing_list:
            if isinstance(item, dict) and item.get("id"):
                iid = str(item["id"])
                by_id[iid] = item
                order_ids.append(iid)

        for feat in to_archive:
            fid = str(feat["id"])
            enriched = dict(feat)
            enriched["archived_at"] = archived_at
            if fid not in by_id:
                order_ids.append(fid)
            by_id[fid] = enriched

        archive_doc["features"] = [by_id[iid] for iid in order_ids]
        # 崩溃安全顺序：先写冷归档，再缩减活跃清单
        archive_file.write_text(json.dumps(archive_doc, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

        updated_active = dict(data)
        updated_active["features"] = remaining
        file_path.write_text(json.dumps(updated_active, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

    archived_ids = [str(f["id"]) for f in to_archive]
    payload = {
        "ok": True,
        "dry_run": dry_run,
        "archived_count": len(to_archive),
        "remaining_count": len(remaining),
        "archive_file": str(archive_file),
        "archived_ids": archived_ids,
    }
    if as_json:
        print(json.dumps(payload, ensure_ascii=False, indent=2))
    else:
        tag = "[DRY-RUN]" if dry_run else "[ARCHIVED]"
        print(
            f"{tag} 已{'计划' if dry_run else ''}归档 {len(to_archive)} 条 passing 特性 -> {archive_file}"
        )
        print(f"  归档 ID: {', '.join(archived_ids)}")
        print(f"  活跃清单剩余: {len(remaining)} 条（todo/in_progress/blocked 均原样保留）")
    return 0


def cmd_archive_change(
    fde_dir: Path, archive_dir: Path, slug: str, dry_run: bool, as_json: bool
) -> int:
    slug = slug.strip().rstrip("/")
    if not slug or "/" in slug or "\\" in slug or ".." in slug:
        print(f"[ERROR] 非法 change slug: {slug!r}（仅允许单级目录名）", file=sys.stderr)
        return 2

    src = fde_dir / "changes" / slug
    if not src.is_dir():
        print(f"[ERROR] 未找到待归档变更目录: {src}", file=sys.stderr)
        return 2

    m_ym = re.match(r"^(20\d{2}-(?:0[1-9]|1[0-2]))-", slug)
    ym = m_ym.group(1) if m_ym else datetime.now(timezone.utc).strftime("%Y-%m")
    dst = archive_dir / "changes" / ym / slug

    if dst.exists():
        print(f"[ERROR] 目标归档目录已存在，拒绝覆盖: {dst}", file=sys.stderr)
        return 1

    if not dry_run:
        dst.parent.mkdir(parents=True, exist_ok=True)
        shutil.move(str(src), str(dst))

    payload = {
        "ok": True,
        "dry_run": dry_run,
        "slug": slug,
        "source": str(src),
        "destination": str(dst),
    }
    if as_json:
        print(json.dumps(payload, ensure_ascii=False, indent=2))
    else:
        tag = "[DRY-RUN]" if dry_run else "[ARCHIVED]"
        print(f"{tag} 变更目录归档: {src} -> {dst}")
    return 0


def format_brief_lines(
    data: Dict[str, Any],
    feature_map: Dict[str, Dict[str, Any]],
    archived_map: Dict[str, Dict[str, Any]],
    file_path: Path,
) -> Tuple[List[str], Dict[str, Any]]:
    """Build a compact <=25 line session-pickup summary so agents avoid reading full JSON."""
    counts = {st: sum(1 for f in feature_map.values() if f.get("status") == st) for st in VALID_STATUSES}
    ready = find_ready_features(feature_map, archived_map)
    in_prog = [f for f in feature_map.values() if f.get("status") == "in_progress"]
    blocked = [f for f in feature_map.values() if f.get("status") == "blocked"]
    todos = [f for f in feature_map.values() if f.get("status") == "todo"]
    size_kb = round(file_path.stat().st_size / 1024.0, 1) if file_path.is_file() else 0.0

    bloat_reasons: List[str] = []
    if counts["passing"] > 10:
        bloat_reasons.append(f"活跃 passing={counts['passing']}(>10)")
    if size_kb > 15.0:
        bloat_reasons.append(f"文件体积={size_kb}KB(>15KB)")

    lines = [
        f"=== FDE Feature Brief ({data.get('project')}) | size={size_kb}KB ===",
        (
            f"Counts: passing={counts['passing']}  in_progress={counts['in_progress']}  "
            f"todo={counts['todo']} (ready={len(ready)})  blocked={counts['blocked']}  archived={len(archived_map)}"
        ),
    ]
    if in_prog:
        lines.append("In-Progress:")
        for f in in_prog[:5]:
            lines.append(f"  - {f['id']} [{f.get('priority')}/{f.get('zone')}] {f.get('title')}")
    if ready:
        lines.append("Ready Todo (top 5):")
        for f in ready[:5]:
            lk = "locked" if f.get("locked") else "unlocked"
            lines.append(f"  - {f['id']} [{f.get('priority')}/{f.get('zone')}/{lk}] {f.get('title')}")
    elif todos:
        lines.append("Waiting Todo (dependencies pending):")
        for f in todos[:5]:
            deps = ",".join(str(d) for d in (f.get("depends_on") or []))
            lines.append(f"  - {f['id']} (depends_on: {deps}) {f.get('title')}")
    if blocked:
        lines.append("Blocked:")
        for f in blocked[:5]:
            lines.append(f"  - {f['id']} {f.get('title')}")
    if not in_prog and not todos and not blocked:
        lines.append("Active Queue: 全部活跃特性均已 passing（建议视情况归档或开启下一里程碑）。")
    if bloat_reasons:
        lines.append(
            f"WARN [BLOAT]: {'、'.join(bloat_reasons)}，建议冷归档："
            f"python3 scripts/check-feature-list.py --file {file_path} --archive --dry-run"
        )

    payload = {
        "ok": True,
        "project": data.get("project"),
        "size_kb": size_kb,
        "counts": counts,
        "archived_count": len(archived_map),
        "in_progress": [{"id": f["id"], "title": f["title"], "zone": f["zone"]} for f in in_prog],
        "ready": [{"id": f["id"], "title": f["title"], "priority": f["priority"], "zone": f["zone"], "locked": f["locked"]} for f in ready],
        "blocked": [{"id": f["id"], "title": f["title"]} for f in blocked],
        "bloat_warnings": bloat_reasons,
    }
    return lines, payload


def main() -> int:
    parser = argparse.ArgumentParser(
        description="FDE 防篡改 feature-list.json 校验、冷归档与自主派发查询引擎（Python 3.9+ 零依赖）"
    )
    parser.add_argument(
        "--file",
        default=".fde/feature-list.json",
        help="feature-list.json 路径（默认 .fde/feature-list.json）",
    )
    parser.add_argument(
        "--archive-dir",
        default="",
        help="冷归档目录路径（默认 <feature-list 所在目录>/archive，即 .fde/archive）",
    )
    parser.add_argument(
        "--base",
        default="",
        help="Git 基线引用（如 HEAD 或 origin/main），启用已锁定特性防篡改 Diff 检查",
    )
    parser.add_argument(
        "--allow-spec-edit",
        action="store_true",
        help="显式放行合法规格变更（仅限独立治理 PR 或人类授权时使用）",
    )
    parser.add_argument(
        "--next",
        action="store_true",
        help="输出所有前置依赖已 passing（含冷归档 passing）的就绪 todo 特性列表",
    )
    parser.add_argument(
        "--brief",
        action="store_true",
        help="输出极简进度摘要（≤20 行，供新会话冷启动读取，避免把整份大 JSON 塞进上下文）",
    )
    parser.add_argument(
        "--archive",
        action="store_true",
        help="将已通过且证据完备的 passing 特性按季度冷归档至 .fde/archive/feature-list-YYYY-QN.json",
    )
    parser.add_argument(
        "--keep-recent",
        type=int,
        default=0,
        help="配合 --archive 使用：保留最近 N 条 passing 特性在活跃清单中（默认 0）",
    )
    parser.add_argument(
        "--archive-change",
        default="",
        help="将已完成的 .fde/changes/<slug> 移入 .fde/archive/changes/YYYY-MM/<slug>",
    )
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="配合 --archive 或 --archive-change 使用：仅预览不落盘",
    )
    parser.add_argument(
        "--json",
        action="store_true",
        help="以机器可读 JSON 格式输出结果",
    )
    args = parser.parse_args()

    file_path = Path(args.file)
    fde_dir = file_path.parent
    archive_dir = Path(args.archive_dir) if args.archive_dir else (fde_dir / "archive")

    if args.archive_change:
        return cmd_archive_change(fde_dir, archive_dir, args.archive_change, args.dry_run, args.json)

    if not file_path.is_file():
        msg = f"[ERROR] 未找到特性账本文件: {file_path}"
        if args.json:
            print(json.dumps({"ok": False, "errors": [msg]}, ensure_ascii=False, indent=2))
        else:
            print(msg, file=sys.stderr)
        return 2

    if args.archive:
        try:
            return cmd_archive_features(file_path, archive_dir, args.keep_recent, args.dry_run, args.json)
        except ValueError as exc:
            print(f"[ERROR] {exc}", file=sys.stderr)
            return 2

    try:
        data = load_json_file(file_path)
    except ValueError as exc:
        if args.json:
            print(json.dumps({"ok": False, "errors": [str(exc)]}, ensure_ascii=False, indent=2))
        else:
            print(f"[ERROR] {exc}", file=sys.stderr)
        return 2

    archived_map = load_archived_features(archive_dir)
    errors, feature_map = validate_schema_and_evidence(data, archived_map)

    base_checked = False
    legit_archived: List[str] = []
    if args.base and not args.allow_spec_edit and not errors:
        try:
            base_data = load_git_base_json(file_path, args.base)
            if base_data is not None:
                base_checked = True
                tamper_errs, legit_archived = validate_anti_tamper(base_data, feature_map, archived_map)
                errors.extend(tamper_errs)
        except ValueError as exc:
            errors.append(str(exc))

    if errors:
        if args.json:
            print(
                json.dumps(
                    {"ok": False, "file": str(file_path), "base_checked": base_checked, "errors": errors},
                    ensure_ascii=False,
                    indent=2,
                )
            )
        else:
            print(f"[FAIL] {file_path} 校验未通过（共 {len(errors)} 项违规）：", file=sys.stderr)
            for err in errors:
                print(f"  - {err}", file=sys.stderr)
        return 1

    ready = find_ready_features(feature_map, archived_map)
    counts = {st: sum(1 for f in feature_map.values() if f.get("status") == st) for st in VALID_STATUSES}

    if args.brief:
        brief_lines, brief_payload = format_brief_lines(data, feature_map, archived_map, file_path)
        if args.json:
            print(json.dumps(brief_payload, ensure_ascii=False, indent=2))
        else:
            print("\n".join(brief_lines))
        return 0

    if args.next:
        if args.json:
            print(
                json.dumps(
                    {
                        "ok": True,
                        "project": data.get("project"),
                        "counts": counts,
                        "archived_count": len(archived_map),
                        "ready_count": len(ready),
                        "ready_features": ready,
                    },
                    ensure_ascii=False,
                    indent=2,
                )
            )
        else:
            print(
                f"=== FDE Ready Features ({data.get('project')}) | "
                f"passing={counts['passing']} in_progress={counts['in_progress']} "
                f"todo={counts['todo']} blocked={counts['blocked']} archived={len(archived_map)} ==="
            )
            if not ready:
                print("  (当前无可立即派发的就绪 todo 特性)")
            else:
                print(f"{'ID':<8} | {'PRI':<4} | {'ZONE':<7} | {'LOCK':<5} | TITLE")
                print(f"{'-'*8}-+-{'-'*4}-+-{'-'*7}-+-{'-'*5}-+-{'-'*36}")
                for f in ready:
                    lk = "yes" if f.get("locked") else "no"
                    print(f"{f['id']:<8} | {f['priority']:<4} | {f['zone']:<7} | {lk:<5} | {f['title']}")
        return 0

    if args.json:
        print(
            json.dumps(
                {
                    "ok": True,
                    "file": str(file_path),
                    "project": data.get("project"),
                    "total_features": len(feature_map),
                    "archived_count": len(archived_map),
                    "legit_archived": legit_archived,
                    "counts": counts,
                    "ready_count": len(ready),
                    "base_checked": base_checked,
                },
                ensure_ascii=False,
                indent=2,
            )
        )
    else:
        arch_note = f"，合法冷归档放行 {len(legit_archived)} 项" if legit_archived else ""
        base_note = f"base={args.base} 防篡改通过{arch_note}" if base_checked else "schema+证据通过"
        print(
            f"[PASS] {file_path} 校验通过（{base_note}；活跃 {len(feature_map)} 项："
            f"passing={counts['passing']}, in_progress={counts['in_progress']}, "
            f"todo={counts['todo']}, ready={len(ready)}；冷归档 {len(archived_map)} 项）"
        )
    return 0


if __name__ == "__main__":
    sys.exit(main())
