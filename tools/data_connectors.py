#!/usr/bin/env python3
"""
data_connectors.py — Dual-Channel Turkish Legal Data Connectors
===============================================================
Copyright 2026 ITouch Systems (Cukurova University Technopark).
Licensed under the Apache License, Version 2.0.

Provides two complementary data ingestion channels:
- Channel A (Official Public Source, Law No. 5846 FSEK Art. 31 + TabiBERT Apache-2.0):
  `OfficialMevzuatConnector` targeting `resmigazete.gov.tr` and `mevzuat.gov.tr`.
- Channel B (Direct Hugging Face Dataset Connectors):
  `MorfagenConnector` (`morfagen/ResmiGazete_Jsonl`, `morfagen/Morfagen_TBMM_Tutanak`)
  and `BounTabilabConnector` (`boun-tabilab/TabiBERT`, `turkish_parliamentary_data`,
  `PosUD-BOUN`, `PosUD-IMST`, `MultiNLI-TR`).
"""
from __future__ import annotations

import argparse
import json
import sys
import urllib.request
from dataclasses import dataclass
from typing import Any, Dict, Iterator, List, Optional

if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")

try:
    from tools.gunes_tr_law_parser import parse_statutory_text
except ImportError:
    from gunes_tr_law_parser import parse_statutory_text


@dataclass
class GazetteRecord:
    record_id: str
    tarih: str
    sayi: str
    mukerrer: str
    bolum: str
    kategori: str
    baslik: str
    url: str
    markdown: str
    source_channel: str


class OfficialMevzuatConnector:
    """Channel A: Direct public source connector (resmigazete.gov.tr / mevzuat.gov.tr, FSEK m.31)."""

    BASE_MEVZUAT = "https://www.mevzuat.gov.tr/MevzuatMetin"
    BASE_RG = "https://www.resmigazete.gov.tr"

    @staticmethod
    def build_law_pdf_url(tertip: int, kanun_no: str) -> str:
        return f"{OfficialMevzuatConnector.BASE_MEVZUAT}/1.{tertip}.{kanun_no}.pdf"

    @staticmethod
    def normalize_raw(
        kanun_no: str,
        title: str,
        text: str,
        tarih: str = "",
        url: str = "",
    ) -> GazetteRecord:
        return GazetteRecord(
            record_id=f"mevzuat-{kanun_no}",
            tarih=tarih,
            sayi="",
            mukerrer="",
            bolum="YASAMA BÖLÜMÜ",
            kategori="KANUNLAR",
            baslik=title,
            url=url or f"https://www.mevzuat.gov.tr/mevzuat?MevzuatNo={kanun_no}&MevzuatTur=1&MevzuatTertip=5",
            markdown=text,
            source_channel="channel_a_fsek31",
        )


class MorfagenConnector:
    """Channel B1: Direct streaming connector for `morfagen/ResmiGazete_Jsonl` & `Morfagen_TBMM_Tutanak`."""

    RG_JSONL_TEMPLATE = "https://huggingface.co/datasets/morfagen/ResmiGazete_Jsonl/resolve/main/data/{year}.jsonl"
    TBMM_DATASET_ID = "morfagen/Morfagen_TBMM_Tutanak"

    CATALOG: Dict[str, Dict[str, str]] = {
        "ResmiGazete_Jsonl": {
            "hf_id": "morfagen/ResmiGazete_Jsonl",
            "channel": "channel_b1_morfagen",
            "kind": "dataset",
            "license": "open-hf",
            "role": "2005-2026 Official Gazette JSONL archive (84,507 records; 2022-2026 audited in ResmiGazeteAudit.lean)",
        },
        "ResmiGazete": {
            "hf_id": "morfagen/ResmiGazete",
            "channel": "channel_b1_morfagen",
            "kind": "dataset",
            "license": "open-hf",
            "role": "Structured Turkish Official Gazette corpus",
        },
        "ResmiGazete_PDF": {
            "hf_id": "morfagen/ResmiGazete_PDF",
            "channel": "channel_b1_morfagen",
            "kind": "dataset",
            "license": "open-hf",
            "role": "Official Gazette primary PDF archive",
        },
        "Morfagen_TBMM_Tutanak": {
            "hf_id": "morfagen/Morfagen_TBMM_Tutanak",
            "channel": "channel_b1_morfagen",
            "kind": "dataset",
            "license": "open-hf",
            "role": "TBMM parliamentary minutes (1937-2024, 1.4M pages) for legislative intent research",
        },
        "OngunOCR": {
            "hf_id": "morfagen/OngunOCR",
            "channel": "channel_b1_morfagen",
            "kind": "tool",
            "license": "open-hf",
            "role": "Turkish legal OCR pipeline for historical Gazette scans",
        },
    }

    @classmethod
    def get_catalog(cls) -> Dict[str, Dict[str, str]]:
        return dict(cls.CATALOG)

    @staticmethod
    def parse_jsonl_line(line: str) -> GazetteRecord:
        obj = json.loads(line)
        return GazetteRecord(
            record_id=str(obj.get("id", "")),
            tarih=str(obj.get("tarih", "")),
            sayi=str(obj.get("sayi", "")),
            mukerrer=str(obj.get("mukerrer", "")),
            bolum=str(obj.get("bolum", "")),
            kategori=str(obj.get("kategori", "")),
            baslik=str(obj.get("baslik", "")),
            url=str(obj.get("url", "")),
            markdown=str(obj.get("markdown", "")),
            source_channel="channel_b_morfagen_rg",
        )

    @classmethod
    def stream_year(cls, year: int, limit: Optional[int] = None, timeout: int = 30) -> Iterator[GazetteRecord]:
        url = cls.RG_JSONL_TEMPLATE.format(year=year)
        req = urllib.request.Request(url, headers={"User-Agent": "lean-tr-law/0.4.1"})
        count = 0
        with urllib.request.urlopen(req, timeout=timeout) as resp:
            for raw_line in resp:
                line = raw_line.decode("utf-8", errors="replace").strip()
                if not line:
                    continue
                yield cls.parse_jsonl_line(line)
                count += 1
                if limit is not None and count >= limit:
                    break

    @staticmethod
    def filter_aym_decisions(records: List[GazetteRecord]) -> List[GazetteRecord]:
        def _is_aym(text: str) -> bool:
            up = text.replace("i", "I").replace("İ", "I").upper()
            return "ANAYASA MAHKEMES" in up

        return [
            r for r in records
            if _is_aym(r.kategori)
            or _is_aym(r.baslik)
            or r.bolum.upper() == "YARGI BÖLÜMÜ"
        ]

    @staticmethod
    def filter_kanunlar(records: List[GazetteRecord]) -> List[GazetteRecord]:
        return [r for r in records if "KANUN" in r.kategori.upper()]


