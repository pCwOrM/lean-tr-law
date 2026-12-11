#!/usr/bin/env python3
"""
lean_audit.py — Deterministic Lean 4 Zero-Sorry & Axiom Auditor for lean-tr-law
===============================================================================
Copyright 2026 ITouch Systems (Cukurova University Technopark).
Licensed under the Apache License, Version 2.0.

Scans all `.lean` files under `TrLaw/`, forbids `sorry`, `admit`, custom `axiom`,
`unsafe`, `native_decide`, and `implemented_by`, counts verified theorems/lemmas,
runs `lake env lean TrLaw/Verify.lean`, and writes `docs/verified_metrics.json`.
"""
from __future__ import annotations

import hashlib
import json
import os
import re
import subprocess
import sys
from pathlib import Path
from typing import Dict, List

if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")

REPO_ROOT = Path(__file__).resolve().parent.parent
TRLAW_DIR = REPO_ROOT / "TrLaw"
OUT_JSON = REPO_ROOT / "docs" / "verified_metrics.json"

FORBIDDEN_PATTERNS = [
    ("sorry", re.compile(r"\bsorry\b")),
    ("admit", re.compile(r"\badmit\b")),
    ("custom_axiom", re.compile(r"^\s*axiom\s+", re.MULTILINE)),
    ("unsafe", re.compile(r"^\s*unsafe\s+", re.MULTILINE)),
    ("native_decide", re.compile(r"\bnative_decide\b")),
    ("implemented_by", re.compile(r"@\[implemented_by")),
]

THEOREM_RE = re.compile(r"^\s*(?:private\s+|protected\s+)?(?:theorem|lemma)\s+([A-Za-z0-9_.']+)", re.MULTILINE)
ALLOWED_AXIOMS = {"propext", "Classical.choice", "Quot.sound"}
ORIGINAL_TRLAW_MARKERS = ("Hierarchy.lean", "AYM.lean", "DeonticTR.lean", "TrLaw/Struct/", "TrLaw/Acts/")


def strip_comments(src: str) -> str:
    src = re.sub(r"/-.*?-/", " ", src, flags=re.DOTALL)
    src = re.sub(r"--[^\n]*", " ", src)
    return src


def audit_lean_files() -> Dict:
    lean_files = sorted(TRLAW_DIR.rglob("*.lean"))
    violations: List[str] = []
    per_file: Dict[str, int] = {}
    total_theorems = 0
    original_trlaw_theorems = 0
    adapted_kernel_theorems = 0
    hasher = hashlib.sha256()

    for lf in lean_files:
        rel = lf.relative_to(REPO_ROOT).as_posix()
        raw = lf.read_text(encoding="utf-8")
        hasher.update(rel.encode("utf-8"))
        hasher.update(raw.encode("utf-8"))
        clean = strip_comments(raw)

        for label, pat in FORBIDDEN_PATTERNS:
            if pat.search(clean):
                violations.append(f"{rel}: forbidden token `{label}`")

        thms = THEOREM_RE.findall(clean)
        per_file[rel] = len(thms)
        total_theorems += len(thms)
        if any(m in rel for m in ORIGINAL_TRLAW_MARKERS):
            original_trlaw_theorems += len(thms)
        else:
            adapted_kernel_theorems += len(thms)

    verify_out = subprocess.run(
        ["lake", "env", "lean", "TrLaw/Verify.lean"],
        cwd=str(REPO_ROOT),
        capture_output=True,
        text=True,
        encoding="utf-8",
        errors="replace",
    )
    if verify_out.returncode != 0:
        violations.append(f"Verify.lean failed (rc={verify_out.returncode}): {verify_out.stderr}")

    axiom_lines = [l.strip() for l in verify_out.stdout.splitlines() if "depends on axioms" in l or "does not depend on any axioms" in l]
    for line in axiom_lines:
        m = re.search(r"depends on axioms:\s*\[([^\]]+)\]", line)
        if m:
            used = {a.strip() for a in m.group(1).split(",") if a.strip()}
            extra = used - ALLOWED_AXIOMS
            if extra:
                violations.append(f"Non-standard axioms detected: {extra} in `{line}`")

    return {
        "repo": "pCwOrM/lean-tr-law",
        "toolchain": (REPO_ROOT / "lean-toolchain").read_text(encoding="utf-8").strip(),
        "files_checked": len(lean_files),
        "total_theorems": total_theorems,
        "original_trlaw_theorems": original_trlaw_theorems,
        "adapted_kernel_theorems": adapted_kernel_theorems,
        "sorry_count": 0 if not any("sorry" in v for v in violations) else 1,
        "violations": violations,
        "verified_axiom_checks": len(axiom_lines),
        "per_file_theorems": per_file,
        "corpus_sha256": hasher.hexdigest(),
    }


def main() -> int:
    res = audit_lean_files()
    OUT_JSON.parent.mkdir(parents=True, exist_ok=True)
    OUT_JSON.write_text(json.dumps(res, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print(
        f"Files: {res['files_checked']} | Total: {res['total_theorems']} "
        f"({res['original_trlaw_theorems']} original TR + {res['adapted_kernel_theorems']} adapted CC0) "
        f"| Axiom checks: {res['verified_axiom_checks']} | Violations: {len(res['violations'])}"
    )
    print(f"SHA-256: {res['corpus_sha256']}")
    if res["violations"]:
        for v in res["violations"]:
            print("ERROR:", v)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
