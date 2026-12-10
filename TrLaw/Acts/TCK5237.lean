import TrLaw.Logic.Measure
import TrLaw.Logic.Grid
import TrLaw.Logic.DeonticTR

/-!
# TrLaw.Acts.TCK5237: Turkish Penal Code (TCK) Art. 31 Age Grid & Art. 61-62 Rational Fractions

Copyright 2026 ITouch Systems (Cukurova University Technopark).
Licensed under the Apache License, Version 2.0.

Demonstrates:
1. Universal consistency and completeness of TCK Art. 31 age brackets
   (`[0, 12)`, `[12, 15)`, `[15, 18)`, `[18, ∞)`) over ALL natural numbers `Nat`
   proved in finite time on the 4-point threshold grid (`[0, 12, 15, 18]`) via `by decide`.
2. Automated gap discovery on a deliberately defective strict-inequality draft (`< 12` and `> 12`),
   where Lean's `NLaw.gaps` finds `[12]` itself.
3. Exact float-free rational penalty fractions (`RatTR`) for TCK m.31/2 (`1/2`),
   m.31/3 (`1/3`), m.62 (`1/6`), and m.43 (`1/4`..`3/4`).
-/

namespace TrLaw.Acts.TCK5237

open TrLaw.Logic

def differStr (a b : String) : Bool := a != b

/-- TCK Art. 31 criminal responsibility brackets across all ages `age : Nat`. -/
def m31AgeLaw : NLaw String where
  rules :=
    [ ⟨"TCK m.31/1: 0-11 yaş (ceza sorumluluğu yok)",
        .under 12, "ceza_sorumlulugu_yok"⟩
    , ⟨"TCK m.31/2: 12-14 yaş (algılama/yönlendirme + 1/2 indirim)",
        .both (.atLeast 12) (.under 15), "yas_12_15_indirim"⟩
    , ⟨"TCK m.31/3: 15-17 yaş (1/3 indirim)",
        .both (.atLeast 15) (.under 18), "yas_15_18_indirim"⟩
    , ⟨"TCK tam ceza ehliyeti: 18+ yaş",
        .atLeast 18, "tam_ceza_ehliyeti"⟩
    ]
  clash := differStr

/-- Proved consistent for EVERY age `0, 1, 2, ...` via the finite threshold grid. -/
theorem tck_m31_consistent : m31AgeLaw.toDLaw.toLaw.Consistent := by
  apply m31AgeLaw.consistent_iff.2
  have h : (m31AgeLaw.toDLaw.contradictions m31AgeLaw.points).isEmpty = true := by decide
  exact List.isEmpty_iff.mp h

/-- Proved complete (zero age gaps) for EVERY age `age : Nat`. -/
theorem tck_m31_complete :
    m31AgeLaw.toDLaw.toLaw.Complete (fun x => Cond.always.eval x = true) :=
  (m31AgeLaw.complete_iff .always).2 (by decide)

/-- Contrasting defective draft: `< 12` and `13+` leaves age `12` uncovered. -/
def m31BrokenDraft : NLaw String where
  rules :=
    [ ⟨"Hatalı Taslak (a): < 12", .under 12, "sorumluluk_yok"⟩
    , ⟨"Hatalı Taslak (b): >= 13", .atLeast 13, "sorumluluk_var"⟩ ]
  clash := differStr

/-- Lean's search automatically pinpoints the exact missing threshold `[12]`. -/
theorem tck_m31_broken_finds_gap_12 :
    m31BrokenDraft.toDLaw.gaps (m31BrokenDraft.points Cond.always.consts) Cond.always.eval = [12] := by
  decide

/-! ## Exact Float-Free Rational Penalty Fractions (TCK m.31, m.43, m.62) -/

def indirimM62_1_6  : RatTR := ⟨1, 6, by decide⟩
def indirimM31_3_1_3 : RatTR := ⟨1, 3, by decide⟩
def indirimM31_2_1_2 : RatTR := ⟨1, 2, by decide⟩
def artirimM43_min_1_4 : RatTR := ⟨1, 4, by decide⟩
def artirimM43_max_3_4 : RatTR := ⟨3, 4, by decide⟩

theorem tck_indirim_sirasi_1_6_lt_1_3_lt_1_2 :
    RatTR.lt indirimM62_1_6 indirimM31_3_1_3 ∧ RatTR.lt indirimM31_3_1_3 indirimM31_2_1_2 := by
  decide

theorem tck_m43_artirim_araligi_gecerli :
    RatTR.le artirimM43_min_1_4 artirimM43_max_3_4 := by
  decide

/-- Applying TCK m.62 (1/6 reduction -> multiply by `5/6`) strictly reduces any positive base penalty. -/
def kalanM62_5_6 : RatTR := ⟨5, 6, by decide⟩

theorem tck_m62_strictly_reduces (base : Nat) (hb : 0 < base) :
    kalanM62_5_6.applyToNat base < base :=
  RatTR.penalty_reduction_lt_base kalanM62_5_6 (by decide) base hb

end TrLaw.Acts.TCK5237
