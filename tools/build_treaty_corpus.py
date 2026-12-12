#!/usr/bin/env python3
"""
build_treaty_corpus.py — Official International Human-Rights Treaty Corpus Parser & Lean 4 Audit
==================================================================================================
Copyright 2026 ITouch Systems (Cukurova University Technopark).
Licensed under the Apache License, Version 2.0.

Downloads and parses 6 official primary PDFs from UN Treaty Collection, UN Documents,
and the European Court of Human Rights (Council of Europe):
  1. ICCPR + OP-ICCPR (UNTS Vol. 999, I-14668)
  2. UN HRC General Comment No. 29 (CCPR/C/21/Rev.1/Add.11)
  3. UN HRC General Comment No. 32 (CCPR/C/GC/32)
  4. UN HRC General Comment No. 34 (CCPR/C/GC/34)
  5. ECHR English Official Text (echr.coe.int)
  6. ECHR Turkish Official Text (echr.coe.int)

Outputs:
  - data/treaty_corpus_audit.json & docs/treaty_corpus_audit.json
  - TrLaw/Corpus/TreatyAudit.lean (zero Mathlib, 0 sorry, 0 native_decide)
"""
from __future__ import annotations

import hashlib
import json
import re
import urllib.request
from pathlib import Path
from typing import Any, Dict, List, Set, Tuple

from pypdf import PdfReader

REPO_ROOT = Path(__file__).resolve().parent.parent
CACHE_DIR = REPO_ROOT / ".cache_pdfs"
DATA_JSON = REPO_ROOT / "data" / "treaty_corpus_audit.json"
DOCS_JSON = REPO_ROOT / "docs" / "treaty_corpus_audit.json"
LEAN_OUT = REPO_ROOT / "TrLaw" / "Corpus" / "TreatyAudit.lean"

SOURCES = [
    ("UN_ICCPR_OP", "ICCPR & Optional Protocol (UNTS Vol. 999)", "https://treaties.un.org/doc/publication/unts/volume%20999/volume-999-i-14668-english.pdf"),
    ("UN_GC29", "UN HRC General Comment No. 29 (CCPR/C/21/Rev.1/Add.11)", "https://documents.un.org/api/symbol/access?s=CCPR/C/21/Rev.1/Add.11&l=en&t=pdf"),
    ("UN_GC32", "UN HRC General Comment No. 32 (CCPR/C/GC/32)", "https://documents.un.org/api/symbol/access?s=CCPR/C/GC/32&l=en&t=pdf"),
    ("UN_GC34", "UN HRC General Comment No. 34 (CCPR/C/GC/34)", "https://documents.un.org/api/symbol/access?s=CCPR/C/GC/34&l=en&t=pdf"),
    ("COE_ECHR_EN", "European Convention on Human Rights (EN)", "https://www.echr.coe.int/documents/d/echr/convention_ENG"),
    ("COE_ECHR_TR", "Avrupa Insan Haklari Sozlesmesi (TR)", "https://www.echr.coe.int/documents/d/echr/convention_TUR"),
]


def fetch_pdf(key: str, url: str) -> Tuple[Path, str, int]:
    CACHE_DIR.mkdir(parents=True, exist_ok=True)
    dest = CACHE_DIR / f"{key}.pdf"
    if not dest.exists() or dest.stat().st_size < 1000:
        req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0 lean-tr-law/0.4.0"})
        with urllib.request.urlopen(req, timeout=45) as resp:
            raw = resp.read()
        dest.write_bytes(raw)
    raw_bytes = dest.read_bytes()
    return dest, hashlib.sha256(raw_bytes).hexdigest(), len(raw_bytes)


def extract_pdf_pages(path: Path) -> List[str]:
    reader = PdfReader(str(path))
    return [(page.extract_text() or "") for page in reader.pages]


