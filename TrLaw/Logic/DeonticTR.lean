import TrLaw.Logic.Norm

/-!
# TrLaw.Logic.DeonticTR: Turkish Statutory Override Operators & Exact Rational Fractions

Copyright 2026 ITouch Systems (Cukurova University Technopark).
Licensed under the Apache License, Version 2.0.

Captures the five canonical Turkish legislative override clauses (`OverrideTR`) and
provides exact float-free rational arithmetic (`RatTR`) for statutory penalty
reductions/increases (TCK m.31, m.43, m.61-62) and tax/fine brackets.

Rational representation and verbatim statutory precision draw design inspiration
from `richardsondx/lean-canadian-law` (MIT).
-/

namespace TrLaw.Logic

/-- Five canonical Turkish statutory override and presumption operators. -/
inductive OverrideTR where
  | sakliKalmakKaydiyla       -- "saklı kalmak kaydıyla" (subject to / without prejudice to)
  | bakilmaksizin             -- "bakılmaksızın" / "aykırı hüküm olsa dahi" (notwithstanding)
  | aksineHukumBulunmadikca   -- "aksine hüküm bulunmadıkça" (unless otherwise provided)
  | istisna                   -- "istisna" (statutory exception)
  | sayilir                   -- "sayılır" / "kabul edilir" (legal presumption / deeming)
  deriving DecidableEq, Repr, Inhabited

/-- Exact positive-denominator rational fraction (`num / den`, zero floating-point). -/
structure RatTR where
  num : Nat
  den : Nat
  den_pos : 0 < den
  deriving Repr

namespace RatTR

def le (a b : RatTR) : Prop := a.num * b.den ≤ b.num * a.den
def lt (a b : RatTR) : Prop := a.num * b.den < b.num * a.den

instance : DecidableRel le := fun a b => inferInstanceAs (Decidable (a.num * b.den ≤ b.num * a.den))
instance : DecidableRel lt := fun a b => inferInstanceAs (Decidable (a.num * b.den < b.num * a.den))

def add (a b : RatTR) : RatTR where
  num := a.num * b.den + b.num * a.den
  den := a.den * b.den
  den_pos := Nat.mul_pos a.den_pos b.den_pos

def mul (a b : RatTR) : RatTR where
  num := a.num * b.num
  den := a.den * b.den
  den_pos := Nat.mul_pos a.den_pos b.den_pos

def one : RatTR := ⟨1, 1, by decide⟩

/-- Exact integer floor application `(base * r.num) / r.den` without floating-point rounding. -/
def applyToNat (r : RatTR) (base : Nat) : Nat :=
  (base * r.num) / r.den

/-- Cross-multiplication check for whether two rational shares exceed `1`. -/
theorem rat_add_le_one_iff (a b : RatTR) :
    le (add a b) one ↔ a.num * b.den + b.num * a.den ≤ a.den * b.den := by
  simp only [le, add, one, Nat.mul_one, Nat.one_mul]

/-- Any strict sub-unit reduction factor (`r.num < r.den`) yields a result strictly
below any positive `base` when `r.den ≤ base * (r.den - r.num)` or non-exceeding in general. -/
theorem apply_le_base_of_le_one (r : RatTR) (h : r.num ≤ r.den) (base : Nat) :
    r.applyToNat base ≤ base := by
  unfold applyToNat
  exact Nat.div_le_of_le_mul (by
    calc base * r.num ≤ base * r.den := Nat.mul_le_mul_left base h
      _ = r.den * base := Nat.mul_comm base r.den)

/-- Strict reduction (`applyToNat base < base`) whenever `r.num < r.den` and `0 < base`. -/
theorem penalty_reduction_lt_base (r : RatTR) (h : r.num < r.den) (base : Nat) (hb : 0 < base) :
    r.applyToNat base < base := by
  unfold applyToNat
  exact Nat.div_lt_of_lt_mul (by
    calc base * r.num < base * r.den := Nat.mul_lt_mul_of_pos_left h hb
      _ = r.den * base := Nat.mul_comm base r.den)

end RatTR

end TrLaw.Logic
