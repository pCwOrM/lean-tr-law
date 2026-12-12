# lean-tr-law

**Machine-Checked Formal Verification of Turkish Legislation in Core Lean 4 (Route A+B+C, Bommarito L3)**

[![License: Apache-2.0](https://img.shields.io/badge/License-Apache_2.0-blue.svg)](LICENSE)
[![Lean 4.21.0](https://img.shields.io/badge/Lean-v4.21.0_(Zero_Mathlib)-purple.svg)](lean-toolchain)
[![Theorems: 404 Verified](https://img.shields.io/badge/Verified_Theorems-404_(329_Original_TR_%2B_75_CC0)-brightgreen.svg)](TrLaw/Verify.lean)
[![Route: A+B+C | L3](https://img.shields.io/badge/Route-A%2BB%2BC_(Bommarito_L3)-0ea5e9.svg)](WHAT_LEAN_PROVES.md)
[![Negative Controls: 25/25](https://img.shields.io/badge/Negative_Controls-25%2F25_Rejected-10b981.svg)](NegativeControls)
[![Live Portal](https://img.shields.io/badge/GitHub_Pages-Interactive_Portal-teal.svg)](https://pcworm.github.io/lean-tr-law/)
[![Turkish README](https://img.shields.io/badge/Dil-Türkçe_README-C8933B.svg)](README_TR.md)

`lean-tr-law` models Turkish statutory law as a **machine-checked formal type system, O(1) structural reference graph, universally quantified L3 statutory calculators, and bounded Route C open-texture logic** compiled directly by Core Lean 4 (`0 sorry`, `0` custom axioms, `0` `native_decide`, zero Mathlib).

* Official Legislative Sources (FSEK Art. 31): `mevzuat.gov.tr` and `resmigazete.gov.tr` (public domain legislative texts under Law No. 5846 Art. 31), pinned with **39/39 SHA-256 verbatim source anchors** in [data/source_anchors.json](data/source_anchors.json).
* Epistemic Boundary & Reproducibility: [WHAT_LEAN_PROVES.md](WHAT_LEAN_PROVES.md) | [REPRODUCE.md](REPRODUCE.md)
* Interactive Web Studio: [https://pcworm.github.io/lean-tr-law/](https://pcworm.github.io/lean-tr-law/)
* User Guide: [https://pcworm.github.io/lean-tr-law/kilavuz.html](https://pcworm.github.io/lean-tr-law/kilavuz.html)
* Technology & Architecture: [https://pcworm.github.io/lean-tr-law/teknoloji.html](https://pcworm.github.io/lean-tr-law/teknoloji.html)
* Plain-Language Guide: [https://pcworm.github.io/lean-tr-law/halk-dili.html](https://pcworm.github.io/lean-tr-law/halk-dili.html)
* Technology Corpus & References: [https://pcworm.github.io/lean-tr-law/ecosystem.html](https://pcworm.github.io/lean-tr-law/ecosystem.html)
* Turkish Documentation: [README_TR.md](README_TR.md)

---

## 30-Second Quick Start

```bash
git clone https://github.com/pCwOrM/lean-tr-law.git && cd lean-tr-law
lake build
lake build trlaw_eval
lake env lean TrLaw/Verify.lean
python tools/lean_audit.py
python -m pytest tests -v
```

**Observed Output (`tools/lean_audit.py`):**
```text
Files: 34 | Total: 324 (249 original TR + 75 adapted CC0) | Axiom checks: 68 | NegControls: 25/25 | Golden: 365/365 | Anchors: 39/39 | Violations: 0
```

---

## Architecture: Route A+B+C (Continental Civil-Law + Gunes Dili + WERR Stack)

1. Universal Logic Core (`TrLaw/Logic/`): 13 zero-Mathlib modules adapted from `lexifina/lean-us-law` (`CC0-1.0`, `75` theorems), proving deontic consistency, 1D Helly interval compliance, three-grade interpretation, and finite-grid universal quantification.
2. Original Turkish Civil-Law & Route C Reasoning Extensions (`TrLaw/Logic/` & `TrLaw/Struct/`):
   - `Hierarchy.lean`: Six-tier Kelsen constitutional norm hierarchy (`Anayasa > AY m.90/5 > Kanun / OHAL CBK > CBK > Yonetmelik > Teblig`).
   - `AYM.lean`: Constitutional Court Art. 153(3) deferred annulment engine (`<= 366` days) with explicit `Gap` witness construction and replacement closure.
   - `DeonticTR.lean`: Five canonical Turkish statutory override operators (`sakliKalmakKaydiyla`, `bakilmaksizin`, `aksineHukumBulunmadikca`, `istisna`, `sayilir`) and exact float-free rational fractions (`RatTR`).
   - `OpenTexture.lean`: Proof-carrying four-valued verdict (`saglandi` / `ihlal` / `belirsiz (.acikDoku | .eksikOlgu | .normBoslugu)` / `catisma`) and finite reading-space evaluator (`yorumUzayiDegerlendir`), keeping Bommarito L4 judicial discretion strictly distinct from `false`.
   - `AlgebraicLaw.lean`: Kelsen strict partial order (`irrefl`, `asymm`, `trans`), exact `RatTR` equivalence and ordered algebra, formal Galois connection between obligations and compliant sets (`galois_baglantisi`), WERR `Z/9Z` principal-ideal closure (`zmod9_ideal_add_closed`, `zmod9_ideal_mul_closed`), and general 4-tier piecewise step monotonicity.
   - `Struct/Basic.lean`: Position-witnessed (`idx : Option Nat`) O(1) verification of Turkish `Madde` / `Fikra` / `Bent` cross-references.
3. Fourteen Statutory & Treaty-Body Modules (`TrLaw/Acts/`, `289` Original TR Theorems Total with Core Extensions):
   - `HumanRightsTreatyBody.lean`: Closes the global human-rights treaty-body gap with UN HRC General Comments (`GC No. 29`, `GC No. 32`, `GC No. 34` absolute Art. 19(1) opinion), Individual Views (`OP-ICCPR Art. 5` + 180-day follow-up + Art. 46 vs Views bindingness distinction), Concluding Observations (`ICCPR Art. 40` follow-up grades `A`–`E`), and ECHR multi-article bridges (`Art. 35` Protocol No. 15 180d->120d tightening, `Arts. 8–11` isomorphism with `GC No. 34`, inter-regime *lis pendens* mutex, and `Art. 46` -> Turkish `CMK m.311/1-f` / `HMK m.375/1-i` 365-day retrial bridge).
   - `Anayasa1982.lean`: Core constitutional hierarchy (`m.11`, `m.90/5`, `m.104/17`, `m.153/3`) and live 270-day AYM annulment gap/repair proofs.
   - `AnayasaM90AIHS.lean`: AY m.90/5 human-rights treaty supremacy over domestic statutes, non-derogable core overlap (`AY m.15/2`, `ECHR m.15/2`, `ICCPR m.4/2`), AY m.148/3 30-day individual application evaluator, and a 16-cell parametric reading space.
   - `AnayasaReplay.lean`: Point-in-time historical replay of the 1982 Constitution (`1982` -> `2004 m.90/5` -> `2010 m.148/3` -> `2017 m.104/17` -> `2026`).
   - `KVKK6698.lean`: 36-article Law No. 6698 structure, 2024 Law No. 7499 amendment timeline (`m.9`), O(1) Art. 18(1)(a)-(d) cross-references, 72h/5d/30d deadline grids, and Helly 1D fine brackets.
   - `TCK5237.lean` & `TCK7LeheKanun.lean`: Penal Code Art. 31 age brackets proved gap-free for all `Nat`, float-free rational fractions (`1/6`, `1/3`, `1/2`, `1/4..3/4`), and Art. 7 *lex mitior* global minimality across arbitrary amendment chains (`List Nat`).
   - `IsKanunu4857.lean`: Labor Law No. 4857 notice periods (`m.17`), annual leave floors and underground bonus (`m.53`), overtime multipliers (`m.41`), 1475 Art. 14 severance ceiling, and Art. 26 forfeiture with `hakliNeden` open-texture boundary.
   - `TBK6098.lean`: Code of Obligations prescription grids (`m.146`, `m.147`, `m.72`), exact rational Art. 344 lease increase cap (`min sozlesmeOrani tufe12`), Art. 28 gabin, and Art. 162-167 joint-liability conservation.
   - `TMK4721Miras.lean`: Civil Code inheritance shares (`m.495-499`) with exact sum-to-1 conservation and Art. 506 reserved shares (*sakli pay*) + reduction (*tenkis*) bounds.
   - `TTK6102.lean`: Commercial Code A.S. general assembly quorums (`m.418`, `m.421`), 10-year book retention (`m.82`), and Book 5 Maritime carrier SDR liability ceilings, 1-year prescription, and collision open-texture (`m.1186`, `m.1188`, `m.1286`).
   - `VUK213KDV3065.lean`: Tax Procedure Law 5-year assessment/retention subsumption (`VUK m.114/253` vs `TTK m.82`), tax loss penalty ordering (`m.344`), and exact rational VAT brackets (`1%`, `10%`, `20%`).
   - `FSEK5846TKHK6502.lean`: 70-year copyright term (`m.27`), permanent exemption of official legislation (`m.31`), and Consumer Protection distance withdrawal (`14` / `365` days, `m.48`) and defect presumption (`m.10`, `m.12`).
   - `SurelerHMK6100.lean`: National holidays (Law No. 2429) and Civil Procedure (HMK 6100 m.93/102/104) business-day rollover and judicial recess 7-day extension proofs.
4. Negative Controls, Differential Parity & Frontier System-2 Auto-Fallback Router:
   - `NegativeControls/NC01..NC25`: 25 deliberately false legal claims rejected by the Lean 4 kernel (`25/25` verified in CI).
   - `TrLaw/Eval.lean` + `tools/verify_golden.py`: Compiled `lake exe trlaw_eval` binary verified against Python on **371/371** golden test vectors.
   - `tools/system2_router.py` & `docs/js/system2_router.js`: Grounded in Lean 4 System-1 (`docs/theorem_catalog.json`), running multi-model/multi-key Gemini + OpenRouter auto-fallback cascades with a guaranteed zero-key deterministic Lean 4 brief.

---

## Verified Techniques Matrix

| Technique ID | Status | Primary Modules / Files |
| :--- | :--- | :--- |
| `ref-resolve` | Verified | `TrLaw/Struct/Basic.lean`, all `TrLaw/Acts/*.lean` (`Atif.tum_saglam`) |
| `in-force` | Verified | `TrLaw/Logic/AYM.lean`, `TrLaw/Struct/Basic.lean` (`Durum.canli`) |
| `source-fidelity` | Verified | `data/source_anchors.json` (`39/39` SHA-256 + verbatim Lean checks) |
| `versions` | Verified | `TrLaw/Logic/Time.lean`, `TrLaw/Logic/Amend.lean`, `KVKK6698.lean`, `AnayasaReplay.lean` |
| `calc-properties` | Verified | `TCK5237.lean`, `TCK7LeheKanun.lean`, `IsKanunu4857.lean`, `TBK6098.lean`, `TMK4721Miras.lean`, `TTK6102.lean`, `VUK213KDV3065.lean`, `FSEK5846TKHK6502.lean` |
| `differential` | Verified | `TrLaw/Eval.lean`, `tools/verify_golden.py` (`371/371` Lean vs Python parity) |
| `procedure` | Verified | `AnayasaM90AIHS.lean` (`m148BireyselBasvuru`), `TTK6102.lean` (`nisapSaglandiMi`), `IsKanunu4857.lean` (`m.26`) |
| `deontic-types` | Verified | `TrLaw/Logic/Norm.lean`, `TrLaw/Logic/DeonticTR.lean` (`OverrideTR`) |
| `open-texture` | Verified | `TrLaw/Logic/OpenTexture.lean`, `AnayasaM90AIHS.lean` (`16`-cell space), `IsKanunu4857.lean`, `TBK6098.lean`, `TTK6102.lean` |
| `three-valued` | Verified | `TrLaw/Logic/OpenTexture.lean` (four-valued `Hukum` preserving `.acikDoku` / `.eksikOlgu`) |
| `defeasibility` | Verified | `TrLaw/Logic/Hierarchy.lean`, `TrLaw/Logic/Resolution.lean`, `TrLaw/Logic/DeonticTR.lean` |
| `conflicts` | Verified | `Anayasa1982.lean`, `AnayasaM90AIHS.lean`, `TrLaw/Logic/OpenTexture.lean` (`.catisma`) |
| `proved-vs-read` | Verified | [WHAT_LEAN_PROVES.md](WHAT_LEAN_PROVES.md), `docs/verified_metrics.json` (`fault_split`), `NegativeControls/` (`25/25`) |

---

## 3-Layer Open-Core Licensing & Team

- Open Core & Pilot Legislation (this repo): `Apache-2.0` (see [LICENSE](LICENSE) and [NOTICE](NOTICE)).
- Enterprise Runtime & Sector Compliance Packs: `ITouch Systems (BSL 1.1)` (Constant-Storage `O(1) / 24-Byte` WERR routing, full Gunes Dili engine, live Official Gazette / AYM early-warning API, Werracle compliance).
- Rights Holder & Single Affiliation: `ITouch Systems (Cukurova University Technopark)`
- Contact: `ask@answerr.me`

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

We gratefully acknowledge the open-science communities and researchers whose datasets, models, benchmarks, and formal-law kernels support this project:

- [morfagen](https://huggingface.co/morfagen): For curating and sharing [`morfagen/ResmiGazete_Jsonl`](https://huggingface.co/datasets/morfagen/ResmiGazete_Jsonl) (2005-2026, 84,507 items), [`morfagen/ResmiGazete`](https://huggingface.co/datasets/morfagen/ResmiGazete), [`morfagen/ResmiGazete_PDF`](https://huggingface.co/datasets/morfagen/ResmiGazete_PDF), [`morfagen/Morfagen_TBMM_Tutanak`](https://huggingface.co/datasets/morfagen/Morfagen_TBMM_Tutanak) (1937-2024, 1.4M pages), and [`morfagen/OngunOCR`](https://huggingface.co/spaces/morfagen/OngunOCR).
- [boun-tabilab](https://huggingface.co/boun-tabilab) (Bogazici University TABILAB): For [`boun-tabilab/TabiBERT`](https://huggingface.co/boun-tabilab/TabiBERT) (`arXiv:2512.23065`, Apache-2.0), [`boun-tabilab/turkish_parliamentary_data`](https://huggingface.co/datasets/boun-tabilab/turkish_parliamentary_data) (GNACT), [`PosUD-BOUN`](https://huggingface.co/boun-tabilab/PosUD-BOUN), [`PosUD-IMST`](https://huggingface.co/boun-tabilab/PosUD-IMST), [`MultiNLI-TR`](https://huggingface.co/boun-tabilab/MultiNLI-TR), [`SNLI-TR`](https://huggingface.co/boun-tabilab/SNLI-TR), and [`Scifact-TR`](https://huggingface.co/boun-tabilab/Scifact-TR).
- [lexifina/lean-us-law](https://github.com/lexifina/lean-us-law) (`CC0-1.0`): Upstream source of the 13-file universal abstract legal logic kernel (`75` adapted `0 sorry` theorems in `TrLaw/Logic/`).
- [richardsondx/lean-canadian-law](https://github.com/richardsondx/lean-canadian-law) (`MIT`): Inspiration for float-free statutory rational arithmetic (`num/den`) and verbatim statutory quote verification.
- [mfurkanakinci/lean-turkish-law](https://github.com/mfurkanakinci/lean-turkish-law) (`MIT`): Peer Turkish formal-law project whose open-science benchmarks for negative controls, source-anchor pinning, and bounded open-texture boundaries informed best practices in Phase 2.
- **Shasta ([`@promptitative`](https://x.com/promptitative/status/2131593408133112274)):** Community code review that identified the singleton `BelirsizlikSebebi` erasure in `yorumUzayiDegerlendir` (`TrLaw/Logic/OpenTexture.lean`) and suggested `| [r] => eval r`.
