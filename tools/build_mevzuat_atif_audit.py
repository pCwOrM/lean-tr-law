#!/usr/bin/env python3
"""Build deterministic Turkish statutory citation-graph audit artifacts from
eonurk/TR-law (MIT License, Copyright (c) 2026 E O Karakaslar).

Upstream source:
  Repository : https://github.com/eonurk/TR-law (commit 8c3f98f, MIT License)
  Snapshot   : mevzuat.gov.tr compiled texts as of 2026-12-08
  Scope      : 5,144 instruments (5,112 active + 32 ghost/repealed targets),
               8,266 inter-act links, 59,783 citations (25,897 cross + 33,886 intra),
               1,174 broken-reference findings across 616 acts, 70 AYM-annulled refs,
               and 92 enacted-law bill-lint checks (Laws 7447-7599).

Generates:
  - data/mevzuat_atif_audit.json
  - docs/mevzuat_atif_audit.json
  - TrLaw/Corpus/MevzuatAtifAudit.lean (Core Lean 4, zero Mathlib, 0 sorry)
"""
from __future__ import annotations

import hashlib
import json
from collections import Counter
from pathlib import Path
from typing import Any, Dict, List, Tuple

REPO_ROOT = Path(__file__).resolve().parent.parent
UPSTREAM_DIR = REPO_ROOT.parent / "external_refs" / "eonurk-TR-law"
GRAPH_JSON = UPSTREAM_DIR / "out" / "graph" / "graph.json"
BILLS_JSON = UPSTREAM_DIR / "out" / "bills" / "summary.json"

OUT_DATA_JSON = REPO_ROOT / "data" / "mevzuat_atif_audit.json"
OUT_DOCS_JSON = REPO_ROOT / "docs" / "mevzuat_atif_audit.json"
OUT_LEAN = REPO_ROOT / "TrLaw" / "Corpus" / "MevzuatAtifAudit.lean"

CORE_MODELED_LAWS = {
    "2709": "Anayasa (1982)",
    "5237": "TCK (5237)",
    "4721": "TMK (4721)",
    "6098": "TBK (6098)",
    "6102": "TTK (6102)",
    "4857": "Is Kanunu (4857)",
    "6100": "HMK (6100)",
    "2577": "IYUK (2577)",
    "193": "GVK (193)",
    "6698": "KVKK (6698)",
    "5846": "FSEK (5846)",
    "6502": "TKHK (6502)",
}

TYPE_TO_LEAN = {
    "K": "MevzuatTuru.K",
    "KHK": "MevzuatTuru.KHK",
    "CBK": "MevzuatTuru.CBK",
    "T": "MevzuatTuru.T",
    "CBY": "MevzuatTuru.CBY",
    "KY": "MevzuatTuru.KY",
    "X": "MevzuatTuru.X",
}

KIND_TO_LEAN = {
    "ref_to_repealed": "BozukAtifTuru.mulgaMadde",
    "ref_to_repealed_fikra": "BozukAtifTuru.mulgaFikra",
    "annulled": "BozukAtifTuru.aymIptal",
    "ref_to_repealed_act": "BozukAtifTuru.mulgaKanun",
    "dangling_ref": "BozukAtifTuru.kopukAtif",
    "missing_fikra": "BozukAtifTuru.eksikFikra",
    "missing_bent": "BozukAtifTuru.eksikBent",
    "ambiguous_same": "BozukAtifTuru.belirsizAyni",
    "old_act_name": "BozukAtifTuru.eskiAd",
    "name_number_conflict": "BozukAtifTuru.adNumaraCeliskisi",
}

TIMING_TO_LEAN = {
    "broke_later": "Zamanlama.sonradanBozuldu",
    "born_broken": "Zamanlama.dogustanBozuk",
    "": "Zamanlama.tarihsiz",
}


def lean_escape(s: str) -> str:
    return (
        s.replace("\\", "\\\\")
        .replace('"', '\\"')
        .replace("\r", " ")
        .replace("\n", " ")
        .strip()
    )


