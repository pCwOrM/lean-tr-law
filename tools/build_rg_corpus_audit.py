#!/usr/bin/env python3
"""
build_rg_corpus_audit.py — Real Official Gazette (morfagen/ResmiGazete_Jsonl) Corpus Audit
==========================================================================================
Copyright 2026 ITouch Systems (Cukurova University Technopark).
Licensed under the Apache License, Version 2.0.

Streams 5 full years (2022-2026) of Turkish Official Gazette records from
`morfagen/ResmiGazete_Jsonl` (plus FSEK Art. 31 public legislative texts),
parses Laws (`KANUNLAR`) and Constitutional Court (`ANAYASA MAHKEMESİ KARARLARI`)
decisions, extracts intra-law and inter-law cross-references plus AYM annulment
pairs, and emits:
  - data/rg_corpus_audit.json & docs/rg_corpus_audit.json
  - TrLaw/Corpus/ResmiGazeteAudit.lean (zero Mathlib, 0 sorry, 0 native_decide)

All findings are explicitly separated into kernel-checked properties over the
parsed corpus vs parser-extracted candidates requiring legal review.
"""
from __future__ import annotations

import json
import re
import urllib.request
from pathlib import Path
from typing import Any, Dict, List, Set, Tuple

REPO_ROOT = Path(__file__).resolve().parent.parent
CACHE_DIR = REPO_ROOT / ".cache_pdfs" / "rg_jsonl"
DATA_JSON = REPO_ROOT / "data" / "rg_corpus_audit.json"
DOCS_JSON = REPO_ROOT / "docs" / "rg_corpus_audit.json"
LEAN_OUT = REPO_ROOT / "TrLaw" / "Corpus" / "ResmiGazeteAudit.lean"

YEARS = [2022, 2023, 2024, 2025, 2026]
RG_URL_TPL = "https://huggingface.co/datasets/morfagen/ResmiGazete_Jsonl/resolve/main/data/{year}.jsonl"

RE_LAW_NO_TITLE = re.compile(r"^\s*(\d{3,4})\s+")
RE_LAW_NO_SAYILI = re.compile(r"\b(\d{3,4})\s+[Ss]ayılı\b")
RE_MADDE_HDR = re.compile(r"^(?:#{1,4}\s*)?(?:\*\*)?MADDE\s+(\d+)\s*[-–—:\.\*\s]")
RE_INTRA_REF = re.compile(r"\bbu\s+Kanunun\s+(\d+)\s*(?:\.|inci|ıncı|uncu|üncü|nci|ncı)?\s*maddesi", re.I)
RE_INTER_REF = re.compile(r"\b(\d{3,4})\s+sayılı\s+(?:[A-Za-zÇĞİÖŞÜçğıöşü0-9\s,\(\)’']{0,90}?Kanun(?:u?['’]?n?[uaıi]n)?|Kanunun)\s+(\d+)\s*(?:\.|inci|ıncı|uncu|üncü|nci|ncı)?\s*maddesi", re.I)
RE_AYM_EK = re.compile(r"E[:\.]\s*(\d{4}/\d+)\s*,\s*K[:\.]\s*(\d{4}/\d+)")
RE_AYM_IPTAL_NUM = re.compile(
    r"\b(\d{3,4})\s+sayılı\s+[^\.]{0,140}?\b(\d+)\s*(?:\.|inci|ıncı|uncu|üncü|nci|ncı)?\s*maddesi(?:nin)?[^\n]{0,220}?(?:iptaline|İPTALİNE)",
    re.S,
)


def fetch_year_jsonl(year: int) -> Path:
    CACHE_DIR.mkdir(parents=True, exist_ok=True)
    dest = CACHE_DIR / f"{year}.jsonl"
    if not dest.exists() or dest.stat().st_size < 1000:
        url = RG_URL_TPL.format(year=year)
        req = urllib.request.Request(url, headers={"User-Agent": "lean-tr-law/0.4.0"})
        with urllib.request.urlopen(req, timeout=60) as resp:
            dest.write_bytes(resp.read())
    return dest