def parse_iccpr_and_op(pages: List[str]) -> Tuple[List[int], List[int], List[Tuple[int, int]]]:
    full = "\n".join(pages)
    # Locate the English text of ICCPR (starts around "INTERNATIONAL COVENANT ON CIVIL AND POLITICAL RIGHTS")
    # and Optional Protocol (starts around "OPTIONAL PROTOCOL TO THE INTERNATIONAL COVENANT").
    # UNTS Vol. 999 has English, then French. Slice before the French text ("PACTE INTERNATIONAL").
    fr_idx = full.find("PACTE INTERNATIONAL RELATIF")
    en_text = full[:fr_idx] if fr_idx > 0 else full

    op_m = re.search(r"OPTIONAL\s+PROTOCOL\d*\s+TO\s+THE\s+INTERNATIONAL", en_text)
    iccpr_text = en_text[:op_m.start()] if op_m else en_text
    # Normalize known 1966 UNTS OCR glyph artifact (`Article 4L` -> `Article 41`)
    iccpr_text = re.sub(r"(?m)^(\s*A\s*rticle\s+)4L\b", r"\g<1>41", iccpr_text)
    op_text = en_text[op_m.start():] if op_m else ""

    art_pat = r"(?m)^\s*A\s*rticle\s+(\d{1,2})\b"
    iccpr_arts = sorted({int(m) for m in re.findall(art_pat, iccpr_text) if 1 <= int(m) <= 53})
    op_arts = sorted({int(m) for m in re.findall(art_pat, op_text) if 1 <= int(m) <= 14})

    # Extract internal cross-references inside ICCPR ("article 4", "articles 19 and 21", etc.)
    refs: Set[Tuple[int, int]] = set()
    current_art = 0
    for line in iccpr_text.splitlines():
        hm = re.match(r"^\s*A\s*rticle\s+(\d{1,2})\b", line)
        if hm:
            val = int(hm.group(1))
            if 1 <= val <= 53:
                current_art = val
            continue
        if current_art <= 0:
            continue
        for am in re.finditer(r"\b[Aa]rticles?\s+(\d{1,2})(?:\s*(?:,|and|or|to)\s*(\d{1,2}))*", line):
            for grp in re.findall(r"\d{1,2}", am.group(0)):
                tgt = int(grp)
                if 1 <= tgt <= 99:
                    refs.add((current_art, tgt))
    return iccpr_arts, op_arts, sorted(refs)


def parse_echr_en(pages: List[str]) -> Tuple[List[int], List[Tuple[int, int]]]:
    full = "\n".join(pages)
    # Stop before Protocol No. 1 ("PROTOCOL\n" or "FIRST PROTOCOL" / "Protocol No. 1")
    proto_m = re.search(r"(?m)^\s*(?:FIRST PROTOCOL|PROTOCOL TO THE CONVENTION|Protocol No\. 1\b)", full)
    conv_text = full[:proto_m.start()] if proto_m else full

    arts = sorted({int(m) for m in re.findall(r"(?m)^\s*ARTICLE\s+(\d{1,2})\b", conv_text) if 1 <= int(m) <= 59})
    refs: Set[Tuple[int, int]] = set()
    current_art = 0
    for line in conv_text.splitlines():
        hm = re.match(r"^\s*ARTICLE\s+(\d{1,2})\b", line)
        if hm:
            val = int(hm.group(1))
            if 1 <= val <= 59:
                current_art = val
            continue
        if current_art <= 0:
            continue
        for am in re.finditer(r"\b[Aa]rticles?\s+(\d{1,2})(?:\s*(?:,|and|or)\s*(\d{1,2}))*", line):
            for grp in re.findall(r"\d{1,2}", am.group(0)):
                tgt = int(grp)
                if 1 <= tgt <= 99:
                    refs.add((current_art, tgt))
    return arts, sorted(refs)


def parse_echr_tr(pages: List[str]) -> List[int]:
    full = "\n".join(pages)
    start_m = re.search(r"(?m)^\s*MADDE\s+1\b", full)
    body = full[start_m.start():] if start_m else full
    proto_m = re.search(r"(?m)^\s*EK\s+PROTOKOL\s*$", body)
    conv_text = body[:proto_m.start()] if proto_m else body
    return sorted({int(m) for m in re.findall(r"(?m)^\s*MADDE\s+(\d{1,2})\b", conv_text) if 1 <= int(m) <= 59})