class BounTabilabConnector:
    """Channel B2: Direct catalog & loader specs for `boun-tabilab` models and Turkish NLP datasets."""

    CATALOG: Dict[str, Dict[str, str]] = {
        "TabiBERT": {
            "hf_id": "boun-tabilab/TabiBERT",
            "channel": "channel_b2_boun_tabilab",
            "kind": "model",
            "license": "apache-2.0",
            "role": "Long-context Turkish ModernBERT encoder (Apache-2.0 licensed optional semantic pre-filter)",
        },
        "GNACT": {
            "hf_id": "boun-tabilab/turkish_parliamentary_data",
            "channel": "channel_b2_boun_tabilab",
            "kind": "dataset",
            "license": "cc-by-nc-sa-4.0",
            "role": "Grand National Assembly Corpus of Turkiye (1920-present legislative history)",
        },
        "PosUD-BOUN": {
            "hf_id": "boun-tabilab/PosUD-BOUN",
            "channel": "channel_b2_boun_tabilab",
            "kind": "dataset",
            "license": "academic-ud",
            "role": "Morphology & lemma benchmark for gunes_tr_law_parser.py",
        },
        "PosUD-IMST": {
            "hf_id": "boun-tabilab/PosUD-IMST",
            "channel": "channel_b2_boun_tabilab",
            "kind": "dataset",
            "license": "academic-ud",
            "role": "Secondary Turkish UD morphology benchmark",
        },
        "MultiNLI-TR": {
            "hf_id": "boun-tabilab/MultiNLI-TR",
            "channel": "channel_b2_boun_tabilab",
            "kind": "dataset",
            "license": "academic",
            "role": "392K Turkish entailment/contradiction benchmark for Lean vs NLI comparison",
        },
        "SNLI-TR": {
            "hf_id": "boun-tabilab/SNLI-TR",
            "channel": "channel_b2_boun_tabilab",
            "kind": "dataset",
            "license": "academic",
            "role": "Turkish natural language inference benchmark for normative entailment testing",
        },
        "Scifact-TR": {
            "hf_id": "boun-tabilab/Scifact-TR",
            "channel": "channel_b2_boun_tabilab",
            "kind": "dataset",
            "license": "academic",
            "role": "Turkish claim-evidence verification benchmark",
        },
    }

    @classmethod
    def get_catalog(cls) -> Dict[str, Dict[str, str]]:
        return dict(cls.CATALOG)


