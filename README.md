# lean-tr-law

**Machine-Checked Formal Models of Selected Turkish Legislation in Core Lean 4**

[![License: Apache-2.0](https://img.shields.io/badge/License-Apache_2.0-blue.svg)](LICENSE)
[![Lean 4.21.0](https://img.shields.io/badge/Lean-v4.21.0_(Zero_Mathlib)-purple.svg)](lean-toolchain)
[![Theorems: 527 Verified](https://img.shields.io/badge/Verified_Theorems-527_(452_Original_TR_%2B_75_CC0)-brightgreen.svg)](TrLaw/Verify.lean)
[![Scope: What Lean Proves](https://img.shields.io/badge/Scope-What_Lean_Proves-0ea5e9.svg)](WHAT_LEAN_PROVES.md)
[![Negative Controls: 30/30](https://img.shields.io/badge/Negative_Controls-30%2F30_Rejected-10b981.svg)](NegativeControls)
[![Live Portal](https://img.shields.io/badge/GitHub_Pages-Interactive_Portal-teal.svg)](https://pcworm.github.io/lean-tr-law/)
[![Origin Tech: Listed](https://img.shields.io/badge/Origin_Tech-Featured_Dev_Tool-f97316.svg)](https://origintech.live/products/lean-tr-law?o=489a746)
[![Turkish README](https://img.shields.io/badge/Dil-Türkçe_README-C8933B.svg)](README_TR.md)

`lean-tr-law` models Turkish statutory law as a **machine-checked formal type system, O(1) structural reference graph, universally quantified executable statutory calculators, and bounded four-valued open-texture logic** compiled directly by Core Lean 4 (`0 sorry`, `0` custom axioms, `0` `native_decide`, zero Mathlib).

* Official Legislative Sources (FSEK Art. 31): `mevzuat.gov.tr` and `resmigazete.gov.tr` (public domain legislative texts under Law No. 5846 Art. 31), pinned with **42/42 SHA-256 verbatim source anchors** in [data/source_anchors.json](data/source_anchors.json).
* Legal RAG Companion Studio (`Mutalai v0.3`, **36,996** verified articles / 1,013 in-force acts): [https://mutalai.werr.io/](https://mutalai.werr.io/) ([`pCwOrM/mutalai`](https://github.com/pCwOrM/mutalai))
* Epistemic Boundary & Reproducibility: [WHAT_LEAN_PROVES.md](WHAT_LEAN_PROVES.md) | [REPRODUCE.md](REPRODUCE.md)
* Interactive Web Studio: [https://pcworm.github.io/lean-tr-law/](https://pcworm.github.io/lean-tr-law/)
* User Guide: [https://pcworm.github.io/lean-tr-law/kilavuz.html](https://pcworm.github.io/lean-tr-law/kilavuz.html)
* Technology & Architecture: [https://pcworm.github.io/lean-tr-law/teknoloji.html](https://pcworm.github.io/lean-tr-law/teknoloji.html)
* Plain-Language Guide: [https://pcworm.github.io/lean-tr-law/halk-dili.html](https://pcworm.github.io/lean-tr-law/halk-dili.html)
* Technology Corpus & References: [https://pcworm.github.io/lean-tr-law/ecosystem.html](https://pcworm.github.io/lean-tr-law/ecosystem.html)
* External Directory Listing: [Origin Tech (`origintech.live`)](https://origintech.live/products/lean-tr-law?o=489a746)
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
Files: 41 | Total: 527 (452 original TR + 75 adapted CC0) | Axiom checks: 506 | NegControls: 30/30 | Golden: 387/387 | Anchors: 42/42 | Violations: 0
```

---

## Architecture (Turkish Civil-Law Core + Sun Language + WERR Stack)

1. Universal Logic Core (`TrLaw/Logic/`): 13 zero-Mathlib modules adapted from `lexifina/lean-us-law` (`CC0-1.0`, `75` theorems), proving deontic consistency, 1D Helly interval compliance, three-grade interpretation, and finite-grid universal quantification.
2. Original Turkish Civil-Law & Open-Texture Extensions (`TrLaw/Logic/` & `TrLaw/Struct/`):
   - `Hierarchy.lean`: Six-tier Kelsen constitutional norm hierarchy (`Anayasa > AY m.90/5 > Kanun / OHAL CBK > CBK > Yonetmelik > Teblig`).
   - `AYM.lean`: Constitutional Court Art. 153(3) deferred annulment engine (`<= 366` days) with explicit `Gap` witness construction and replacement closure.
   - `DeonticTR.lean`: Five canonical Turkish statutory override operators (`sakliKalmakKaydiyla`, `bakilmaksizin`, `aksineHukumBulunmadikca`, `istisna`, `sayilir`) and exact float-free rational fractions (`RatTR`).
   - `OpenTexture.lean`: Proof-carrying four-valued verdict (`saglandi` / `ihlal` / `belirsiz (.acikDoku | .eksikOlgu | .normBoslugu)` / `catisma`), finite reading-space evaluator (`yorumUzayiDegerlendir`), Shasta's Myhill-Nerode non-compositionality proof (`yorumUzayi_yalniz_hukumle_birlesmez`), and a constant-storage O(1) 6-bit commutative idempotent monoid (`YorumOzeti`) proved homomorphic over batch concatenation and equivalent to `yorumUzayiDegerlendir`.
   - `AlgebraicLaw.lean`: Kelsen strict partial order (`irrefl`, `asymm`, `trans`), exact `RatTR` equivalence and ordered algebra, formal Galois connection between obligations and compliant sets (`galois_baglantisi`), WERR `Z/9Z` principal-ideal closure (`zmod9_ideal_add_closed`, `zmod9_ideal_mul_closed`), and general 4-tier piecewise step monotonicity.
   - `Struct/Basic.lean`: Position-witnessed (`idx : Option Nat`) O(1) verification of Turkish `Madde` / `Fikra` / `Bent` cross-references.
3. Hand-Written Statutory, Treaty-Body & Corpus-Audit Modules (`TrLaw/Acts/` & `TrLaw/Corpus/`, `452` Original TR Theorems Total with Core Extensions):
   - `HumanRightsTreatyBody.lean`: Hand-written Lean 4 models of selected rules from UN HRC General Comments (`GC No. 29`, `GC No. 32`, `GC No. 34` absolute Art. 19(1) opinion), Individual Views (`OP-ICCPR Art. 5` + 180-day follow-up + Art. 46 vs Views bindingness distinction), Concluding Observations (`ICCPR Art. 40` follow-up grades `A`–`E`), and ECHR multi-article bridges (`Art. 35` Protocol No. 15 180d->120d tightening, `Arts. 8–11` isomorphism with `GC No. 34`, inter-regime *lis pendens* mutex, and `Art. 46` -> Turkish `CMK m.311/1-f` / `HMK m.375/1-i` 365-day retrial bridge).
   - `Anayasa1982.lean`: Core constitutional hierarchy (`m.11`, `m.90/5`, `m.104/17`, `m.153/3`) and live 270-day AYM annulment gap/repair proofs.
   - `AnayasaM90AIHS.lean`: AY m.90/5 human-rights treaty supremacy over domestic statutes, non-derogable core overlap (`AY m.15/2`, `ECHR m.15/2`, `ICCPR m.4/2`), AY m.148/3 30-day individual application evaluator, and a 16-cell parametric reading space.
   - `AnayasaReplay.lean`: Point-in-time historical replay of the 1982 Constitution (`1982` -> `2004 m.90/5` -> `2010 m.148/3` -> `2017 m.104/17` -> `2026`).
   - `KVKK6698.lean`: 36-article Law No. 6698 structure, 2024 Law No. 7499 amendment timeline (`m.9`), O(1) Art. 18(1)(a)-(d) cross-references, 72h/5d/30d deadline grids, and Helly 1D fine brackets.
   - `TCK5237.lean` & `TCK7LeheKanun.lean`: Penal Code Art. 31 age brackets proved gap-free for all `Nat`, float-free rational fractions (`1/6`, `1/3`, `1/2`, `1/4..3/4`), and Art. 7 *lex mitior* global minimality across arbitrary amendment chains (`List Nat`).
   - `IsKanunu4857.lean`: Labor Law No. 4857 notice periods (`m.17`), annual leave floors and underground bonus (`m.53`), overtime multipliers (`m.41`), 1475 Art. 14 severance ceiling, and Art. 26 forfeiture with `hakliNeden` open-texture boundary.
   - `TBK6098.lean`: Code of Obligations prescription grids (`m.146`, `m.147`, `m.72`), exact rational Art. 344 lease increase cap (`min sozlesmeOrani tufe12`), Art. 28 gabin, and Art. 162-167 joint-liability conservation.
   - `TMK4721Miras.lean`: Civil Code inheritance shares (`m.506-499`) with exact sum-to-1 conservation and Art. 506 reserved shares (*sakli pay*) + reduction (*tenkis*) bounds.
   - `TTK6102.lean`: Commercial Code A.S. general assembly quorums (`m.418`, `m.421`), 10-year book retention (`m.82`), and Book 5 Maritime carrier SDR liability ceilings, 1-year prescription, and collision open-texture (`m.1186`, `m.1188`, `m.1286`).
   - `VUK213KDV3065.lean`: Tax Procedure Law 5-year assessment/retention subsumption (`VUK m.114/253` vs `TTK m.82`), tax loss penalty ordering (`m.344`), and exact rational VAT brackets (`1%`, `10%`, `20%`).
   - `FSEK5846TKHK6502.lean`: 70-year copyright term (`m.27`), permanent exemption of official legislation (`m.31`), and Consumer Protection distance withdrawal (`14` / `365` days, `m.48`) and defect presumption (`m.10`, `m.12`).
   - `SurelerHMK6100.lean`: National holidays (Law No. 2429) and Civil Procedure (HMK 6100 m.93/102/104) business-day rollover and judicial recess 7-day extension proofs.
   - `TrLaw/Corpus/TreatyAudit.lean` (`tools/build_treaty_corpus.py`): Parses 6 official UN/CoE PDFs pinned by SHA-256 (`53/53` ICCPR, `14/14` OP-ICCPR, `59/59` ECHR EN/TR parity, GC 29/32/34), proves BOTH target existence (`refTargetExists`) and literal verbatim source-text containment (`refGroundedInSource`) for all `205/205` extracted cross-references (`20` ICCPR + `33` ECHR + `152` GC-to-ICCPR), proves source-text hygiene (`source_units_no_unts_chrome`, `source_units_no_un_doc_chrome`, `echr_units_no_spread_page_nums`), and logs 1966 UNTS scan OCR errata transparently in `data/treaty_corpus_audit.json`.
   - `TrLaw/Corpus/ResmiGazeteAudit.lean` (`tools/build_rg_corpus_audit.py`): Scans 5 years (`2022-2026`, `16,388` records) of `morfagen/ResmiGazete_Jsonl`, parsing `250` Laws (`146` standalone + `104` amendment) and `700` norm-review AYM decisions (`254` annulment pairs), verifying `14/14` standalone intra-law citations and `13` parser-extracted AYM collision candidates (explicitly marked for legal review against consolidated `mevzuat.gov.tr` texts).
   - `TrLaw/Corpus/MevzuatAtifAudit.lean` (`tools/build_mevzuat_atif_audit.py`): Verifies the `eonurk/TR-law` (`MIT`) consolidated `mevzuat.gov.tr` citation graph (`5,144` acts, `59,783` citations, `1,174` broken-reference findings, `70` AYM annulments) against Kelsen hierarchy and 4-valued `OpenTexture`.
   - `TrLaw/Corpus/TemporalAudit.lean` (`tools/build_lexifina_temporal_audit.py`): Proves day-indexed effective-window gap properties (`gercek_bosluk_gunu_var`, `kanun5307_gecici7_gercek_bosluk`) and exact `9`-statute cross-audit overlap with `eonurk/TR-law` over the SHA-256 pinned `lexifina/turkey-law` (`CC0-1.0`) temporal snapshot.
4. Negative Controls, Differential Parity & Frontier System-2 Auto-Fallback Router:
   - `NegativeControls/NC01..NC30`: 30 deliberately false legal claims rejected by the Lean 4 kernel (`30/30` verified in CI, including `NC26`-`NC27` rejecting fabricated treaty citations and `NC28`-`NC30` rejecting temporal-gap and axiom/reference violations).
   - `TrLaw/Eval.lean` + `tools/verify_golden.py`: Compiled `lake exe trlaw_eval` binary verified against Python on **387/387** golden test vectors.
   - `tools/system2_router.py` & `docs/js/system2_router.js`: Grounded in Lean 4 System-1 (`docs/theorem_catalog.json`), running multi-model/multi-key Gemini + OpenRouter auto-fallback cascades with a guaranteed zero-key deterministic Lean 4 brief.

---

## Scope & Limitations

- `TrLaw/Acts/` contains hand-written formal models of selected statutory and treaty-body provisions (pinned against `42` verbatim official SHA-256 excerpts in [data/source_anchors.json](data/source_anchors.json)), not an automated full-statute or full-treaty corpus audit.
- Open-textured judicial standards (good faith, just cause, constitutional proportionality, collision fault shares) remain explicitly marked as `.belirsiz .acikDoku` in `TrLaw/Logic/OpenTexture.lean` and are never treated as machine-decidable (`WHAT_LEAN_PROVES.md`).
- All runtime checks (`30/30` kernel-rejected negative controls, `387/387` differential golden vectors, and `0` unverified LLM-only claims) are reported separately in [docs/verified_metrics.json](docs/verified_metrics.json).

---

## 3-Layer Open-Core Licensing & Team

- Open Core & Pilot Legislation (this repo): `Apache-2.0` (see [LICENSE](LICENSE) and [NOTICE](NOTICE)).
- Enterprise Runtime & Sector Compliance Packs: `ITouch Systems (BSL 1.1)` (Constant-Storage `O(1) / 24-Byte` WERR routing, full Sun Language engine, live Official Gazette / AYM early-warning API, Werracle compliance).
- Rights Holder & Single Affiliation: `ITouch Systems (Cukurova University Technopark)`
- Contact: `ask@answerr.me`

**Project Team:**
- Volkan Dagli
- Dr. Zerrin Dagli
- Daghan Dagli
- Bekirhan Dagli
- Semih Salar
- Atty. Murat Emre Ozkaya
- Capt. Emrah Yurtseven

---

## References & Acknowledgments

We gratefully acknowledge the open-science communities and researchers whose datasets, models, benchmarks, and formal-law kernels support this project:

- [morfagen](https://huggingface.co/morfagen): For curating and sharing [`morfagen/ResmiGazete_Jsonl`](https://huggingface.co/datasets/morfagen/ResmiGazete_Jsonl) (2005-2026, 84,507 items), [`morfagen/ResmiGazete`](https://huggingface.co/datasets/morfagen/ResmiGazete), [`morfagen/ResmiGazete_PDF`](https://huggingface.co/datasets/morfagen/ResmiGazete_PDF), [`morfagen/Morfagen_TBMM_Tutanak`](https://huggingface.co/datasets/morfagen/Morfagen_TBMM_Tutanak) (1937-2024, 1.4M pages), and [`morfagen/OngunOCR`](https://huggingface.co/spaces/morfagen/OngunOCR).
- [boun-tabilab](https://huggingface.co/boun-tabilab) (Bogazici University TABILAB): For [`boun-tabilab/TabiBERT`](https://huggingface.co/boun-tabilab/TabiBERT) (`arXiv:2512.23065`, Apache-2.0), [`boun-tabilab/turkish_parliamentary_data`](https://huggingface.co/datasets/boun-tabilab/turkish_parliamentary_data) (GNACT), [`PosUD-BOUN`](https://huggingface.co/boun-tabilab/PosUD-BOUN), [`PosUD-IMST`](https://huggingface.co/boun-tabilab/PosUD-IMST), [`MultiNLI-TR`](https://huggingface.co/boun-tabilab/MultiNLI-TR), [`SNLI-TR`](https://huggingface.co/boun-tabilab/SNLI-TR), and [`Scifact-TR`](https://huggingface.co/boun-tabilab/Scifact-TR).
- [lexifina/lean-us-law](https://github.com/lexifina/lean-us-law) (`CC0-1.0`): Upstream source of the 13-file universal abstract legal logic kernel (`75` adapted `0 sorry` theorems in `TrLaw/Logic/`).
- [richardsondx/lean-canadian-law](https://github.com/richardsondx/lean-canadian-law) (`MIT`): Inspiration for float-free statutory rational arithmetic (`num/den`) and verbatim statutory quote verification.
- [mfurkanakinci/lean-turkish-law](https://github.com/mfurkanakinci/lean-turkish-law) (`MIT`): Peer Turkish formal-law project whose open-science benchmarks for negative controls, source-anchor pinning, and bounded open-texture boundaries informed best practices in Phase 2.
- [eonurk/TR-law](https://github.com/eonurk/TR-law) (`MIT`, Copyright (c) 2026 E O Karakaslar, `@eonurkara`): Upstream consolidated `mevzuat.gov.tr` citation-graph dataset (`5,144` acts, `59,783` citations, `1,174` broken-reference findings, `70` AYM-annulled citations, `92` bill checks, commit `8c3f98f`), verified against our Kelsen hierarchy, AYM annulment, and 4-valued `OpenTexture` / `YorumOzeti5` kernel in `TrLaw/Corpus/MevzuatAtifAudit.lean`.
- **Shasta ([`@promptitative`](https://x.com/promptitative/status/2131593408133112274), [batch-merge proof](https://x.com/promptitative/status/2131744352619855907), [PDF text-layer audit](https://x.com/promptitative/status/2131759765797920789), & [13-state / 5-bit OR compression](https://x.com/promptitative/status/2131774565479002223)):** Community code review identifying (a) singleton `BelirsizlikSebebi` erasure in `yorumUzayiDegerlendir` (`| [r] => eval r`), (b) non-compositionality of projected 4-valued verdicts under batch merging (`yorumUzayi_yalniz_hukumle_birlesmez` + `YorumOzeti`), (c) PDF text-layer chrome and 1966 UNTS scan OCR glyphs in `TreatyAudit.lean` (kernel hygiene proofs + `known_scanned_pdf_ocr_errata`), and (d) the exact 13-state Myhill-Nerode quotient (4 bits custom merge) and 5-bit bitwise-OR compression (`YorumOzeti5`, `MinimalOzet`, plus our matching lower bounds `minimal_state_count_lower_bound` for `n < 13` and `bitwise_or_width_lower_bound` for `w < 5`).
- **Lukasz Szoszkiewicz ([`@lszoszk`](https://github.com/pCwOrM/lean-tr-law/issues/1), Adam Mickiewicz University):** Peer review in Issue #1 identifying UNTS Vol. 999 reservation leakage and Art. 4(2) parenthetical truncation in `TrLaw/Corpus/TreatyAudit.lean`, and recommending source-article text grounding (implemented in v0.4.1 with bi-directional kernel verification across ICCPR, ECHR, and UN HRC General Comments plus `NC26`-`NC27`).
- **[lexifina/turkey-law](https://github.com/lexifina/turkey-law) (`CC0-1.0` + FSEK Art. 31, commit `9c398d4`):** Upstream Git-versioned Turkish statutory corpus (`1,013` in-force acts / `36,954` articles) and mechanical temporal audit findings (`8,998` flags, `319` reviewed, `28` rebuttal-surviving), powering `TrLaw/Corpus/TemporalAudit.lean` and the `Mutalai v0.3` full-corpus RAG index.
- **Dan Hawkley ([`@thinkthoughts`](https://github.com/pCwOrM/lean-tr-law/pull/2)):** External PR #2 replacing line-by-line axiom scanning in `tools/lean_audit.py` with a strict multiline `#print axioms` parser reconciled against `TrLaw/Verify.lean` plus `18` adversarial tests (`tests/test_axiom_report_gate.py`).
