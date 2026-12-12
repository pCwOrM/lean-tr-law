#!/usr/bin/env python3
"""
verify_golden.py — Differential Lean 4 vs Python Golden Vector Parity Checker
=============================================================================
Copyright 2026 ITouch Systems (Cukurova University Technopark).
Licensed under the Apache License, Version 2.0.

Executes `lake exe trlaw_eval`, compares all 84 outputs against an independent
Python reference model, and writes `docs/golden_vectors_report.json`.
"""
from __future__ import annotations

import json
import subprocess
import sys
from pathlib import Path
from typing import Any, Dict, List

if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")

REPO_ROOT = Path(__file__).resolve().parent.parent
REPORT_PATH = REPO_ROOT / "docs" / "golden_vectors_report.json"


def py_ihbar(ay: int) -> int:
    if ay < 6:
        return 14
    if ay < 18:
        return 28
    if ay < 36:
        return 42
    return 56


def py_yillik_izin(yil: int, yas: int, yer_alti: bool) -> int:
    if yil < 1:
        return 0
    base = 14 if yil <= 5 else (20 if yil < 15 else 26)
    if yas <= 18 or yas >= 50:
        base = max(base, 20)
    return base + (4 if yer_alti else 0)


def py_kira_artis(eski: int, soz_num: int, tufe_num: int) -> int:
    rate = min(soz_num, tufe_num)
    return eski + (eski * rate) // 100


def expected_vectors() -> Dict[str, str]:
    return {
        "ot_01": "belirsiz",
        "ot_02": "ihlal",
        "ot_03": "catisma",
        "ot_04": "saglandi",
        "ot_05": "belirsiz",
        "ot_06": "belirsiz",
        "hi_01": "true",
        "hi_02": "true",
        "aym_01": "true",
        "aym_02": "false",
        "m90_01": "true",
        "m90_02": "false",
        "m90_03": "belirsiz",
        "m90_04": "ihlal",
        "m90_05": "ihlal",
        "m90_06": "belirsiz",
        "m90_07": "saglandi",
        "isk_01": str(py_ihbar(5)),
        "isk_02": str(py_ihbar(6)),
        "isk_03": str(py_ihbar(18)),
        "isk_04": str(py_ihbar(36)),
        "isk_05": str(py_yillik_izin(0, 25, False)),
        "isk_06": str(py_yillik_izin(2, 50, False)),
        "isk_07": str(py_yillik_izin(15, 40, True)),
        "isk_08": str((200 * 3) // 2),
        "isk_09": str(min(60000, 41828) * 5),
        "isk_10": "belirsiz",
        "tbk_01": str(py_kira_artis(10000, 60, 45)),
        "tbk_02": str(py_kira_artis(10000, 25, 45)),
        "tbk_03": "belirsiz",
        "tbk_04": "ihlal",
        "tbk_05": str(1000 - 350),
        "tbk_06": "0",
        "ttk_01": "true",
        "ttk_02": "false",
        "ttk_03": str(max(10 * 66667, 2000 * 200)),
        "ttk_04": str(max(1 * 66667, 500 * 200)),
        "ttk_05": str(min(900000, max(10 * 66667, 2000 * 200))),
        "ttk_06": "belirsiz",
        "ttk_07": "ihlal",
        "vuk_01": str((10000 * 1) // 2),
        "vuk_02": str((10000 * 3) // 1),
        "kdv_01": str((1000 * 1) // 100),
        "kdv_02": str((1000 * 10) // 100),
        "kdv_03": str((1000 * 20) // 100),
        "kdv_04": str(1000 + (1000 * 20) // 100),
        "fsek_01": "serbestResmiMevzuat",
        "fsek_02": "korumaAltinda",
        "fsek_03": "kamuMaliSureDoldu",
        "tkhk_01": "saglandi",
        "tkhk_02": "ihlal",
        "tkhk_03": "saglandi",
        "alg_01": str(12 % 9),
        "alg_02": "true",
        "alg_03": "true",
        "alg_04": "42",
        "tmk_01": str((800000 * 1) // 4),
        "tmk_02": str((800000 * 3) // 4),
        "tmk_03": str((800000 * 5) // 8),
        "tmk_04": str((800000 * 3) // 8),
        "tmk_05": str(450000 - (800000 * 3) // 8),
        "tmk_06": "0",
        "tck7_01": "24",
        "tck7_02": "18",
        "tck7_03": "24",
        "tck7_04": "ihlal",
        "rep_01": "false",
        "rep_02": "true",
        "rep_03": "true",
        "hmk_01": "303",
        "hmk_02": "141",
        "hmk_03": "250",
        "tb_01": "true",
        "tb_02": "ihlal",
        "tb_03": "belirsiz",
        "tb_04": "ihlal",
        "tb_05": "belirsiz",
        "tb_06": "saglandi",
        "tb_07": "ihlal",
        "tb_08": "saglandi",
        "tb_09": "belirsiz",
        "tb_10": "120",
        "tb_11": "ihlal",
        "tb_12": "saglandi",
        "yg_01": "3",
        "yg_02": "3",
        "yg_03": "true",
        "yg_04": "saglandi",
        "yg_05": "ihlal",
        "yg_06": "ihlal",
        "yg_07": "true",
        "yg_08": "ihlal",
    }


def verify_golden_vectors() -> Dict[str, Any]:
    proc = subprocess.run(
        ["lake", "exe", "trlaw_eval"],
        cwd=str(REPO_ROOT),
        capture_output=True,
        text=True,
        encoding="utf-8",
        errors="replace",
    )
    if proc.returncode != 0:
        raise RuntimeError(f"lake exe trlaw_eval failed (rc={proc.returncode}): {proc.stderr}")

    payload = json.loads(proc.stdout.strip())
    lean_map = {item["id"]: item["output"] for item in payload.get("vectors", [])}
    exp = expected_vectors()

    mismatches: List[Dict[str, str]] = []
    for vid, want in exp.items():
        got = lean_map.get(vid)
        if got != want:
            mismatches.append({"id": vid, "expected": want, "got": str(got)})

    extra = sorted(set(lean_map.keys()) - set(exp.keys()))
    report = {
        "total": len(exp),
        "passed": len(exp) - len(mismatches),
        "mismatches": mismatches,
        "extra_ids": extra,
        "all_passed": len(mismatches) == 0 and not extra,
    }
    REPORT_PATH.parent.mkdir(parents=True, exist_ok=True)
    REPORT_PATH.write_text(json.dumps(report, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    return report


def main() -> int:
    rep = verify_golden_vectors()
    print(f"Golden parity: {rep['passed']}/{rep['total']} passed | all_passed={rep['all_passed']}")
    if not rep["all_passed"]:
        print("Mismatches:", rep["mismatches"], rep["extra_ids"])
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())