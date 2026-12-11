#!/usr/bin/env python3
"""
gunes_tr_law_parser.py — Deterministic O(L) Turkish Statutory Morpho-Semantic Parser
===================================================================================
Copyright 2026 ITouch Systems (Cukurova University Technopark).
Licensed under the Apache License, Version 2.0.

Inspired by the Gunes Dili `1 Ek = 1 Islev` DFA principle: deterministically extracts
Turkish article/subdivision headings, agglutinative cross-references, deontic modality,
Turkish override operators, and repealed/AYM-annulled markers without LLM hallucination,
and emits Lean 4 `TrLaw.Struct.Madde` / `TrLaw.Struct.Atif` definitions.
"""
from __future__ import annotations

import re
import sys
from dataclasses import dataclass, field
from typing import Dict, List, Optional, Tuple

if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")

ORDINAL_WORDS: Dict[str, str] = {
    "birinci": "1", "ikinci": "2", "üçüncü": "3", "ucuncu": "3",
    "dördüncü": "4", "dorduncu": "4", "beşinci": "5", "besinci": "5",
    "altıncı": "6", "altinci": "6", "yedinci": "7", "sekizinci": "8",
    "dokuzuncu": "9", "onuncu": "10", "on birinci": "11", "on ikinci": "12",
    "on yedinci": "17", "son": "son",
}

HEADING_RE = re.compile(
    r"^\s*(?:\*{0,2})\s*(GEÇİCİ\s+MADDE|EK\s+MADDE|MADDE)\s+(\d+)\b",
    re.IGNORECASE | re.MULTILINE,
)

FIKRA_START_RE = re.compile(r"^\s*\((\d+)\)\s+", re.MULTILINE)
BENT_START_RE = re.compile(r"^\s*([a-zçğıöşü]{1,2})\)\s+", re.MULTILINE)

CROSS_REF_RE = re.compile(
    r"(?:(\d{3,5})\s+sayılı\s+(?:[A-ZÇĞİÖŞÜa-zçğıöşü\s]{0,45}?)(?:Kanun(?:unun|un|u|a|da|dan)?|Anayasa(?:sının|nın|sı|ya|da|dan)?)\s+)?"
    r"(\d+)\s*(?:[’']?(?:inci|ıncı|üncü|uncu|nci|ncı|ncü|ncu))?\s+madde(?:sinin|sine|sinde|sinden|si|nin|ne|nde|nden|yi|ye|de|den|n)?\s*"
    r"(?:(?:(\d+|" + "|".join(ORDINAL_WORDS.keys()) + r")\.?\s*fıkra(?:sı|sının|sına|sında|sından)?)\s*)?"
    r"(?:(?:\(([a-zçğıöşü0-9]{1,3})\)|([a-zçğıöşü])\s+bendi(?:nin|ne|nde|nden)?))?",
    re.IGNORECASE,
)

OVERRIDE_PATTERNS: List[Tuple[str, re.Pattern]] = [
    ("sakliKalmakKaydiyla", re.compile(r"saklı\s+kalmak\s+kaydıyla", re.IGNORECASE)),
    ("bakilmaksizin", re.compile(r"bakılmaksızın|aykırı\s+hüküm\s+olsa\s+dahi", re.IGNORECASE)),
    ("aksineHukumBulunmadikca", re.compile(r"aksine\s+hüküm\s+bulunmadıkça", re.IGNORECASE)),
    ("istisna", re.compile(r"\bistisna(?:sı|ları|dır)?\b", re.IGNORECASE)),
    ("sayilir", re.compile(r"\bsayılır\b|\bkabul\s+edilir\b", re.IGNORECASE)),
]

DEONTIC_PATTERNS: List[Tuple[str, re.Pattern]] = [
    ("mustNot", re.compile(r"\byasaktır\b|\bişlenemez\b|\baktarılamaz\b|\bolamaz\b|\byapılamaz\b|\bverilemez\b", re.IGNORECASE)),
    ("mayNot", re.compile(r"\buygulanmaz\b|\baranmaz\b|\bmuaftır\b|\bzorunda\s+değildir\b", re.IGNORECASE)),
    ("must", re.compile(r"\bzorunludur\b|\buygulanır\b|\bhükmolunur\b|\byükümlüdür\b|\bbildirilir\b|\bsonuçlandırır\b|\bmecburidir\b|[a-zçğıöşü]+(?:meli|malı)dır\b", re.IGNORECASE)),
    ("may", re.compile(r"\bserbesttir\b|[a-zçğıöşü]+(?:ebilir|abilir)\b", re.IGNORECASE)),
]

STATUS_MULGA_RE = re.compile(r"\(\s*mülga\b|\bmülga(?:dır)?\b|yürürlükten\s+kaldırılmıştır", re.IGNORECASE)
STATUS_AYM_RE = re.compile(r"Anayasa\s+Mahkemesinin.*?iptal\s+edil", re.IGNORECASE | re.DOTALL)


@dataclass
class CrossRef:
    kanun_no: Optional[str]
    madde_no: str
    fikra_no: Optional[str]
    bent_no: Optional[str]
    raw_span: str

    def to_yol(self) -> str:
        parts = []
        if self.fikra_no:
            parts.append(self.fikra_no)
        if self.bent_no:
            parts.append(self.bent_no)
        return "/".join(parts) if parts else "1"


