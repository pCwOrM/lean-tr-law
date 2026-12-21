# What Lean Proves in `lean-tr-law` (and What Remains Out of Scope)

This document defines the exact epistemic boundary of `pCwOrM/lean-tr-law` following the principle of separating kernel-verified theorems, runtime differential checks, and open-textured judicial discretion.

## 1. Kernel-Verified Claims (`0 sorry`, Standard Axioms Only)

Every theorem in `TrLaw/` compiles under `leanprover/lean4:v4.21.0` with **zero Mathlib dependencies**, **zero `sorry`**, **zero `admit`**, **zero custom `axiom`**, **zero `unsafe`**, **zero `native_decide`**, and **zero `@[implemented_by]`**. Every public theorem across all 40 Lean files is audited via `#print axioms` in `TrLaw/Verify.lean` and depends only on standard Lean foundations (`propext`, `Classical.choice`, `Quot.sound`) or zero axioms (`495/495` unique public theorem checks; `21` internal helper lemmas are `private`).

The Lean 4 kernel proves:
1. **Six-Tier Kelsen Norm Hierarchy (`TrLaw/Logic/Hierarchy.lean` & `AlgebraicLaw.lean`):** Strict partial order (`irrefl`, `asymm`, `trans`) across `Anayasa > AY m.90/5 Human Rights Treaties > Kanun / OHAL CBK > Olağan CBK > Yönetmelik > Tebliğ` and consistency restoration under `lex superior` and `lex posterior`.
2. **Algebraic Law Foundations (`TrLaw/Logic/AlgebraicLaw.lean`):** Equivalence and ordered semiring properties of `RatTR`, a formal Galois connection between obligation lists and compliant behavior sets (`galois_baglantisi`), WERR `Z/9Z` principal-ideal closure (`zmod9_ideal_add_closed`, `zmod9_ideal_mul_closed`), and general 4-tier piecewise step monotonicity.
3. **Constitutional Court Deferred Annulment (`TrLaw/Logic/AYM.lean`):** Under 1982 Constitution Art. 153(3) (`<= 366` days), annulled provisions remain in force before `effectiveDay`, produce an explicit `Gap` witness on `effectiveDay` if unreplaced, and restore `Complete` upon timely replacement.
4. **O(1) Statutory Cross-Reference Graph (`TrLaw/Struct/Basic.lean`):** Position-witnessed (`idx : Option Nat`) verification that cited articles and subdivisions exist and are legally live.
5. **4-Valued Open-Texture Logic (`TrLaw/Logic/OpenTexture.lean`):** Soundness of `Hukum` (`saglandi`, `ihlal`, `belirsiz (.acikDoku | .eksikOlgu | .normBoslugu)`, `catisma`) ensuring open-textured terms and missing facts never collapse into `false` (`ihlal`) or `true` (`saglandi`).
6. **Hand-Written Executable Statutory Models (Selected Provisions, `TrLaw/Acts/`):**
   - `Anayasa1982.lean`: Core constitutional hierarchy and 270-day AYM annulment gap/repair.
   - `AnayasaM90AIHS.lean`: AY m.90/5 treaty supremacy, AY m.15 / ECHR m.15(2) / ICCPR m.4(2) non-derogable core overlap, AY m.148/3 30-day individual application cutoff, and a 16-cell parametric reading space.
   - `AnayasaReplay.lean`: Point-in-time historical replay of the 1982 Constitution (`1982` -> `2004 m.90/5` -> `2010 m.148/3` -> `2017 m.104/17` -> `2026`).
   - `KVKK6698.lean`: 36-article structure, 2024 Law No. 7499 amendment timeline, 72h/5d/30d deadline grids, and Helly 1D fine brackets.
   - `TCK5237.lean` & `TCK7LeheKanun.lean`: Art. 31 age brackets across all `Nat`, float-free rational penalty reductions, and Art. 7 *lex mitior* global minimality across arbitrary amendment chains.
   - `IsKanunu4857.lean`: Notice periods (m.17), annual leave floors and underground bonus (m.53), overtime coefficients (m.41), severance ceiling (1475 m.14), and 6-business-day / 1-year forfeiture (m.26).
   - `TBK6098.lean`: General/special prescription (m.146-147, m.72), exact rational lease increase cap (m.344), gabin (m.28), and joint-liability contribution conservation (m.162-167).
   - `TMK4721Miras.lean`: Inheritance shares (m.495-499) with exact sum-to-1 conservation and Art. 506 reserved shares (*sakli pay*) + reduction (*tenkis*) bounds.
   - `TTK6102.lean`: General assembly quorums (m.418, m.421), 10-year book retention (m.82), and Book 5 Maritime carrier SDR liability ceilings and 1-year prescription (m.1186, m.1188).
   - `VUK213KDV3065.lean`: 5-year tax assessment/retention vs 10-year TTK retention, tax loss penalty ordering (m.344), and exact rational VAT brackets (`1%`, `10%`, `20%`).
   - `FSEK5846TKHK6502.lean`: 70-year copyright term and Art. 31 official legislation exemption, plus 14-day / 365-day distance contract withdrawal and 6-month defect presumption.
   - `SurelerHMK6100.lean`: Law No. 2429 national holidays and HMK 6100 m.93/102/104 business-day rollover and judicial recess 7-day extension proofs.