class TreatySourceCatalog:
    """Channel A2: Official UN Treaty Collection, UN Documents, and Council of Europe primary PDFs."""

    CATALOG: Dict[str, Dict[str, str]] = {
        "UN_ICCPR_OP": {
            "url": "https://treaties.un.org/doc/publication/unts/volume%20999/volume-999-i-14668-english.pdf",
            "channel": "channel_a2_official_treaties",
            "kind": "primary-pdf",
            "license": "public-treaty",
            "role": "ICCPR (53 articles) & First Optional Protocol (14 articles), UNTS Vol. 999",
        },
        "UN_GC29": {
            "url": "https://documents.un.org/api/symbol/access?s=CCPR/C/21/Rev.1/Add.11&l=en&t=pdf",
            "channel": "channel_a2_official_treaties",
            "kind": "primary-pdf",
            "license": "public-un-doc",
            "role": "UN HRC General Comment No. 29 (States of Emergency, Art. 4)",
        },
        "UN_GC32": {
            "url": "https://documents.un.org/api/symbol/access?s=CCPR/C/GC/32&l=en&t=pdf",
            "channel": "channel_a2_official_treaties",
            "kind": "primary-pdf",
            "license": "public-un-doc",
            "role": "UN HRC General Comment No. 32 (Fair Trial, Art. 14)",
        },
        "UN_GC34": {
            "url": "https://documents.un.org/api/symbol/access?s=CCPR/C/GC/34&l=en&t=pdf",
            "channel": "channel_a2_official_treaties",
            "kind": "primary-pdf",
            "license": "public-un-doc",
            "role": "UN HRC General Comment No. 34 (Freedom of Opinion & Expression, Art. 19)",
        },
        "COE_ECHR_EN": {
            "url": "https://www.echr.coe.int/documents/d/echr/convention_ENG",
            "channel": "channel_a2_official_treaties",
            "kind": "primary-pdf",
            "license": "public-treaty",
            "role": "European Convention on Human Rights (English, 59 articles)",
        },
        "COE_ECHR_TR": {
            "url": "https://www.echr.coe.int/documents/d/echr/convention_TUR",
            "channel": "channel_a2_official_treaties",
            "kind": "primary-pdf",
            "license": "public-treaty",
            "role": "Avrupa Insan Haklari Sozlesmesi (Turkish, 59 articles, 1:1 EN parity)",
        },
    }

    @classmethod
    def get_catalog(cls) -> Dict[str, Dict[str, str]]:
        return dict(cls.CATALOG)


def get_full_dataset_catalog() -> Dict[str, Dict[str, Dict[str, str]]]:
    """Return all categorized dataset/model sources across Channels A & B."""
    return {
        "channel_a1_official_tr": {
            "mevzuat_gov_tr": {
                "url": "https://www.mevzuat.gov.tr",
                "channel": "channel_a1_official_tr",
                "kind": "official-statute-portal",
                "license": "FSEK-m31-public-domain",
                "role": "Consolidated Turkish statutes & 39 SHA-256 verbatim anchors",
            },
            "resmigazete_gov_tr": {
                "url": "https://www.resmigazete.gov.tr",
                "channel": "channel_a1_official_tr",
                "kind": "official-gazette",
                "license": "FSEK-m31-public-domain",
                "role": "Daily Official Gazette & Constitutional Court rulings",
            },
        },
        "channel_a2_official_treaties": TreatySourceCatalog.get_catalog(),
        "channel_b1_morfagen": MorfagenConnector.get_catalog(),
        "channel_b2_boun_tabilab": BounTabilabConnector.get_catalog(),
        "channel_b3_eonurk_tr_law": {
            "mevzuat_citation_graph": {
                "url": "https://github.com/eonurk/TR-law",
                "channel": "channel_b3_eonurk_tr_law",
                "kind": "citation-graph-json",
                "license": "MIT",
                "author": "E O Karakaslar (@eonurkara)",
                "role": "Consolidated mevzuat.gov.tr citation graph (5,144 instruments, 59,783 refs, 1,174 broken refs, 70 AYM-annulled refs, 92 bill-lint checks; commit 8c3f98f)",
            },
        },
        "channel_b4_lexifina_turkey_law": {
            "turkey_law_temporal_audit": {
                "url": "https://github.com/lexifina/turkey-law",
                "channel": "channel_b4_lexifina_turkey_law",
                "kind": "git-versioned-law-and-vulnerabilities",
                "license": "CC0-1.0 + FSEK-m31",
                "author": "Lexifina (global-law project)",
                "role": "Git-versioned Turkish statutory history (908 laws, 280 with 1,187 historical versions) + 8,998 temporal/mechanical vulnerability flags across 9 categories (319 reviewed, 28 rebuttal-surviving; commit 9c398d4)",
            },
        },
    }


def main() -> int:
    ap = argparse.ArgumentParser(description="lean-tr-law dual-channel data connector")
    ap.add_argument("--sample-morfagen", type=int, default=None, help="Stream N records from morfagen/ResmiGazete_Jsonl for given year")
    ap.add_argument("--limit", type=int, default=3, help="Maximum records to stream")
    ap.add_argument("--list-boun", action="store_true", help="Print boun-tabilab connector catalog")
    args = ap.parse_args()

    if args.list_boun:
        print(json.dumps(BounTabilabConnector.get_catalog(), indent=2, ensure_ascii=False))

    if args.sample_morfagen is not None:
        recs = list(MorfagenConnector.stream_year(args.sample_morfagen, limit=args.limit))
        print(f"Streamed {len(recs)} records from morfagen/ResmiGazete_Jsonl ({args.sample_morfagen}):")
        for r in recs:
            clauses = parse_statutory_text(r.markdown[:4000], kanun_no=r.sayi or "RG")
            total_refs = sum(len(c.cross_refs) for c in clauses)
            print(
                f"  - [{r.tarih} | Sayi {r.sayi}] {r.kategori}: {r.baslik[:70]} "
                f"(clauses={len(clauses)}, cross_refs={total_refs})"
            )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