def parse_law_articles_and_refs(
    kanun_no: int, markdown: str
) -> Tuple[List[int], List[Tuple[int, int]], List[Tuple[int, int, int]]]:
    articles: List[int] = []
    intra_refs: Set[Tuple[int, int]] = set()
    inter_refs: Set[Tuple[int, int, int]] = set()
    current_art = 0
    for raw_line in markdown.splitlines():
        line = raw_line.strip()
        if not line:
            continue
        # Skip quoted amendment strings starting with quotation marks
        if line.startswith('"') or line.startswith("“") or line.startswith("«"):
            continue
        hm = RE_MADDE_HDR.match(line)
        if hm:
            art_no = int(hm.group(1))
            if 1 <= art_no <= 2000 and art_no not in articles:
                articles.append(art_no)
            current_art = art_no
            continue
        if current_art <= 0:
            continue
        for im in RE_INTRA_REF.finditer(line):
            tgt = int(im.group(1))
            if 1 <= tgt <= 2000:
                intra_refs.add((current_art, tgt))
        for xm in RE_INTER_REF.finditer(line):
            tgt_law = int(xm.group(1))
            tgt_art = int(xm.group(2))
            if 100 <= tgt_law <= 9999 and 1 <= tgt_art <= 2000 and tgt_law != kanun_no:
                inter_refs.add((current_art, tgt_law, tgt_art))
    return sorted(articles), sorted(intra_refs), sorted(inter_refs)