def classify_ai(ai_obj: Any) -> str:
    if isinstance(ai_obj, dict):
        v = ai_obj.get("ai")
        if v == "t":
            return "tarihsel"
        if v == "y":
            return "yanlis"
    return "dogru"


def parse_int_no(val: Any) -> int:
    s = "".join(ch for ch in str(val or "") if ch.isdigit())
    return int(s) if s else 0


def build_from_upstream() -> Dict[str, Any]:
    raw_graph = GRAPH_JSON.read_bytes()
    graph_sha256 = hashlib.sha256(raw_graph).hexdigest()
    g = json.loads(raw_graph.decode("utf-8"))

    raw_bills = BILLS_JSON.read_bytes()
    bills_sha256 = hashlib.sha256(raw_bills).hexdigest()
    bills = json.loads(raw_bills.decode("utf-8"))

    nodes = g["nodes"]
    types = g["types"]
    kinds = g["kinds"]
    meta = g["meta"]

    all_records: List[Dict[str, Any]] = []
    aym_records: List[Dict[str, Any]] = []
    core_origin_records: List[Dict[str, Any]] = []
    core_target_records: List[Dict[str, Any]] = []
    hierarchy_pairs: Counter[Tuple[str, str]] = Counter()
    ai_counts: Counter[str] = Counter()
    dayanak_count = 0

    for src_idx_s, flist in sorted(g["findings"].items(), key=lambda kv: int(kv[0])):
        src = nodes[int(src_idx_s)]
        src_id, src_ti, src_no, src_title = src[0], src[1], str(src[2]), str(src[3])
        src_type = types[src_ti]

        for f in flist:
            kind_idx, src_loc, ref_txt, tgt_idx, tgt_loc, intro_by, intro_dt, rep_by, rep_dt, timing, snippet, ai_obj = f
            kind = kinds[kind_idx]
            if isinstance(tgt_idx, int) and 0 <= tgt_idx < len(nodes):
                tgt = nodes[tgt_idx]
                tgt_id, tgt_type, tgt_no, tgt_title = tgt[0], types[tgt[1]], str(tgt[2]), str(tgt[3])
            else:
                tgt_id, tgt_type, tgt_no, tgt_title = "X", "X", "", ""

            ai_cls = classify_ai(ai_obj)
            ai_counts[ai_cls] += 1
            hierarchy_pairs[(src_type, tgt_type)] += 1
            in_dayanak = bool(isinstance(ai_obj, dict) and ai_obj.get("in_dayanak"))
            if in_dayanak:
                dayanak_count += 1
            ai_note = str(ai_obj.get("ar", "")) if isinstance(ai_obj, dict) else ""

            rec = {
                "src_id": src_id,
                "src_type": src_type,
                "src_no": src_no,
                "src_no_int": parse_int_no(src_no),
                "src_title": src_title,
                "src_loc": str(src_loc or ""),
                "ref_text": str(ref_txt or ""),
                "tgt_id": tgt_id,
                "tgt_type": tgt_type,
                "tgt_no": tgt_no,
                "tgt_no_int": parse_int_no(tgt_no),
                "tgt_title": tgt_title,
                "tgt_loc": str(tgt_loc or ""),
                "kind": kind,
                "timing": str(timing or ""),
                "repealed_by": str(rep_by or ""),
                "repealed_date": str(rep_dt or ""),
                "in_dayanak": in_dayanak,
                "ai_status": ai_cls,
                "ai_note": ai_note,
                "snippet": str(snippet or "")[:280],
            }

            all_records.append({
                "src_type": src_type,
                "src_no": src_no,
                "src_title": src_title[:120],
                "src_loc": str(src_loc or ""),
                "tgt_type": tgt_type,
                "tgt_no": tgt_no,
                "tgt_loc": str(tgt_loc or ""),
                "kind": kind,
                "timing": str(timing or ""),
                "repealed_by": str(rep_by or ""),
                "repealed_date": str(rep_dt or ""),
                "in_dayanak": in_dayanak,
                "ai_status": ai_cls,
                "ai_note": ai_note[:220],
            })

            if kind == "annulled":
                aym_records.append(rec)
            if src_type == "K" and src_no in CORE_MODELED_LAWS:
                core_origin_records.append(rec)
            if tgt_type == "K" and tgt_no in CORE_MODELED_LAWS:
                core_target_records.append(rec)

    all_topics = [
        {"name": t["name"], "size": int(t["size"])}
        for t in meta.get("topics", [])
    ]
    top_topics = all_topics[:15]

    bills_laws = bills.get("laws", [])
    compact_bills = []
    for bl in bills_laws:
        bk = bl.get("by_kind") or {}
        compact_bills.append({
            "law": str(bl.get("law", "")),
            "title": str(bl.get("title", ""))[:140],
            "accepted": str(bl.get("accepted", "")),
            "by_kind": bk,
            "flag_count": sum(int(v) for v in bk.values()),
        })
    flagged_bills = sum(1 for b in compact_bills if b["flag_count"] > 0)
    bill_summary = {
        "laws_checked": len(compact_bills),
        "laws_flagged": flagged_bills,
        "laws_clean": len(compact_bills) - flagged_bills,
        "by_kind": bills.get("by_kind", {}),
        "total_bill_flags": sum(int(v) for v in bills.get("by_kind", {}).values()),
        "bills_sha256": bills_sha256,
        "laws": compact_bills,
    }

    payload: Dict[str, Any] = {
        "upstream": {
            "repo": "https://github.com/eonurk/TR-law",
            "author": "E O Karakaslar (@eonurkara)",
            "license": "MIT",
            "license_commit": "8c3f98f",
            "mevzuat_as_of": meta.get("as_of", "2026-12-08"),
            "graph_json_sha256": graph_sha256,
            "epistemic_note": (
                "Broken-citation detection and Claude review labels originate from eonurk/TR-law (MIT). "
                "lean-tr-law verifies exact accounting, Kelsen hierarchy mapping, AYM annulment + "
                "4-valued OpenTexture classification, and internal consistency over the SHA-256 pinned snapshot."
            ),
        },
        "summary": {
            "total_instruments": int(meta["acts"]) + int(meta["ghosts"]),
            "active_acts": int(meta["acts"]),
            "ghost_acts": int(meta["ghosts"]),
            "inter_act_links": int(meta["links"]),
            "cross_refs_checked": int(meta["cross_refs"]),
            "intra_refs_checked": int(meta["intra_refs"]),
            "total_refs_checked": int(meta["cross_refs"]) + int(meta["intra_refs"]),
            "broken_findings_total": int(meta["broken"]),
            "broken_links": int(meta["broken_links"]),
            "acts_with_findings": int(meta["acts_with_findings"]),
            "outdated_mentions": int(meta["outdated"]),
            "in_dayanak_count": dayanak_count,
            "aym_annulled_total": len(aym_records),
            "core_modeled_origin_total": len(core_origin_records),
            "core_modeled_target_total": len(core_target_records),
            "by_type": {k: int(v) for k, v in meta["by_type"].items()},
            "by_kind": {k: int(v) for k, v in meta["kinds"].items()},
            "ai_review": {
                "dogru": int(ai_counts["dogru"]),
                "tarihsel": int(ai_counts["tarihsel"]),
                "yanlis": int(ai_counts["yanlis"]),
                "total": int(sum(ai_counts.values())),
            },
        },
        "hierarchy_pairs": [
            {"src_type": k[0], "tgt_type": k[1], "count": int(v)}
            for k, v in sorted(hierarchy_pairs.items(), key=lambda x: (-x[1], x[0]))
        ],
        "top_topics": top_topics,
        "all_topics": all_topics,
        "bills_audit": bill_summary,
        "core_modeled_summary": {
            "origin_by_law": dict(sorted(Counter(r["src_no"] for r in core_origin_records).items())),
            "target_by_law": dict(sorted(Counter(r["tgt_no"] for r in core_target_records).items())),
        },
        "all_findings": all_records,
        "aym_annulled_findings": aym_records,
        "core_modeled_origin_findings": core_origin_records,
        "core_modeled_target_findings": core_target_records,
    }
    return payload