7. **Parsed Corpus Audits (`TrLaw/Corpus/`):**
   - `TreatyAudit.lean` (`tools/build_treaty_corpus.py`): Parses 6 official UN/CoE PDFs pinned by SHA-256 (`53/53` ICCPR, `14/14` OP-ICCPR, `59/59` ECHR EN/TR parity, UN HRC General Comments 29/32/34) and proves BOTH target existence (`refTargetExists`) and literal verbatim source-text containment (`refGroundedInSource`) for all `205/205` extracted cross-references (`20` ICCPR + `33` ECHR + `152` GC-to-ICCPR), plus regression theorems for ICCPR Art. 4/20/53 and ECHR Art. 1/15.
   - `ResmiGazeteAudit.lean` (`tools/build_rg_corpus_audit.py`): Scans 5 years (`2022-2026`, `16,388` records) of `morfagen/ResmiGazete_Jsonl`, embedding all `250/250` parsed Laws (`236` consecutive from Art. 1) and `254` norm-review AYM annulment pairs, checking `14/14` standalone intra-law citations and `13` parser-extracted AYM collision candidates (explicitly marked as parser candidates requiring legal review against consolidated `mevzuat.gov.tr` texts).
8. **Kernel-Rejected Negative Controls (`NegativeControls/NC01..NC27`):** 27 deliberately false legal, arithmetic, or fabricated-citation claims that the Lean 4 kernel rejects.

## 2. Deterministic Runtime, Differential & System-2 Checks

- Official Source SHA-256 Anchors (`data/source_anchors.json`, mirrored to `docs/source_anchors.json`): Pin **39/39** verbatim Turkish statutory excerpts from `mevzuat.gov.tr` and `resmigazete.gov.tr` (public domain under Law No. 5846 Art. 31) and verify both their SHA-256 digests and verbatim presence inside the Lean files.
- Differential Golden Vectors (`tools/verify_golden.py`): Executes the compiled Lean 4 binary `lake exe trlaw_eval` on **371/371** deterministic test vectors and asserts exact parity with independent Python reference implementations.
- Deterministic Parser & Frontier System-2 Router (`tools/gunes_tr_law_parser.py`, `tools/system2_router.py`): Extracts Turkish `Madde` / `Fikra` / `Bent` nodes and grounds optional Frontier System-2 queries strictly in verified Lean 4 theorems with guaranteed zero-key deterministic fallback.

## 3. Explicit Out-of-Scope Boundary (Judicial Discretion & Corpus Scope)

`lean-tr-law` is a formal verification and statutory consistency research tool, **not** legal advice and **not** a substitute for judicial adjudication. `TrLaw/Acts/` models selected statutory and treaty-body provisions by hand (pinned against `42` verbatim official SHA-256 excerpts), while `TrLaw/Corpus/` audits the parsed copies of 6 official UN/CoE PDFs, the 2022-2026 `morfagen/ResmiGazete_Jsonl` archive, the `eonurk/TR-law` (`MIT`) consolidated citation graph (`MevzuatAtifAudit.lean`), and universal temporal-gap / retroactive-bridge invariants over the `lexifina/turkey-law` (`CC0-1.0`) vulnerability dataset (`TemporalAudit.lean`). The following open-textured judicial questions are explicitly out of scope for machine proof and are encoded as `Belirsiz .acikDoku` in Lean:
- *Hakli neden* (just cause in labor termination, IsK m.24-25)
- *Durustluk kurali* (good faith, TMK m.2)
- *Olcululuk* (constitutional proportionality, AY m.13)
- *Acik oransizlik* (gross disparity in gabin, TBK m.28)
- Fault apportionment percentages in maritime collision (*catma*, TTK m.1286)

## 4. Fault & Metric Split Transparency

- Kernel-Proved Theorems: `452` original TR theorems and `75` adapted CC0-1.0 theorems (`lexifina/lean-us-law`) = `527` total (`0 sorry`; `506/506` unique public theorems audited via `#print axioms`) are always counted and reported separately in `docs/verified_metrics.json`.
- Negative Controls: `30/30` kernel-rejected files under `NegativeControls/`.
- Runtime / Differential Checks: `387/387` golden vectors and `42/42` source SHA-256 anchors are verified deterministically at runtime, not counted as Lean theorems.
- LLM-Only Unverified Findings: `0`.
