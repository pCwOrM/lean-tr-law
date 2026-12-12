# What Lean Proves in `lean-tr-law` (and What Remains Out of Scope)

This document defines the exact epistemic boundary of `pCwOrM/lean-tr-law` following the principle of separating kernel-verified theorems, runtime differential checks, and open-textured judicial discretion.

## 1. Kernel-Verified Claims (`0 sorry`, Standard Axioms Only)

Every theorem in `TrLaw/` compiles under `leanprover/lean4:v4.21.0` with **zero Mathlib dependencies**, **zero `sorry`**, **zero `admit`**, **zero custom `axiom`**, **zero `unsafe`**, **zero `native_decide`**, and **zero `@[implemented_by]`**. Representative theorems across every module are audited via `#print axioms` in `TrLaw/Verify.lean` and depend only on standard Lean foundations (`propext`, `Classical.choice`, `Quot.sound`) or zero axioms.

The Lean 4 kernel proves:
1. Six-Tier Kelsen Norm Hierarchy (`TrLaw/Logic/Hierarchy.lean`): Strict dominance `Anayasa > AY m.90/5 Human Rights Treaties > Kanun / OHAL CBK > Olağan CBK > Yönetmelik > Tebliğ` and consistency restoration under `lex superior` and `lex posterior`.
2. Constitutional Court Deferred Annulment (`TrLaw/Logic/AYM.lean`): Under 1982 Constitution Art. 153(3) (`<= 366` days), annulled provisions remain in force before `effectiveDay`, produce an explicit `Gap` witness on `effectiveDay` if unreplaced, and restore `Complete` upon timely replacement.
3. O(1) Statutory Cross-Reference Graph (`TrLaw/Struct/Basic.lean`): Position-witnessed (`idx : Option Nat`) verification that cited articles and subdivisions exist and are legally live.
4. 4-Valued Open-Texture Logic (`TrLaw/Logic/OpenTexture.lean`): Soundness of `Hukum` (`saglandi`, `ihlal`, `belirsiz (.acikDoku | .eksikOlgu | .normBoslugu)`, `catisma`) ensuring open-textured terms and missing facts never collapse into `false` (`ihlal`) or `true` (`saglandi`).
5. Universally Quantified L3 Statutory Models (`TrLaw/Acts/`):
   - `Anayasa1982.lean`: Core constitutional hierarchy and 270-day AYM annulment gap/repair.
   - `AnayasaM90AIHS.lean`: AY m.90/5 treaty supremacy, AY m.15 / ECHR m.15(2) / ICCPR m.4(2) non-derogable core overlap, AY m.148/3 30-day individual application cutoff, and a 16-cell parametric reading space.
   - `KVKK6698.lean`: 36-article structure, 2024 Law No. 7499 amendment timeline, 72h/5d/30d deadline grids, and Helly 1D fine brackets.
   - `TCK5237.lean`: Art. 31 age brackets across all `Nat` (`[0,12)`, `[12,15)`, `[15,18)`, `[18,infinity)`), gap discovery on defective drafts, and float-free rational penalty reductions.
   - `IsKanunu4857.lean`: Notice periods (m.17), annual leave floors and underground bonus (m.53), overtime coefficients (m.41), severance ceiling (1475 m.14), and 6-business-day / 1-year forfeiture (m.26).
   - `TBK6098.lean`: General/special prescription (m.146-147, m.72), exact rational lease increase cap (m.344), gabin (m.28), and joint-liability contribution conservation (m.162-167).
   - `TTK6102.lean`: General assembly quorums (m.418, m.421), 10-year book retention (m.82), and Book 5 Maritime carrier SDR liability ceilings and 1-year prescription (m.1186, m.1188).
   - `VUK213KDV3065.lean`: 5-year tax assessment/retention vs 10-year TTK retention, tax loss penalty ordering (m.344), and exact rational VAT brackets (`1%`, `10%`, `20%`).
   - `FSEK5846TKHK6502.lean`: 70-year copyright term and Art. 31 official legislation exemption, plus 14-day / 365-day distance contract withdrawal and 6-month defect presumption.
6. Kernel-Rejected Negative Controls (`NegativeControls/NC01..NC12`): 12 deliberately false legal or arithmetic claims that the Lean 4 kernel rejects.

## 2. Deterministic Runtime & Differential Checks (Python + `lake exe trlaw_eval`)

- Official Source SHA-256 Anchors (`data/source_anchors.json`): Pin verbatim Turkish statutory excerpts from `mevzuat.gov.tr` and `resmigazete.gov.tr` (public domain under Law No. 5846 Art. 31) and verify both their SHA-256 digests and verbatim presence inside the Lean files.
- Differential Golden Vectors (`tools/verify_golden.py`): Executes the compiled Lean 4 binary `lake exe trlaw_eval` on 52 deterministic test vectors and asserts exact parity with independent Python reference implementations.
- Deterministic Parser (`tools/gunes_tr_law_parser.py`): Extracts Turkish `Madde` / `Fıkra` / `Bent` nodes, deontic modalities, and cross-references without LLM inference.

## 3. Explicit Out-of-Scope Boundary (Bommarito L4)

`lean-tr-law` is a formal verification and statutory consistency research tool, **not** legal advice and **not** a substitute for judicial adjudication. The following Bommarito L4 questions are explicitly out of scope for machine proof and are encoded as `Belirsiz .acikDoku` in Lean:
- *Haklı neden* (just cause in labor termination, IsK m.24-25)
- *Dürüstlük kuralı* (good faith, TMK m.2)
- *Ölçülülük* (constitutional proportionality, AY m.13)
- *Açık oransızlık* (gross disparity in gabin, TBK m.28)
- Fault apportionment percentages in maritime collision (*çatma*, TTK m.1286)

## 4. Fault & Metric Split Transparency

- Kernel-Proved Theorems: `original_trlaw_theorems` (ITouch Systems) and `adapted_kernel_theorems` (`75` CC0-1.0 from `lexifina/lean-us-law`) are always counted and reported separately in `docs/verified_metrics.json`.
- Negative Controls: `12/12` kernel-rejected files under `NegativeControls/`.
- Runtime / Differential Checks: `52/52` golden vectors and `18+` source SHA-256 anchors are verified deterministically at runtime, not counted as Lean theorems.
- LLM-Only Unverified Findings: `0`.