@dataclass
class ParsedClause:
    kanun_no: str
    madde_id: str
    durum: str
    deontic: str
    overrides: List[str] = field(default_factory=list)
    cross_refs: List[CrossRef] = field(default_factory=list)
    subdivisions: List[str] = field(default_factory=list)
    raw_text: str = ""


def _norm_ordinal(tok: Optional[str]) -> Optional[str]:
    if not tok:
        return None
    low = tok.strip().lower()
    if low in ORDINAL_WORDS:
        return ORDINAL_WORDS[low]
    return low


def detect_status(text: str) -> str:
    if STATUS_AYM_RE.search(text):
        return "aymIptal"
    if STATUS_MULGA_RE.search(text):
        return "mulga"
    return "yururlukte"


def detect_deontic(text: str) -> str:
    for norm, pat in DEONTIC_PATTERNS:
        if pat.search(text):
            return norm
    return "may"


def detect_overrides(text: str) -> List[str]:
    return [name for name, pat in OVERRIDE_PATTERNS if pat.search(text)]


def extract_cross_refs(text: str, default_kanun: str = "") -> List[CrossRef]:
    refs: List[CrossRef] = []
    for m in CROSS_REF_RE.finditer(text):
        kanun = m.group(1) or (default_kanun or None)
        madde = m.group(2)
        fikra = _norm_ordinal(m.group(3))
        bent = (m.group(4) or m.group(5))
        if bent:
            bent = bent.lower()
        refs.append(CrossRef(
            kanun_no=kanun,
            madde_no=madde,
            fikra_no=fikra,
            bent_no=bent,
            raw_span=m.group(0).strip(),
        ))
    return refs


def parse_statutory_text(text: str, kanun_no: str = "0000") -> List[ParsedClause]:
    headings = list(HEADING_RE.finditer(text))
    if not headings:
        subs = [m.group(1) for m in FIKRA_START_RE.finditer(text)] or ["1"]
        return [ParsedClause(
            kanun_no=kanun_no,
            madde_id="1",
            durum=detect_status(text),
            deontic=detect_deontic(text),
            overrides=detect_overrides(text),
            cross_refs=extract_cross_refs(text, kanun_no),
            subdivisions=subs,
            raw_text=text.strip(),
        )]

    clauses: List[ParsedClause] = []
    for idx, h in enumerate(headings):
        start = h.start()
        end = headings[idx + 1].start() if idx + 1 < len(headings) else len(text)
        chunk = text[start:end].strip()
        kind = h.group(1).upper()
        num = h.group(2)
        if "GEÇİCİ" in kind:
            mid = f"Geçici {num}"
            default_durum = "gecici"
        elif "EK" in kind:
            mid = f"Ek {num}"
            default_durum = "ek"
        else:
            mid = num
            default_durum = "yururlukte"

        durum = detect_status(chunk)
        if durum == "yururlukte":
            durum = default_durum

        fikras = [m.group(1) for m in FIKRA_START_RE.finditer(chunk)]
        bents = [m.group(1).lower() for m in BENT_START_RE.finditer(chunk)]
        subs = fikras + bents if (fikras or bents) else ["1"]

        clauses.append(ParsedClause(
            kanun_no=kanun_no,
            madde_id=mid,
            durum=durum,
            deontic=detect_deontic(chunk),
            overrides=detect_overrides(chunk),
            cross_refs=extract_cross_refs(chunk, kanun_no),
            subdivisions=subs,
            raw_text=chunk,
        ))
    return clauses


def emit_lean_madde(clause: ParsedClause, var_name: Optional[str] = None) -> str:
    safe_id = re.sub(r"[^A-Za-z0-9_]", "_", clause.madde_id.lower())
    vname = var_name or f"m_{clause.kanun_no}_{safe_id}"
    subs_str = ", ".join(f'("{s}", .{clause.durum})' for s in clause.subdivisions)
    quote_clean = clause.raw_text.replace('"', '\\"').replace("\n", " ")[:180]
    return (
        f'def {vname} : TrLaw.Struct.Madde :=\n'
        f'  {{ kanunNo := "{clause.kanun_no}", id := "{clause.madde_id}", durum := .{clause.durum},\n'
        f'    altBirimler := [{subs_str}],\n'
        f'    alinti := "{quote_clean}" }}'
    )


if __name__ == "__main__":
    sample = (
        "MADDE 18 – (1) Bu Kanunun; "
        "10 uncu maddesinde öngörülen aydınlatma yükümlülüğünü yerine getirmeyenler, "
        "9 uncu maddenin beşinci fıkrasında öngörülen bildirim yükümlülüğünü yerine getirmeyenler "
        "hakkında diğer kanunlarda yer alan hükümler saklı kalmak kaydıyla idari para cezası uygulanır."
    )
    parsed = parse_statutory_text(sample, kanun_no="6698")
    for c in parsed:
        print(f"Madde={c.madde_id} | durum={c.durum} | deontic={c.deontic} | overrides={c.overrides}")
        for r in c.cross_refs:
            print(f"  -> Ref Kanun={r.kanun_no} m.{r.madde_no} yol={r.to_yol()} ({r.raw_span})")
        print(emit_lean_madde(c))