def emit_lean(data: Dict[str, Any]) -> str:
    s = data["summary"]
    up = data["upstream"]
    by_type = s["by_type"]
    by_kind = s["by_kind"]
    ai = s["ai_review"]
    hpairs = data["hierarchy_pairs"]
    aym = data["aym_annulled_findings"]
    core_orig = data["core_modeled_origin_findings"]
    core_tgt = data["core_modeled_target_findings"]
    bills = data["bills_audit"]

    ai_to_lean = {
        "dogru": "IncelemeDurumu.dogru",
        "tarihsel": "IncelemeDurumu.tarihsel",
        "yanlis": "IncelemeDurumu.yanlis",
    }

    lines: List[str] = [
        "import TrLaw.Logic.Hierarchy",
        "import TrLaw.Logic.AYM",
        "import TrLaw.Logic.OpenTexture",
        "",
        "/-!",
        "# TrLaw.Corpus.MevzuatAtifAudit: Turkish Consolidated Legislation Citation-Graph Audit",
        "",
        "Copyright 2026 ITouch Systems (Cukurova University Technopark).",
        "Licensed under the Apache License, Version 2.0.",
        "",
        "Upstream Citation-Graph Dataset Attribution:",
        "  Source  : https://github.com/eonurk/TR-law (MIT License, commit 8c3f98f)",
        "  Author  : Copyright (c) 2026 E O Karakaslar (@eonurkara)",
        f"  Snapshot: mevzuat.gov.tr compiled texts as of {up['mevzuat_as_of']}",
        f"  SHA-256 : {up['graph_json_sha256']}",
        "",
        "Epistemic Scope:",
        "  Broken-citation extraction and Claude cross-checks come from the MIT-licensed",
        "  `eonurk/TR-law` snapshot (`5,144` instruments, `59,783` citations, `1,174` broken-reference",
        "  findings). What the Lean 4 kernel proves in this module is exact corpus accounting,",
        "  Kelsen norm-hierarchy classification (`TrLaw.Logic.Hierarchy`), AYM annulment + 4-valued",
        "  `OpenTexture` separation (`dogru` -> `.ihlal`, `tarihsel` -> `.belirsiz .acikDoku`,",
        "  `yanlis` -> `.saglandi`) via our optimal 5-bit `YorumOzeti5` monoid, and exact overlap",
        "  auditing against our 12 formally modeled core Turkish codes.",
        "-/",
        "",
        "namespace TrLaw.Corpus.MevzuatAtifAudit",
        "",
        "open TrLaw.Logic",
        "",
        "/-- Turkish legislative instrument categories in the consolidated corpus. -/",
        "inductive MevzuatTuru where",
        "  | K    -- Kanun (Statute)",
        "  | KHK  -- Kanun Hükmünde Kararname (Decree-Law)",
        "  | CBK  -- Cumhurbaşkanlığı Kararnamesi (Presidential Decree)",
        "  | T    -- Tüzük (Historical Executive Regulation)",
        "  | CBY  -- Cumhurbaşkanlığı Yönetmeliği (Presidential Regulation)",
        "  | KY   -- Kurum Yönetmeliği (Institutional Regulation)",
        "  | X    -- Mülga / Hayalet hedef mevzuat (Repealed / Ghost target)",
        "  deriving DecidableEq, Repr, Inhabited",
        "",
        "/-- Maps each active instrument category onto our Kelsen `NormRank` (`Hierarchy.lean`). -/",
        "def MevzuatTuru.kelsenRank : MevzuatTuru → Option NormRank",
        "  | .K   => some .kanunVeOhalCBK",
        "  | .KHK => some .kanunVeOhalCBK",
        "  | .CBK => some .olaganCBK",
        "  | .T   => some .yonetmelik",
        "  | .CBY => some .yonetmelik",
        "  | .KY  => some .yonetmelik",
        "  | .X   => none",
        "",
        "def MevzuatTuru.isPrimary : MevzuatTuru → Bool",
        "  | .K | .KHK | .CBK => true",
        "  | _ => false",
        "",
        "def MevzuatTuru.isSecondary : MevzuatTuru → Bool",
        "  | .T | .CBY | .KY => true",
        "  | _ => false",
        "",
        "/-- Ten defect categories tracked in the Turkish citation-graph audit. -/",
        "inductive BozukAtifTuru where",
        "  | mulgaMadde",
        "  | mulgaFikra",
        "  | aymIptal",
        "  | mulgaKanun",
        "  | kopukAtif",
        "  | eksikFikra",
        "  | eksikBent",
        "  | belirsizAyni",
        "  | eskiAd",
        "  | adNumaraCeliskisi",
        "  deriving DecidableEq, Repr, Inhabited",
        "",
        "/-- Independent review classification separating operative defects from historical references",
        "    and parser false positives. -/",
        "inductive IncelemeDurumu where",
        "  | dogru    -- Operative genuine defect",
        "  | tarihsel -- Historical / transitional reference (open-textured, not a hard violation)",
        "  | yanlis   -- Parser false positive (target exists in source text)",
        "  deriving DecidableEq, Repr, Inhabited",
        "",
        "/-- Maps `IncelemeDurumu` into our 4-valued `Hukum` (`OpenTexture.lean`), keeping historical",
        "    transitional clauses strictly distinct from operative statutory violations. -/",
        "def IncelemeDurumu.toHukum : IncelemeDurumu → Hukum",
        "  | .dogru    => .ihlal [\"Operative broken statutory reference\"]",
        "  | .tarihsel => .belirsiz .acikDoku [\"Historical or transitional reference; judicial/legislative review\"]",
        "  | .yanlis   => .saglandi [\"Target provision verified present; parser false positive\"]",
        "",
        "inductive Zamanlama where",
        "  | sonradanBozuldu",
        "  | dogustanBozuk",
        "  | tarihsiz",
        "  deriving DecidableEq, Repr, Inhabited",
        "",
        "structure KelsenPairCount where",
        "  srcType : MevzuatTuru",
        "  tgtType : MevzuatTuru",
        "  count   : Nat",
        "  deriving DecidableEq, Repr",
        "",
        "structure AtifBulgu where",
        "  srcType   : MevzuatTuru",
        "  srcNo     : Nat",
        "  tgtType   : MevzuatTuru",
        "  tgtNo     : Nat",
        "  kind      : BozukAtifTuru",
        "  timing    : Zamanlama",
        "  inDayanak : Bool",
        "  status    : IncelemeDurumu",
        "  deriving DecidableEq, Repr",
        "",
        f"def upstreamGraphSha256 : String := \"{up['graph_json_sha256']}\"",
        f"def totalCrossRefsChecked : Nat := {s['cross_refs_checked']}",
        f"def totalIntraRefsChecked : Nat := {s['intra_refs_checked']}",
        f"def totalActsWithFindings : Nat := {s['acts_with_findings']}",
        f"def totalBillsChecked : Nat := {bills['laws_checked']}",
        f"def totalBillsFlagged : Nat := {bills['laws_flagged']}",
        f"def totalBillsClean : Nat := {bills['laws_clean']}",
        f"def totalBillFlags : Nat := {bills['total_bill_flags']}",
        f"def totalLegalTopics : Nat := {len(data.get('all_topics', []))}",
        "",
        "def actTypeCounts : List (MevzuatTuru × Nat) :=",
        "  [ " + ", ".join(f"({TYPE_TO_LEAN[k]}, {by_type[k]})" for k in ["K", "KHK", "CBK", "T", "CBY", "KY", "X"]) + " ]",
        "",
        "def findingKindCounts : List (BozukAtifTuru × Nat) :=",
        "  [ " + "\n  , ".join(f"({KIND_TO_LEAN[k]}, {by_kind[k]})" for k in KIND_TO_LEAN) + "\n  ]",
        "",
        "def aiReviewCounts : List (IncelemeDurumu × Nat) :=",
        f"  [ (.dogru, {ai['dogru']}), (.tarihsel, {ai['tarihsel']}), (.yanlis, {ai['yanlis']}) ]",
        "",
        "def kelsenHierarchyPairs : List KelsenPairCount :=",
        "  [ " + "\n  , ".join(
            f"⟨{TYPE_TO_LEAN[p['src_type']]}, {TYPE_TO_LEAN[p['tgt_type']]}, {p['count']}⟩"
            for p in hpairs
        ) + "\n  ]",
        "",
        "/-- Complete table of all 70 AYM-annulled broken references in the consolidated Turkish corpus. -/",
        "def aymAnnulledFindings : List AtifBulgu :=",
        "  [ " + "\n  , ".join(
            f"⟨{TYPE_TO_LEAN[r['src_type']]}, {r['src_no_int']}, {TYPE_TO_LEAN[r['tgt_type']]}, {r['tgt_no_int']}, "
            f"{KIND_TO_LEAN[r['kind']]}, {TIMING_TO_LEAN[r['timing']]}, {'true' if r['in_dayanak'] else 'false'}, "
            f"{ai_to_lean[r['ai_status']]}⟩"
            for r in aym
        ) + "\n  ]",
        "",
        "/-- Complete table of all 30 broken-reference findings originating in our 12 formally modeled core codes. -/",
        "def coreModeledOriginFindings : List AtifBulgu :=",
        "  [ " + "\n  , ".join(
            f"⟨{TYPE_TO_LEAN[r['src_type']]}, {r['src_no_int']}, {TYPE_TO_LEAN[r['tgt_type']]}, {r['tgt_no_int']}, "
            f"{KIND_TO_LEAN[r['kind']]}, {TIMING_TO_LEAN[r['timing']]}, {'true' if r['in_dayanak'] else 'false'}, "
            f"{ai_to_lean[r['ai_status']]}⟩"
            for r in core_orig
        ) + "\n  ]",
        "",
        "/-- Complete table of all 44 broken-reference findings targeting our 12 formally modeled core codes. -/",
        "def coreModeledTargetFindings : List AtifBulgu :=",
        "  [ " + "\n  , ".join(
            f"⟨{TYPE_TO_LEAN[r['src_type']]}, {r['src_no_int']}, {TYPE_TO_LEAN[r['tgt_type']]}, {r['tgt_no_int']}, "
            f"{KIND_TO_LEAN[r['kind']]}, {TIMING_TO_LEAN[r['timing']]}, {'true' if r['in_dayanak'] else 'false'}, "
            f"{ai_to_lean[r['ai_status']]}⟩"
            for r in core_tgt
        ) + "\n  ]",
        "",
        "def sumPairs {α : Type} (xs : List (α × Nat)) : Nat :=",
        "  xs.foldl (fun acc p => acc + p.2) 0",
        "",
        "def sumKelsen (xs : List KelsenPairCount) : Nat :=",
        "  xs.foldl (fun acc p => acc + p.count) 0",
        "",
        "/-! ## Kernel-Verified Corpus Accounting, Kelsen Hierarchy & AYM/OpenTexture Theorems -/",
        "",
        "theorem corpus_5144_instruments_exact :",
        f"    sumPairs actTypeCounts = {s['total_instruments']} ∧",
        f"    sumPairs (actTypeCounts.filter (fun p => p.1 != .X)) = {s['active_acts']} ∧",
        f"    sumPairs (actTypeCounts.filter (fun p => p.1 == .X)) = {s['ghost_acts']} := by",
        "  decide",
        "",
        "theorem corpus_59783_citations_exact :",
        f"    totalCrossRefsChecked + totalIntraRefsChecked = {s['total_refs_checked']} := by",
        "  decide",
        "",
        "theorem broken_findings_1174_exact :",
        f"    sumPairs findingKindCounts = {s['broken_findings_total']} ∧",
        f"    sumPairs aiReviewCounts = {s['broken_findings_total']} ∧",
        f"    sumKelsen kelsenHierarchyPairs = {s['broken_findings_total']} := by",
        "  decide",
        "",
        "/-- Exact integer-arithmetic verification that the parser false-positive rate is strictly below 0.5%. -/",
        "theorem false_positive_rate_under_half_percent :",
        f"    {ai['yanlis']} * 1000 < {s['broken_findings_total']} * 5 := by",
        "  decide",
        "",
        "/-- Exact Kelsen hierarchy cross-check: ghost-target citations in the hierarchy matrix equal `mulgaKanun` (246). -/",
        "theorem kelsen_ghost_targets_match_repealed_acts :",
        "    sumKelsen (kelsenHierarchyPairs.filter (fun p => p.tgtType == .X)) =",
        f"    {by_kind['ref_to_repealed_act']} := by",
        "  decide",
        "",
        "/-- Exact Kelsen directionality split across all 1,174 broken citations:",
        "    490 upward (secondary -> primary), 353 primary -> primary, 85 secondary -> secondary, 246 -> ghost/repealed. -/",
        "theorem kelsen_hierarchy_directionality_exact :",
        "    let upward := sumKelsen (kelsenHierarchyPairs.filter (fun p => p.srcType.isSecondary && p.tgtType.isPrimary))",
        "    let primPrim := sumKelsen (kelsenHierarchyPairs.filter (fun p => p.srcType.isPrimary && p.tgtType.isPrimary))",
        "    let secSec := sumKelsen (kelsenHierarchyPairs.filter (fun p => p.srcType.isSecondary && p.tgtType.isSecondary))",
        "    let toGhost := sumKelsen (kelsenHierarchyPairs.filter (fun p => p.tgtType == .X))",
        "    upward = 490 ∧ primPrim = 353 ∧ secSec = 85 ∧ toGhost = 246 ∧",
        "    upward + primPrim + secSec + toGhost = 1174 := by",
        "  decide",
        "",
        "/-- Every active statute (K/KHK) strictly outranks every executive regulation (T/CBY/KY) under `NormRank.level`. -/",
        "theorem kelsen_statute_outranks_regulation :",
        "    ∀ (s r : MevzuatTuru),",
        "      (s = .K ∨ s = .KHK) → (r = .T ∨ r = .CBY ∨ r = .KY) →",
        "      match s.kelsenRank, r.kelsenRank with",
        "      | some rs, some rr => rr.level < rs.level",
        "      | _, _ => False := by",
        "  intro s r hs hr",
        "  rcases hs with rfl | rfl <;> rcases hr with rfl | rfl | rfl <;> simp [MevzuatTuru.kelsenRank, NormRank.level]",
        "",
        "/-- Complete AYM-annulment audit over all 70 `annulled` findings: 59 operative (`dogru`),",
        "    11 historical/transitional (`tarihsel`), and 0 parser false positives (`yanlis`). -/",
        "theorem aym_70_annulled_refs_exact :",
        "    aymAnnulledFindings.length = 70 ∧",
        "    (aymAnnulledFindings.filter (fun r => r.status == .dogru)).length = 59 ∧",
        "    (aymAnnulledFindings.filter (fun r => r.status == .tarihsel)).length = 11 ∧",
        "    (aymAnnulledFindings.filter (fun r => r.status == .yanlis)).length = 0 ∧",
        "    (aymAnnulledFindings.filter (fun r => r.timing == .sonradanBozuldu)).length = 59 ∧",
        "    (aymAnnulledFindings.filter (fun r => r.timing == .dogustanBozuk)).length = 4 := by",
        "  decide",
        "",
        "/-- OpenTexture boundary check: operative AYM-annulled references map to `.ihlal` while",
        "    historical/transitional references map to `.belirsiz .acikDoku` (never conflated). -/",
        "theorem aym_open_texture_separation :",
        "    (aymAnnulledFindings.all (fun r =>",
        "      match r.status with",
        "      | .dogru => r.status.toHukum.sinif == .ihlal",
        "      | .tarihsel => r.status.toHukum.sinif == .belirsiz && r.status.toHukum.sebep == some .acikDoku",
        "      | .yanlis => r.status.toHukum.sinif == .saglandi)) = true := by",
        "  decide",
        "",
        "/-- Evaluating all 70 AYM-annulled findings through our optimal 5-bit `YorumOzeti5` monoid",
        "    never triggers a false `.catisma` (because 0 false positives exist alongside the 59 violations),",
        "    while preserving `.acikDoku` sensitivity from the 11 historical references. -/",
        "theorem aym_70_yorumOzeti5_no_false_conflict :",
        "    let o := YorumOzeti5.ozetle aymAnnulledFindings (fun r => r.status.toHukum)",
        "    o.varIhlal = true ∧ o.varSaglandi = false ∧ o.varAcikDoku = true ∧",
        "    o.hukmeDonustur.sinif = .belirsiz ∧ o.hukmeDonustur.sebep = some .acikDoku := by",
        "  decide",
        "",
        "/-- Exact overlap audit against our 12 formally modeled core Turkish codes (30 originating, 44 targeting). -/",
        "theorem core_modeled_codes_overlap_exact :",
        "    coreModeledOriginFindings.length = 30 ∧",
        "    (coreModeledOriginFindings.filter (fun r => r.srcNo == 193)).length = 23 ∧",
        "    (coreModeledOriginFindings.filter (fun r => r.srcNo == 4857)).length = 5 ∧",
        "    (coreModeledOriginFindings.filter (fun r => r.srcNo == 5846)).length = 1 ∧",
        "    (coreModeledOriginFindings.filter (fun r => r.srcNo == 6102)).length = 1 ∧",
        "    coreModeledTargetFindings.length = 44 ∧",
        "    (coreModeledTargetFindings.filter (fun r => r.tgtNo == 193)).length = 29 ∧",
        "    (coreModeledTargetFindings.filter (fun r => r.tgtNo == 2709)).length = 7 ∧",
        "    (coreModeledTargetFindings.filter (fun r => r.tgtNo == 4857)).length = 3 := by",
        "  decide",
        "",
        "/-- Enacted-law bill-linting ledger (Laws 7447-7599, 92 laws checked, 3 flagged, 89 clean, 5 flags). -/",
        "theorem enacted_bills_92_audit_exact :",
        f"    totalBillsChecked = {bills['laws_checked']} ∧ totalBillsFlagged = {bills['laws_flagged']} ∧",
        f"    totalBillsClean = {bills['laws_clean']} ∧ totalBillsFlagged + totalBillsClean = totalBillsChecked ∧",
        f"    totalBillFlags = {bills['total_bill_flags']} := by",
        "  decide",
        "",
        "/-- Exact count of all 43 consolidated statutory legal topics tracked in the corpus. -/",
        "theorem all_43_legal_topics_verified :",
        f"    totalLegalTopics = {len(data.get('all_topics', []))} := by",
        "  decide",
        "",
        "end TrLaw.Corpus.MevzuatAtifAudit",
        "",
    ]
    return "\n".join(lines)


