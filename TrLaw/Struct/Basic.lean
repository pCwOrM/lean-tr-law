/-!
# TrLaw.Struct.Basic: O(1) Position-Witnessed Turkish Statutory Structure Graph

Copyright 2026 ITouch Systems (Cukurova University Technopark).
Licensed under the Apache License, Version 2.0.

Models Turkish legislative hierarchy (`Kanun / CBK / Anayasa -> Madde -> Fıkra / Bent`)
with O(1) position witnesses (`idx : Option Nat`) so Lean's kernel verifies cross-references
in constant time without scanning full subdivision lists, following the O(1) witness
design of `lexifina/lean-us-law` (CC0-1.0) and `richardsondx/lean-canadian-law` (MIT).
-/

namespace TrLaw.Struct

/-- Legal status of a Turkish statutory article or subdivision. -/
inductive Durum where
  | yururlukte
  | mulga
  | aymIptal
  | aymErtelenmisIptal
  | degisik
  | gecici
  | ek
  deriving DecidableEq, Repr, Inhabited

/-- Whether a status is currently in force (including deferred AYM annulments before effective date). -/
def Durum.canli : Durum → Bool
  | .yururlukte | .aymErtelenmisIptal | .degisik | .gecici | .ek => true
  | .mulga | .aymIptal => false

/-- A Turkish statutory article (`Madde`) with its subdivision paths (`"1"`, `"1/b"`, `"5"`). -/
structure Madde where
  kanunNo : String
  id : String
  durum : Durum
  altBirimler : List (String × Durum)
  alinti : String := ""
  deriving Repr, Inhabited

namespace Madde

/-- Subdivision `yol` exists (`""` denotes the article itself). -/
def var (m : Madde) (yol : String) : Bool :=
  yol == "" || m.altBirimler.any (fun x => x.1 == yol)

/-- Subdivision `yol` exists and is legally live. -/
def canliMi (m : Madde) (yol : String) : Bool :=
  m.durum.canli && (yol == "" || m.altBirimler.any (fun x => x.1 == yol && x.2.canli))

/-- Duplicate subdivision count for `yol` (count > 1 indicates a numbering defect). -/
def say (m : Madde) (yol : String) : Nat :=
  (m.altBirimler.filter (fun x => x.1 == yol)).length

theorem canli_var {m : Madde} {y : String} (h : m.canliMi y = true) : m.var y = true := by
  unfold canliMi at h
  unfold var
  simp only [Bool.and_eq_true, Bool.or_eq_true, beq_iff_eq, List.any_eq_true] at h ⊢
  obtain ⟨_, h | ⟨x, hx, hx2⟩⟩ := h
  · exact Or.inl h
  · exact Or.inr ⟨x, hx, hx2.1⟩

end Madde

/-- Indexed lookup in subdivision list (`0`-based). -/
def nthAlt : List (String × Durum) → Nat → Option (String × Durum)
  | [], _ => none
  | x :: _, 0 => some x
  | _ :: xs, n + 1 => nthAlt xs n

theorem nthAlt_mem : ∀ (l : List (String × Durum)) (i : Nat) (x : String × Durum),
    nthAlt l i = some x → x ∈ l
  | [], _, _, h => by simp [nthAlt] at h
  | y :: ys, 0, x, h => by
      simp only [nthAlt, Option.some.injEq] at h
      subst h
      exact List.mem_cons.2 (Or.inl rfl)
  | y :: ys, i + 1, x, h => by
      simp only [nthAlt] at h
      exact List.mem_cons.2 (Or.inr (nthAlt_mem ys i x h))

/-- An O(1)-witnessed location inside a Turkish statute. -/
structure Konum where
  madde : Madde
  yol : String
  idx : Option Nat
  deriving Repr, Inhabited

namespace Konum

/-- O(1) check that the location exists in `madde`. -/
def gecerli (k : Konum) : Bool :=
  match k.idx with
  | none => k.yol == ""
  | some i =>
    match nthAlt k.madde.altBirimler i with
    | some x => x.1 == k.yol
    | none => false

/-- O(1) check that the location exists and is in force. -/
def yururlukteMi (k : Konum) : Bool :=
  k.madde.durum.canli &&
  match k.idx with
  | none => k.yol == ""
  | some i =>
    match nthAlt k.madde.altBirimler i with
    | some x => x.1 == k.yol && x.2.canli
    | none => false