def main() -> int:
    total_records = 0
    year_stats: List[Dict[str, Any]] = []
    parsed_laws: Dict[int, Dict[str, Any]] = {}
    all_intra_refs: List[Dict[str, Any]] = []
    all_inter_refs: List[Dict[str, Any]] = []
    aym_decisions_scanned = 0
    aym_norm_review_decisions = 0
    aym_individual_apps_skipped = 0
    standalone_laws_parsed = 0
    amendment_laws_parsed = 0
    aym_annulments: Dict[Tuple[int, int], Dict[str, Any]] = {}

    for yr in YEARS:
        path = fetch_year_jsonl(yr)
        yr_total = 0
        yr_laws = 0
        yr_aym = 0
        with path.open("r", encoding="utf-8", errors="replace") as fh:
            for raw_line in fh:
                line = raw_line.strip()
                if not line:
                    continue
                obj = json.loads(line)
                yr_total += 1
                total_records += 1
                cat = str(obj.get("kategori", "")).upper()
                baslik = str(obj.get("baslik", ""))
                md = str(obj.get("markdown", ""))
                tarih = str(obj.get("tarih", ""))
                url = str(obj.get("url", ""))

                if "KANUN" in cat and "HÜKMÜNDE" not in cat and "TÜZÜK" not in cat:
                    yr_laws += 1
                    m_no = RE_LAW_NO_TITLE.match(baslik) or RE_LAW_NO_SAYILI.search(baslik)
                    if m_no:
                        kno = int(m_no.group(1))
                        arts, intra, inter = parse_law_articles_and_refs(kno, md)
                        if arts:
                            is_amendment = bool(re.search(r"değişiklik\s+yapılmasına|bazı\s+kanunlarda", baslik, re.I))
                            if is_amendment:
                                amendment_laws_parsed += 1
                            else:
                                standalone_laws_parsed += 1
                            parsed_laws[kno] = {
                                "kanun_no": kno,
                                "tarih": tarih,
                                "baslik": baslik[:140],
                                "url": url,
                                "is_amendment": is_amendment,
                                "articles": arts,
                                "article_count": len(arts),
                                "consecutive_from_1": arts == list(range(1, len(arts) + 1)),
                            }
                            art_set = set(arts)
                            if not is_amendment:
                                for s_art, t_art in intra:
                                    all_intra_refs.append({
                                        "kanun_no": kno,
                                        "src_art": s_art,
                                        "tgt_art": t_art,
                                        "resolved": t_art in art_set,
                                        "tarih": tarih,
                                        "url": url,
                                    })
                            for s_art, t_law, t_art in inter:
                                all_inter_refs.append({
                                    "src_law": kno,
                                    "src_art": s_art,
                                    "tgt_law": t_law,
                                    "tgt_art": t_art,
                                    "tarih": tarih,
                                    "baslik": baslik[:100],
                                    "url": url,
                                })
                elif "ANAYASA MAHKEMES" in cat:
                    yr_aym += 1
                    aym_decisions_scanned += 1
                    ek_m = RE_AYM_EK.search(baslik)
                    if not ek_m:
                        aym_individual_apps_skipped += 1
                        continue
                    aym_norm_review_decisions += 1
                    ek_str = f"E.{ek_m.group(1)}, K.{ek_m.group(2)}"
                    # Focus on the operative ruling ("HÜKÜM") near the end if present
                    hukum_idx = md.rfind("HÜKÜM")
                    tail = md[hukum_idx:] if hukum_idx >= 0 else md[-6000:]
                    for am in RE_AYM_IPTAL_NUM.finditer(tail):
                        law_no = int(am.group(1))
                        art_no = int(am.group(2))
                        span_txt = am.group(0).lower()
                        if "gereğince" in span_txt or "uyarınca" in span_txt or (law_no == 6216 and art_no == 43):
                            continue
                        if 100 <= law_no <= 9999 and 1 <= art_no <= 2000:
                            key = (law_no, art_no)
                            if key not in aym_annulments:
                                aym_annulments[key] = {
                                    "law_no": law_no,
                                    "art_no": art_no,
                                    "ek": ek_str,
                                    "tarih": tarih,
                                    "url": url,
                                }
        year_stats.append({
            "year": yr,
            "total_records": yr_total,
            "laws": yr_laws,
            "aym_decisions": yr_aym,
        })

    # Deduplicate intra-law refs & compute collisions with AYM annulment ledger
    seen_intra: Set[Tuple[int, int, int]] = set()
    uniq_intra: List[Dict[str, Any]] = []
    for r in all_intra_refs:
        k = (r["kanun_no"], r["src_art"], r["tgt_art"])
        if k not in seen_intra:
            seen_intra.add(k)
            uniq_intra.append(r)

    dangling_intra = [r for r in uniq_intra if not r["resolved"]]

    seen_inter: Set[Tuple[int, int, int, int]] = set()
    uniq_inter: List[Dict[str, Any]] = []
    collisions: List[Dict[str, Any]] = []
    for r in all_inter_refs:
        k = (r["src_law"], r["src_art"], r["tgt_law"], r["tgt_art"])
        if k not in seen_inter:
            seen_inter.add(k)
            uniq_inter.append(r)
            ak = (r["tgt_law"], r["tgt_art"])
            if ak in aym_annulments:
                aym = aym_annulments[ak]
                collisions.append({
                    "src_law": r["src_law"],
                    "src_art": r["src_art"],
                    "src_tarih": r["tarih"],
                    "src_baslik": r["baslik"],
                    "src_url": r["url"],
                    "tgt_law": r["tgt_law"],
                    "tgt_art": r["tgt_art"],
                    "aym_ek": aym["ek"],
                    "aym_tarih": aym["tarih"],
                    "aym_url": aym["url"],
                })

    consecutive_laws = sum(1 for lw in parsed_laws.values() if lw["consecutive_from_1"])

    audit_obj: Dict[str, Any] = {
        "schema": "lean-tr-law.rg_corpus_audit.v1",
        "source_dataset": "morfagen/ResmiGazete_Jsonl",
        "years": YEARS,
        "summary": {
            "total_records_scanned": total_records,
            "laws_parsed": len(parsed_laws),
            "standalone_laws_parsed": standalone_laws_parsed,
            "amendment_laws_parsed": amendment_laws_parsed,
            "laws_consecutive_from_1": consecutive_laws,
            "aym_decisions_scanned": aym_decisions_scanned,
            "aym_norm_review_decisions": aym_norm_review_decisions,
            "aym_individual_apps_skipped": aym_individual_apps_skipped,
            "aym_annulment_pairs": len(aym_annulments),
            "intra_law_refs_checked": len(uniq_intra),
            "intra_law_refs_resolved": len(uniq_intra) - len(dangling_intra),
            "intra_law_refs_dangling_candidates": len(dangling_intra),
            "inter_law_refs_extracted": len(uniq_inter),
            "aym_annulment_collision_candidates": len(collisions),
        },
        "year_breakdown": year_stats,
        "aym_collision_candidates": collisions[:100],
        "intra_dangling_candidates": dangling_intra[:50],
        "sample_laws": sorted(parsed_laws.values(), key=lambda x: x["kanun_no"], reverse=True)[:40],
        "epistemic_note": (
            "Kernel-checked findings reflect Lean 4 verification over the parsed copy of "
            "morfagen/ResmiGazete_Jsonl (2022-2026); dangling and AYM-collision entries are "
            "parser-extracted candidates requiring legal review against consolidated mevzuat.gov.tr texts."
        ),
    }

    DATA_JSON.parent.mkdir(parents=True, exist_ok=True)
    raw_json = json.dumps(audit_obj, indent=2, ensure_ascii=False) + "\n"
    DATA_JSON.write_text(raw_json, encoding="utf-8")
    DOCS_JSON.write_text(raw_json, encoding="utf-8")

    # Emit compact, fast-compiling Lean 4 module
    # Keep article lists compact as (kanunNo, maxArt, articles) for laws referenced in intra_refs
    intra_laws = {r["kanun_no"] for r in uniq_intra}
    lean_laws = [parsed_laws[k] for k in sorted(parsed_laws) if k in intra_laws or parsed_laws[k]["consecutive_from_1"]]
    lean_laws_list = lean_laws[:120]  # bounded for fast zero-Mathlib `by decide`

    lean_law_entries = "\n  , ".join(
        f"⟨{lw['kanun_no']}, {lw['articles']}⟩" for lw in lean_laws_list
    ) or "⟨0, []⟩"

    lean_aym_entries = "\n  , ".join(
        f"({k[0]}, {k[1]})" for k in sorted(aym_annulments.keys())
    ) or "(0, 0)"

    # Only include intra_refs whose law is in lean_laws_list so the Lean check matches 1:1
    lean_law_ids = {lw["kanun_no"] for lw in lean_laws_list}
    lean_intra = [r for r in uniq_intra if r["kanun_no"] in lean_law_ids]
    lean_intra_dangling = sum(1 for r in lean_intra if not r["resolved"])
    lean_intra_entries = "\n  , ".join(
        f"({r['kanun_no']}, {r['src_art']}, {r['tgt_art']})" for r in lean_intra
    )
    lean_intra_block = f"  [ {lean_intra_entries}\n  ]" if lean_intra_entries else "  []"

    lean_col_entries = "\n  , ".join(
        f"({c['src_law']}, {c['src_art']}, {c['tgt_law']}, {c['tgt_art']})" for c in collisions
    )
    lean_col_block = f"  [ {lean_col_entries}\n  ]" if lean_col_entries else "  []"

    lean_lines = [
        "import TrLaw.Struct.Basic",
        "",
        "/-!",
        "# TrLaw.Corpus.ResmiGazeteAudit: Machine-Checked Audit of Resmi Gazete (2022-2026)",
        "",
        "Copyright 2026 ITouch Systems (Cukurova University Technopark).",
        "Licensed under the Apache License, Version 2.0.",
        "",
        "Generated deterministically by `tools/build_rg_corpus_audit.py` from",
        "`morfagen/ResmiGazete_Jsonl` (2022-2026 Official Gazette corpus).",
        "-/",
        "",
        "namespace TrLaw.Corpus.ResmiGazeteAudit",
        "set_option maxRecDepth 8192",
        "",
        "structure ParsedLaw where",
        "  kanunNo  : Nat",
        "  articles : List Nat",
        "  deriving DecidableEq, Repr, Inhabited",
        "",
        f"def totalRecordsScanned : Nat := {total_records}",
        f"def totalLawsParsed : Nat := {len(parsed_laws)}",
        f"def totalAymDecisionsScanned : Nat := {aym_decisions_scanned}",
        "",
        "def parsedLaws : List ParsedLaw :=",
        f"  [ {lean_law_entries}\n  ]",
        "",
        "def aymAnnulmentLedger : List (Nat × Nat) :=",
        f"  [ {lean_aym_entries}\n  ]",
        "",
        "def checkedIntraRefs : List (Nat × Nat × Nat) :=",
        lean_intra_block,
        "",
        "def aymCollisionWitnesses : List (Nat × Nat × Nat × Nat) :=",
        lean_col_block,
        "",
        "def intraRefResolves (laws : List ParsedLaw) (r : Nat × Nat × Nat) : Bool :=",
        "  match laws.find? (fun l => l.kanunNo == r.1) with",
        "  | some l => r.2.2 ∈ l.articles",
        "  | none => false",
        "",
        "def collisionInAymLedger (ledger : List (Nat × Nat)) (c : Nat × Nat × Nat × Nat) : Bool :=",
        "  (c.2.2.1, c.2.2.2) ∈ ledger",
        "",
        "theorem rg_laws_nonempty : 0 < parsedLaws.length := by decide",
        "",
        "theorem rg_aym_ledger_nonempty : 0 < aymAnnulmentLedger.length := by decide",
        "",
        f"theorem rg_intra_refs_audit_exact :",
        f"    (checkedIntraRefs.filter (fun r => !intraRefResolves parsedLaws r)).length = {lean_intra_dangling} := by decide",
        "",
        "theorem rg_aym_collisions_verified_in_ledger :",
        "    aymCollisionWitnesses.all (collisionInAymLedger aymAnnulmentLedger) = true := by decide",
        "",
        f"theorem rg_consecutive_laws_count :",
        f"    (parsedLaws.filter (fun l => TrLaw.Struct.maddeArdisikMi l.articles)).length = {sum(1 for lw in lean_laws_list if lw['consecutive_from_1'])} := by decide",
        "",
        "end TrLaw.Corpus.ResmiGazeteAudit",
        "",
    ]
    LEAN_OUT.write_text("\n".join(lean_lines), encoding="utf-8")
    print(json.dumps(audit_obj["summary"], indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