def main() -> int:
    if GRAPH_JSON.exists() and BILLS_JSON.exists():
        data = build_from_upstream()
        txt = json.dumps(data, indent=2, ensure_ascii=False) + "\n"
        OUT_DATA_JSON.parent.mkdir(parents=True, exist_ok=True)
        OUT_DOCS_JSON.parent.mkdir(parents=True, exist_ok=True)
        OUT_DATA_JSON.write_text(txt, encoding="utf-8")
        OUT_DOCS_JSON.write_text(txt, encoding="utf-8")
    elif OUT_DATA_JSON.exists():
        data = json.loads(OUT_DATA_JSON.read_text(encoding="utf-8"))
        OUT_DOCS_JSON.write_text(OUT_DATA_JSON.read_text(encoding="utf-8"), encoding="utf-8")
    else:
        raise FileNotFoundError("Neither upstream eonurk/TR-law nor data/mevzuat_atif_audit.json found.")

    lean_src = emit_lean(data)
    OUT_LEAN.write_text(lean_src, encoding="utf-8")
    s = data["summary"]
    print(
        f"MevzuatAtifAudit built: {s['total_instruments']} instruments | "
        f"{s['total_refs_checked']} refs | {s['broken_findings_total']} broken "
        f"({s['aym_annulled_total']} AYM, {s['core_modeled_origin_total']} core-origin, "
        f"{s['core_modeled_target_total']} core-target) | "
        f"JSON={OUT_DATA_JSON.stat().st_size:,} bytes | Lean={OUT_LEAN.stat().st_size:,} bytes"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