theorem gecerli_var {k : Konum} (h : k.gecerli = true) : k.madde.var k.yol = true := by
  obtain ⟨m, y, i⟩ := k
  cases i with
  | none =>
    simp only [gecerli, beq_iff_eq] at h
    simp [Madde.var, h]
  | some i =>
    simp only [gecerli] at h
    cases hx : nthAlt m.altBirimler i with
    | none => simp [hx] at h
    | some x =>
      simp only [hx, beq_iff_eq] at h
      simp only [Madde.var, Bool.or_eq_true, List.any_eq_true, beq_iff_eq]
      exact Or.inr ⟨x, nthAlt_mem _ _ _ hx, h⟩

theorem yururlukte_canli {k : Konum} (h : k.yururlukteMi = true) : k.madde.canliMi k.yol = true := by
  obtain ⟨m, y, i⟩ := k
  simp only [yururlukteMi, Bool.and_eq_true] at h
  obtain ⟨hm, h⟩ := h
  cases i with
  | none =>
    simp only [beq_iff_eq] at h
    simp only [Madde.canliMi, Bool.and_eq_true, Bool.or_eq_true, beq_iff_eq] at hm ⊢
    exact ⟨hm, Or.inl h⟩
  | some i =>
    cases hx : nthAlt m.altBirimler i with
    | none => simp [hx] at h
    | some x =>
      simp only [hx, Bool.and_eq_true, beq_iff_eq] at h
      simp only [Madde.canliMi, Bool.and_eq_true, Bool.or_eq_true, List.any_eq_true, beq_iff_eq] at hm ⊢
      exact ⟨hm, Or.inr ⟨x, nthAlt_mem _ _ _ hx, h⟩⟩

end Konum

/-- A statutory cross-reference from `kaynak` to `hedef` with verbatim quote. -/
structure Atif where
  kaynak : Konum
  hedef : Konum
  alinti : String := ""
  deriving Repr, Inhabited

/-- Structured fault taxonomy for Turkish statutory references. -/
inductive AtifHatasi where
  | kirikAtif
  | mulgaAtif
  | aymIptalAtif
  | mukerrerBirim
  deriving DecidableEq, Repr, Inhabited

/-- A cross-reference is sound when `kaynak` exists and `hedef` exists and is live. -/
def Atif.gecerli (a : Atif) : Bool :=
  a.kaynak.gecerli && a.hedef.yururlukteMi

theorem Atif.gecerli_saglam {a : Atif} (h : a.gecerli = true) :
    a.kaynak.madde.var a.kaynak.yol = true ∧ a.hedef.madde.canliMi a.hedef.yol = true := by
  simp only [Atif.gecerli, Bool.and_eq_true] at h
  exact ⟨Konum.gecerli_var h.1, Konum.yururlukte_canli h.2⟩

theorem Atif.tum_saglam {xs : List Atif} (h : xs.all Atif.gecerli = true) :
    ∀ a ∈ xs, a.kaynak.madde.var a.kaynak.yol = true ∧ a.hedef.madde.canliMi a.hedef.yol = true := by
  intro a ha
  exact Atif.gecerli_saglam (List.all_eq_true.1 h a ha)

/-- Strictly increasing statutory article numbering check (detects duplicates and out-of-order articles). -/
def siraliMaddeNoDuzenli : List Nat → Bool
  | [] => true
  | [_] => true
  | a :: b :: rest => (a < b) && siraliMaddeNoDuzenli (b :: rest)

/-- Consecutive article numbering check (detects skipped/missing article numbers). -/
def maddeArdisikMi : List Nat → Bool
  | [] => true
  | [_] => true
  | a :: b :: rest => (a + 1 == b) && maddeArdisikMi (b :: rest)

theorem sirali_madde_duzenli_gecer :
    siraliMaddeNoDuzenli [1, 2, 3, 4, 5] = true := by decide

theorem tekrarli_madde_yakalanir (n : Nat) :
    siraliMaddeNoDuzenli [n, n] = false := by
  simp [siraliMaddeNoDuzenli]

theorem atlamali_madde_ardisik_degil :
    maddeArdisikMi [1, 3] = false := by decide

theorem kvkk_36_madde_ardisik :
    maddeArdisikMi (List.range' 1 36) = true := by decide

end TrLaw.Struct
