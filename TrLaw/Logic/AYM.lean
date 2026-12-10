import TrLaw.Logic.Time
import TrLaw.Logic.Amend

/-!
# TrLaw.Logic.AYM: Constitutional Court (AYM m.153/3) Deferred Annulment Engine

Copyright 2026 ITouch Systems (Cukurova University Technopark).
Licensed under the Apache License, Version 2.0.

Under Article 153(3) of the 1982 Turkish Constitution, when the Constitutional Court
(Anayasa Mahkemesi, AYM) annuls a statutory provision, it may defer the effective
date of annulment by up to 1 year (e.g. 9 months / 270 days) to let Parliament (TBMM)
enact a replacement.

This module models `AYMDecision`, `AYMVersioned`, and `AYMLaw`, and proves:
- `inForce_during_deferral`: the provision remains legally in force before `effectiveDay`.
- `not_inForce_after_effective`: the provision ceases to be in force on `effectiveDay`.
- `annulment_effective_creates_gap`: if the sole rule covering case `c` is annulled
  without replacement, `L.onDay a.effectiveDay` has an explicit `Gap` witness.
- `replacement_closes_annulment_gap`: enacting a replacement rule on or before
  `effectiveDay` closes the gap and restores `Complete`.
-/

namespace TrLaw.Logic

/-- An AYM annulment decision with bounded deferral window (`≤ 366` days under AY m.153/3). -/
structure AYMDecision where
  esasNo : String
  kararNo : String
  publishedDay : Nat
  deferralDays : Nat
  hDeferral : deferralDays ≤ 366 := by decide
  deriving Repr

/-- The day on which the AYM annulment takes legal effect. -/
def AYMDecision.effectiveDay (a : AYMDecision) : Nat :=
  a.publishedDay + a.deferralDays

/-- A statutory rule with enactment day and optional AYM annulment decision. -/
structure AYMVersioned (Case Out : Type) where
  rule : Rule Case Out
  since : Nat
  annulment : Option AYMDecision := none

/-- Whether `v` is in force on day `d`. -/
def AYMVersioned.inForceOn {Case Out : Type} (v : AYMVersioned Case Out) (d : Nat) : Bool :=
  decide (v.since ≤ d) && match v.annulment with
    | none => true
    | some a => decide (d < a.effectiveDay)

/-- A body of law tracked across AYM annulment timelines. -/
structure AYMLaw (Case Out : Type) where
  versions : List (AYMVersioned Case Out)
  clash : Out → Out → Prop

namespace AYMLaw

variable {Case Out : Type}

/-- Snapshot of the law in force on day `d`. -/
def onDay (L : AYMLaw Case Out) (d : Nat) : Law Case Out where
  rules := (L.versions.filter fun v => v.inForceOn d).map (·.rule)
  clash := L.clash

theorem onDay_mem (L : AYMLaw Case Out) (d : Nat) (r : Rule Case Out)
    (h : r ∈ (L.onDay d).rules) :
    ∃ v ∈ L.versions, v.inForceOn d = true ∧ v.rule = r := by
  simp only [onDay, List.mem_map, List.mem_filter] at h
  obtain ⟨v, ⟨hv, hf⟩, rfl⟩ := h
  exact ⟨v, hv, hf, rfl⟩

end AYMLaw

theorem inForce_during_deferral {Case Out : Type}
    (v : AYMVersioned Case Out) (a : AYMDecision)
    (ha : v.annulment = some a) (d : Nat)
    (hs : v.since ≤ d) (hd : d < a.effectiveDay) :
    v.inForceOn d = true := by
  simp only [AYMVersioned.inForceOn, ha, Bool.and_eq_true, decide_eq_true_eq]
  exact ⟨hs, hd⟩

theorem not_inForce_after_effective {Case Out : Type}
    (v : AYMVersioned Case Out) (a : AYMDecision)
    (ha : v.annulment = some a) (d : Nat)
    (hd : a.effectiveDay ≤ d) :
    v.inForceOn d = false := by
  simp only [AYMVersioned.inForceOn, ha, Bool.and_eq_false_iff, decide_eq_false_iff_not]
  exact Or.inr (Nat.not_lt.2 hd)

/-- If the sole version covering case `c` in domain `dom` is annulled by AYM decision `a`
and no other active version covers `c` on `a.effectiveDay`, then `L.onDay a.effectiveDay`
exhibits an explicit `Gap` witness. -/
def annulment_effective_creates_gap {Case Out : Type}
    (L : AYMLaw Case Out) (dom : Case → Prop) (a : AYMDecision)
    (c : Case) (hc : dom c)
    (noneCovers : ∀ v ∈ L.versions, v.inForceOn a.effectiveDay = true → ¬ v.rule.covers c) :
    Gap (L.onDay a.effectiveDay) dom where
  case := c
  in_dom := hc
  uncovered := by
    intro r hr hcov
    obtain ⟨v, hv, hin, rfl⟩ := L.onDay_mem a.effectiveDay r hr
    exact noneCovers v hv hin hcov

/-- Enacting a replacement rule that is in force on `d` closes the gap for case `c`
and preserves completeness for any law extended by `replacement`. -/
theorem replacement_closes_annulment_gap {Case Out : Type}
    (L : AYMLaw Case Out) (rep : AYMVersioned Case Out)
    (d : Nat) (hin : rep.inForceOn d = true)
    (dom : Case → Prop)
    (hcover : ∀ c, dom c → rep.rule.covers c ∨ ∃ o, (L.onDay d).Yields c o) :
    ({ versions := rep :: L.versions, clash := L.clash : AYMLaw Case Out }.onDay d).Complete dom := by
  intro c hdc
  rcases hcover c hdc with hrep | ⟨o, r, hr, hcov, hy⟩
  · refine ⟨rep.rule.yields c, rep.rule, ?_, hrep, rfl⟩
    simp only [AYMLaw.onDay, List.mem_map, List.mem_filter]
    exact ⟨rep, ⟨List.Mem.head _, hin⟩, rfl⟩
  · refine ⟨o, r, ?_, hcov, hy⟩
    obtain ⟨v, hv, hvin, rfl⟩ := L.onDay_mem d r hr
    simp only [AYMLaw.onDay, List.mem_map, List.mem_filter]
    exact ⟨v, ⟨List.Mem.tail _ hv, hvin⟩, rfl⟩

end TrLaw.Logic
