# lean-tr-law

**Machine-Checked Formal Verification of Turkish Legislation in Core Lean 4**

[![License: Apache-2.0](https://img.shields.io/badge/License-Apache_2.0-blue.svg)](LICENSE)
[![Lean 4.21.0](https://img.shields.io/badge/Lean-v4.21.0_(Zero_Mathlib)-purple.svg)](lean-toolchain)
[![Theorems: 116 Verified](https://img.shields.io/badge/Verified_Theorems-116_(41_Original_TR_%2B_75_CC0)-brightgreen.svg)](TrLaw/Verify.lean)
[![Live Portal](https://img.shields.io/badge/GitHub_Pages-Interactive_Portal-teal.svg)](https://pcworm.github.io/lean-tr-law/)
[![Turkish README](https://img.shields.io/badge/Dil-Türkçe_README-C8933B.svg)](README_TR.md)

`lean-tr-law` models Turkish statutory law not as probabilistic text for statistical LLMs, but as a **machine-checked formal type system and O(1) structural reference graph** compiled directly by Core Lean 4 (`0 sorry`, `0` custom axioms, zero Mathlib).

> **Interactive Portal:** [https://pcworm.github.io/lean-tr-law/](https://pcworm.github.io/lean-tr-law/)  
> **Technology Corpus & References:** [https://pcworm.github.io/lean-tr-law/ecosystem.html](https://pcworm.github.io/lean-tr-law/ecosystem.html)  
> **Turkish Documentation:** [README_TR.md](README_TR.md)

---

## 30-Second Quick Start

```bash
git clone https://github.com/pCwOrM/lean-tr-law.git && cd lean-tr-law
lake build
lake env lean TrLaw/Verify.lean
python tools/lean_audit.py
python -m pytest tests -v
```

**Observed Output (`tools/lean_audit.py`):**
```text
Files: 21 | Total: 116 (41 original TR + 75 adapted CC0) | Axiom checks: 16 | Violations: 0
```

---

## Architecture: Continental Civil-Law + Gunes Dili + WERR Stack

1. **Universal Logic Core (`TrLaw/Logic/`):** 13 zero-Mathlib modules adapted from `lexifina/lean-us-law` (`CC0-1.0`), proving deontic consistency (`Norm.consistent_iff_compliable`), 1D Helly interval compliance (`Limit.consistent_iff_compliable`), three-grade interpretation (`Sound` / `Drafting` / `Genuine`), and finite-grid universal quantification (`GLaw.consistent_iff`).
2. **Original Turkish Civil-Law Extensions (`TrLaw/Logic/`):**
   - `Hierarchy.lean`: Six-tier Kelsen constitutional norm hierarchy (`Anayasa > AY m.90/5 > Kanun / OHAL CBK > CBK > Yonetmelik > Teblig`).
   - `AYM.lean`: Constitutional Court Art. 153(3) deferred annulment engine (`≤ 366` days) that constructs explicit `Gap` witnesses on the effective annulment day when no replacement is enacted.
   - `DeonticTR.lean`: Five canonical Turkish statutory override operators (`sakliKalmakKaydiyla`, `bakilmaksizin`, `aksineHukumBulunmadikca`, `istisna`, `sayilir`) and exact float-free rational fractions (`RatTR`).
3. **O(1) Statutory Structure Graph (`TrLaw/Struct/Basic.lean`):** Position-witnessed (`idx : Option Nat`) verification of Turkish `Madde` / `Fikra` / `Bent` cross-references (`Atif.tum_saglam`).
4. **Three Phase-1 Pilot Acts (`TrLaw/Acts/`):**
   - `Anayasa1982.lean`: Core constitutional hierarchy (`m.11`, `m.90/5`, `m.104/17`, `m.153/3`) and live 270-day AYM annulment gap/repair proofs.
   - `KVKK6698.lean`: All 33 core articles + 3 provisional articles of Law No. 6698, 2024 Law No. 7499 amendment timeline (`m.9`), O(1) Art. 18(1)(a)-(d) cross-references, 72h/5d/30d deadline grids, and Helly 1D fine brackets.
   - `TCK5237.lean`: Penal Code Art. 31 age brackets (`[0,12)`, `[12,15)`, `[15,18)`, `[18,∞)`) proved gap-free for all `Nat`, plus automated gap discovery (`[12]`) on a broken strict-inequality draft, and float-free rational fractions (`1/6`, `1/3`, `1/2`, `1/4..3/4`).
5. **Deterministic Turkish Parser & Dual Data Channels (`tools/`):**
   - `gunes_tr_law_parser.py`: Deterministic `O(L)` Turkish morpho-semantic parser emitting ready-to-compile Lean 4 code.
   - `data_connectors.py`: Dual ingestion via **Channel A** (`resmigazete.gov.tr` / `mevzuat.gov.tr` under Law No. 5846 Art. 31 + `boun-tabilab/TabiBERT` Apache-2.0) and **Channel B** (direct streaming connectors for `morfagen/ResmiGazete_Jsonl`, `morfagen/Morfagen_TBMM_Tutanak`, `boun-tabilab/turkish_parliamentary_data`, `PosUD-BOUN`, `PosUD-IMST`, `MultiNLI-TR`).

---

## 3-Layer Open-Core Licensing & Team

- **Open Core & Pilot Legislation (this repo):** `Apache-2.0` (see [LICENSE](LICENSE) and [NOTICE](NOTICE)).
- **Enterprise Runtime & Sector Compliance Packs:** `ITouch Systems` Commercial / `BSL 1.1` (Constant-Storage `O(1) / 24-Byte` WERR routing, full Gunes Dili engine, live Official Gazette / AYM early-warning API, Werracle compliance).
- **Rights Holder & Single Affiliation:** `ITouch Systems (Cukurova University Technopark)`
- **Contact:** `ask@answerr.me`

**Project Team:**
- Volkan Dagli
- Dr. Zerrin Dagli
- Daghan Dagli
- Bekirhan Dagli
- Semih Salar
- Av. Murat Emre Ozkaya
- Capt. Emrah Yurtseven

---

## References & Acknowledgments

We gratefully acknowledge the open-science communities and researchers whose datasets, models, and foundational formal-law kernels empower and accelerate this project:

- **[morfagen](https://huggingface.co/morfagen):** Warm thanks for curating and openly sharing the comprehensive Turkish legislative and parliamentary archives [`morfagen/ResmiGazete_Jsonl`](https://huggingface.co/datasets/morfagen/ResmiGazete_Jsonl) (2005-2026, 84,507 items), [`morfagen/ResmiGazete`](https://huggingface.co/datasets/morfagen/ResmiGazete), [`morfagen/ResmiGazete_PDF`](https://huggingface.co/datasets/morfagen/ResmiGazete_PDF), [`morfagen/Morfagen_TBMM_Tutanak`](https://huggingface.co/datasets/morfagen/Morfagen_TBMM_Tutanak) (1937-2024, 1.4M pages), and [`morfagen/OngunOCR`](https://huggingface.co/spaces/morfagen/OngunOCR).
- **[boun-tabilab](https://huggingface.co/boun-tabilab) (Bogazici University TABILAB):** Warm thanks for [`boun-tabilab/TabiBERT`](https://huggingface.co/boun-tabilab/TabiBERT) (`arXiv:2512.23065`, Apache-2.0), [`boun-tabilab/turkish_parliamentary_data`](https://huggingface.co/datasets/boun-tabilab/turkish_parliamentary_data) (GNACT), [`PosUD-BOUN`](https://huggingface.co/datasets/boun-tabilab/PosUD-BOUN), [`PosUD-IMST`](https://huggingface.co/datasets/boun-tabilab/PosUD-IMST), [`MultiNLI-TR`](https://huggingface.co/datasets/boun-tabilab/MultiNLI-TR), [`SNLI-TR`](https://huggingface.co/datasets/boun-tabilab/SNLI-TR), and [`Scifact-TR`](https://huggingface.co/datasets/boun-tabilab/Scifact-TR).
- **[lexifina/lean-us-law](https://github.com/lexifina/lean-us-law) (`CC0-1.0`):** Upstream source of the 13-file universal abstract legal logic kernel (`75` adapted `0 sorry` theorems in `TrLaw/Logic/`).
- **[richardsondx/lean-canadian-law](https://github.com/richardsondx/lean-canadian-law) (`MIT`):** Inspiration for float-free statutory rational arithmetic (`num/den`) and verbatim statutory quote verification.
