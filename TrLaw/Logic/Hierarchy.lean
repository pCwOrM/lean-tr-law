import TrLaw.Logic.Resolution
import TrLaw.Logic.Norm

/-!
# TrLaw.Logic.Hierarchy: Turkish Constitutional Norm Hierarchy (Normlar Hiyerarşisi)

Copyright 2026 ITouch Systems (Cukurova University Technopark).
Licensed under the Apache License, Version 2.0.

Encodes the Kelsen-style Turkish constitutional norm hierarchy directly onto
`TrLaw.Logic.Resolution`:

  `Anayasa (5) > AY m.90/5 İnsan Hakları Andlaşmaları (4) >`
  `Kanun / OHAL CBK = YİBK / HGK / CGK (3) > Olağan CBK (2) > Yönetmelik (1) > Tebliğ (0)`

At tier `3`, statutory text (`kanunVeOhalCBK`) outranks `yargitayIBK`, which outranks
`yargitayHGK` / `yargitayCGK` via `subPriority` (`effectivePriority`), while all four
share Kelsen level `3` and outrank `olaganCBK` (`2`).

Proves that any conflict resolved by `NormRank.level` (and `lex posterior` via
`enactedDay` on equal rank) restores statutory consistency (`hierarchy_prevailing_consistent`),
plus concrete pairwise dominance theorems (`anayasa_overrides_kanun`,
`ay90_overrides_kanun`, `kanun_overrides_cbk`, `cbk_overrides_yonetmelik`).
-/

namespace TrLaw.Logic

/-- Turkish constitutional norm hierarchy with equal-tier Yargıtay General Assembly precedents. -/
inductive NormRank where
  | teblig
  | yonetmelik
  | olaganCBK
  | yargitayCGK
  | yargitayHGK
  | yargitayIBK
  | kanunVeOhalCBK
  | ay90InsanHaklari
  | anayasa
  deriving DecidableEq, Repr, Inhabited

namespace NormRank

/-- Numeric Kelsen priority level (`0` lowest .. `5` highest; `3` = Statute / YİBK / HGK / CGK). -/
def level : NormRank → Nat
  | .teblig => 0
  | .yonetmelik => 1
  | .olaganCBK => 2
  | .yargitayCGK => 3
  | .yargitayHGK => 3
  | .yargitayIBK => 3
  | .kanunVeOhalCBK => 3
  | .ay90InsanHaklari => 4
  | .anayasa => 5

/-- Intra-tier precedence (`kanunVeOhalCBK = 3 > yargitayIBK = 2 > yargitayHGK/CGK = 1`). -/
def subPriority : NormRank → Nat
  | .kanunVeOhalCBK => 3
  | .yargitayIBK => 2
  | .yargitayHGK => 1
  | .yargitayCGK => 1
  | _ => 0

/-- Combined rank key preserving strict statutory priority inside equal Kelsen tier 3. -/
def effectivePriority (r : NormRank) : Nat :=
  r.level * 10 + r.subPriority

/-- `a` strictly outranks `b` in the Turkish norm hierarchy. -/
def overrides (a b : NormRank) : Prop := b.level < a.level

instance : DecidableRel overrides := fun a b =>
  inferInstanceAs (Decidable (b.level < a.level))

theorem anayasa_overrides_kanun : overrides .anayasa .kanunVeOhalCBK := by decide
theorem ay90_overrides_kanun : overrides .ay90InsanHaklari .kanunVeOhalCBK := by decide
theorem kanun_overrides_cbk : overrides .kanunVeOhalCBK .olaganCBK := by decide
theorem cbk_overrides_yonetmelik : overrides .olaganCBK .yonetmelik := by decide
theorem yonetmelik_overrides_teblig : overrides .yonetmelik .teblig := by decide

theorem yibk_hgk_cgk_kanun_ile_es_basamakta :
    yargitayIBK.level = kanunVeOhalCBK.level ∧
    yargitayHGK.level = kanunVeOhalCBK.level ∧
    yargitayCGK.level = kanunVeOhalCBK.level := by decide

theorem yibk_overrides_cbk : overrides .yargitayIBK .olaganCBK := by decide
theorem hgk_overrides_cbk : overrides .yargitayHGK .olaganCBK := by decide
theorem cgk_overrides_cbk : overrides .yargitayCGK .olaganCBK := by decide

theorem anayasa_overrides_yibk : overrides .anayasa .yargitayIBK := by decide
theorem anayasa_overrides_hgk : overrides .anayasa .yargitayHGK := by decide
theorem anayasa_overrides_cgk : overrides .anayasa .yargitayCGK := by decide
theorem ay90_overrides_hgk : overrides .ay90InsanHaklari .yargitayHGK := by decide
theorem ay90_overrides_cgk : overrides .ay90InsanHaklari .yargitayCGK := by decide

theorem acik_kanun_ictihat_catismasinda_ustun :
    yargitayIBK.effectivePriority < kanunVeOhalCBK.effectivePriority ∧
    yargitayHGK.effectivePriority < yargitayIBK.effectivePriority := by decide

end NormRank

/-- A rule tagged with its Kelsen rank and enactment day (for *lex posterior* ties). -/
structure RankedRule (Case Out : Type) where
  rule : Rule Case Out
  rank : NormRank
  enactedDay : Nat

/-- Composite rank key: higher `NormRank.level` dominates; equal ranks tie-break by `enactedDay`. -/
def hierarchyKey {Case Out : Type} (r : RankedRule Case Out) (baseMaxDay : Nat) : Nat :=
  r.rank.level * (baseMaxDay + 1) + r.enactedDay

/-- Preference relation induced by the Turkish norm hierarchy (`lex superior` then `lex posterior`). -/
def hierarchyPrefer {Case Out : Type} (rankOf : Rule Case Out → Nat) (r₁ r₂ : Rule Case Out) : Prop :=
  rankOf r₂ < rankOf r₁

/-- Under `hierarchyPrefer`, any law where conflicting rules have distinct hierarchy/enactment ranks is consistent. -/
theorem hierarchy_prevailing_consistent {Case Out : Type}
    (L : Law Case Out) (rankOf : Rule Case Out → Nat)
    (irrefl : ∀ o, ¬ L.clash o o)
    (distinct : ∀ c, ∀ r₁ ∈ L.rules, ∀ r₂ ∈ L.rules,
      r₁.covers c → r₂.covers c → L.clash (r₁.yields c) (r₂.yields c) → rankOf r₁ ≠ rankOf r₂) :
    (L.prevailing (hierarchyPrefer rankOf)).Consistent :=
  L.prevailing_by_rank_consistent rankOf irrefl distinct

end TrLaw.Logic