def parse_gc_paragraphs_and_refs(pages: List[str], doc_key: str) -> Tuple[int, List[Tuple[str, int, int]]]:
    full = "\n".join(pages)
    paras = sorted({int(m) for m in re.findall(r"(?m)^\s*(\d{1,2})\.\s+[A-Z\"“]", full) if 1 <= int(m) <= 80})
    refs: Set[Tuple[str, int, int]] = set()
    current_para = 1
    for line in full.splitlines():
        pm = re.match(r"^\s*(\d{1,2})\.\s+[A-Z\"“]", line)
        if pm:
            current_para = int(pm.group(1))
        for am in re.finditer(r"\b[Aa]rticles?\s+(\d{1,2})(?:\s*(?:,|and|or)\s*(\d{1,2}))*", line):
            for grp in re.findall(r"\d{1,2}", am.group(0)):
                tgt = int(grp)
                if 1 <= tgt <= 53:
                    refs.add((doc_key, current_para, tgt))
    return (max(paras) if paras else 0), sorted(refs)


def main() -> int:
    source_meta = []
    texts: Dict[str, List[str]] = {}
    for key, label, url in SOURCES:
        path, sha, size = fetch_pdf(key, url)
        pages = extract_pdf_pages(path)
        texts[key] = pages
        source_meta.append({
            "id": key,
            "label": label,
            "url": url,
            "bytes": size,
            "pages": len(pages),
            "sha256": sha,
        })

    iccpr_arts, op_arts, iccpr_refs = parse_iccpr_and_op(texts["UN_ICCPR_OP"])
    echr_en_arts, echr_refs = parse_echr_en(texts["COE_ECHR_EN"])
    echr_tr_arts = parse_echr_tr(texts["COE_ECHR_TR"])

    gc29_count, gc29_refs = parse_gc_paragraphs_and_refs(texts["UN_GC29"], "gc29")
    gc32_count, gc32_refs = parse_gc_paragraphs_and_refs(texts["UN_GC32"], "gc32")
    gc34_count, gc34_refs = parse_gc_paragraphs_and_refs(texts["UN_GC34"], "gc34")
    gc_refs = gc29_refs + gc32_refs + gc34_refs

    iccpr_set = set(iccpr_arts)
    echr_set = set(echr_en_arts)

    iccpr_unresolved = [(s, t) for s, t in iccpr_refs if t not in iccpr_set]
    echr_unresolved = [(s, t) for s, t in echr_refs if t not in echr_set]
    gc_unresolved = [(d, p, t) for d, p, t in gc_refs if t not in iccpr_set]

    audit_obj: Dict[str, Any] = {
        "schema": "lean-tr-law.treaty_corpus_audit.v1",
        "sources": source_meta,
        "instruments": {
            "iccpr_articles": len(iccpr_arts),
            "op_iccpr_articles": len(op_arts),
            "echr_en_articles": len(echr_en_arts),
            "echr_tr_articles": len(echr_tr_arts),
            "echr_en_tr_parity": echr_en_arts == echr_tr_arts and len(echr_en_arts) == 59,
            "gc29_paragraphs": gc29_count,
            "gc32_paragraphs": gc32_count,
            "gc34_paragraphs": gc34_count,
        },
        "cross_references": {
            "iccpr_internal_total": len(iccpr_refs),
            "iccpr_internal_unresolved": len(iccpr_unresolved),
            "echr_internal_total": len(echr_refs),
            "echr_internal_unresolved": len(echr_unresolved),
            "gc_to_iccpr_total": len(gc_refs),
            "gc_to_iccpr_unresolved": len(gc_unresolved),
            "total_checked": len(iccpr_refs) + len(echr_refs) + len(gc_refs),
            "total_resolved": (len(iccpr_refs) - len(iccpr_unresolved)) + (len(echr_refs) - len(echr_unresolved)) + (len(gc_refs) - len(gc_unresolved)),
            "unresolved_samples": (
                [{"doc": "ICCPR", "src": s, "tgt": t} for s, t in iccpr_unresolved[:10]]
                + [{"doc": "ECHR", "src": s, "tgt": t} for s, t in echr_unresolved[:10]]
                + [{"doc": d.upper(), "src": p, "tgt": t} for d, p, t in gc_unresolved[:10]]
            ),
        },
    }

    DATA_JSON.parent.mkdir(parents=True, exist_ok=True)
    raw_json = json.dumps(audit_obj, indent=2, ensure_ascii=False) + "\n"
    DATA_JSON.write_text(raw_json, encoding="utf-8")
    DOCS_JSON.write_text(raw_json, encoding="utf-8")

    # Emit Lean 4 module
    LEAN_OUT.parent.mkdir(parents=True, exist_ok=True)
    lean_lines = [
        "import TrLaw.Struct.Basic",
        "",
        "/-!",
        "# TrLaw.Corpus.TreatyAudit: Machine-Checked Audit of Official UN & ECHR Treaty PDFs",
        "",
        "Copyright 2026 ITouch Systems (Cukurova University Technopark).",
        "Licensed under the Apache License, Version 2.0.",
        "",
        "Generated deterministically by `tools/build_treaty_corpus.py` from 6 official",
        "primary PDFs (UNTS Vol. 999 ICCPR/OP-ICCPR, UN Docs GC 29/32/34, CoE ECHR EN/TR).",
        "-/",
        "",
        "namespace TrLaw.Corpus.TreatyAudit",
        "set_option maxRecDepth 8192",
        "",
        "inductive TreatyDoc where",
        "  | iccpr | opIccpr | echrEn | echrTr | gc29 | gc32 | gc34",
        "  deriving DecidableEq, Repr, Inhabited",
        "",
        "structure TreatyCrossRef where",
        "  srcDoc  : TreatyDoc",
        "  srcUnit : Nat",
        "  tgtDoc  : TreatyDoc",
        "  tgtArt  : Nat",
        "  deriving DecidableEq, Repr, Inhabited",
        "",
        f"def iccprArticles : List Nat := {iccpr_arts}",
        f"def opIccprArticles : List Nat := {op_arts}",
        f"def echrEnArticles : List Nat := {echr_en_arts}",
        f"def echrTrArticles : List Nat := {echr_tr_arts}",
        f"def gc29ParaCount : Nat := {gc29_count}",
        f"def gc32ParaCount : Nat := {gc32_count}",
        f"def gc34ParaCount : Nat := {gc34_count}",
        "",
        "def iccprInternalRefs : List TreatyCrossRef :=",
        "  [ " + "\n  , ".join(f"⟨.iccpr, {s}, .iccpr, {t}⟩" for s, t in iccpr_refs) + "\n  ]",
        "",
        "def echrInternalRefs : List TreatyCrossRef :=",
        "  [ " + "\n  , ".join(f"⟨.echrEn, {s}, .echrEn, {t}⟩" for s, t in echr_refs) + "\n  ]",
        "",
        "def gcToIccprRefs : List TreatyCrossRef :=",
        "  [ " + "\n  , ".join(f"⟨.{d}, {p}, .iccpr, {t}⟩" for d, p, t in gc_refs) + "\n  ]",
        "",
        "def refResolves (r : TreatyCrossRef) : Bool :=",
        "  match r.tgtDoc with",
        "  | .iccpr => r.tgtArt ∈ iccprArticles",
        "  | .echrEn => r.tgtArt ∈ echrEnArticles",
        "  | .echrTr => r.tgtArt ∈ echrTrArticles",
        "  | .opIccpr => r.tgtArt ∈ opIccprArticles",
        "  | _ => false",
        "",
        "theorem iccpr_53_articles_parsed :",
        "    iccprArticles = List.range' 1 53 := by decide",
        "",
        "theorem op_iccpr_14_articles_parsed :",
        "    opIccprArticles = List.range' 1 14 := by decide",
        "",
        "theorem echr_en_tr_59_articles_parity :",
        "    echrEnArticles = echrTrArticles ∧ echrEnArticles = List.range' 1 59 := by decide",
        "",
        f"theorem iccpr_internal_refs_audit : (iccprInternalRefs.filter (fun r => !refResolves r)).length = {len(iccpr_unresolved)} := by decide",
        "",
        f"theorem echr_internal_refs_audit : (echrInternalRefs.filter (fun r => !refResolves r)).length = {len(echr_unresolved)} := by decide",
        "",
        f"theorem gc_to_iccpr_refs_audit : (gcToIccprRefs.filter (fun r => !refResolves r)).length = {len(gc_unresolved)} := by decide",
        "",
        "theorem treaty_corpus_refs_nonempty :",
        "    0 < iccprInternalRefs.length + echrInternalRefs.length + gcToIccprRefs.length := by decide",
        "",
        "end TrLaw.Corpus.TreatyAudit",
        "",
    ]
    LEAN_OUT.write_text("\n".join(lean_lines), encoding="utf-8")
    print(json.dumps(audit_obj["instruments"], indent=2))
    print(json.dumps(audit_obj["cross_references"], indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
