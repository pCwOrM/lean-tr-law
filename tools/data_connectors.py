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
        req = urllib.request.Request(url, headers={"User-Agent": "lean-tr-law/0.3.1"})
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
        return [
            r for r in records
            if "ANAYASA MAHKEMESİ" in r.kategori.upper()
            or "ANAYASA MAHKEMESİ" in r.baslik.upper()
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
            "kind": "model",
            "license": "apache-2.0",
            "role": "Long-context Turkish ModernBERT encoder (Apache-2.0 licensed optional semantic pre-filter)",
        },
        "GNACT": {
            "hf_id": "boun-tabilab/turkish_parliamentary_data",
            "kind": "dataset",
            "license": "cc-by-nc-sa-4.0",
            "role": "Grand National Assembly Corpus of Turkiye (1920-present legislative history)",
        },
        "PosUD-BOUN": {
            "hf_id": "boun-tabilab/PosUD-BOUN",
            "kind": "dataset",
            "license": "academic-ud",
            "role": "Morphology & lemma benchmark for gunes_tr_law_parser.py",
        },
        "PosUD-IMST": {
            "hf_id": "boun-tabilab/PosUD-IMST",
            "kind": "dataset",
            "license": "academic-ud",
            "role": "Secondary Turkish UD morphology benchmark",
        },
        "MultiNLI-TR": {
            "hf_id": "boun-tabilab/MultiNLI-TR",
            "kind": "dataset",
            "license": "academic",
            "role": "392K Turkish entailment/contradiction benchmark for Lean vs NLI comparison",
        },
    }

    @classmethod
    def get_catalog(cls) -> Dict[str, Dict[str, str]]:
        return dict(cls.CATALOG)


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
