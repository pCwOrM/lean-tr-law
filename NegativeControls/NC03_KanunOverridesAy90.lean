import TrLaw

-- Negative Control 03: Deliberately FALSE claim that a Statute outranks AY m.90/5 Human-Rights Treaties.
-- The Lean 4 kernel MUST reject this theorem (AY m.90/5).
theorem nc03_kanun_overrides_ay90 :
    TrLaw.Logic.NormRank.overrides .kanunVeOhalCBK .ay90InsanHaklari := by
  decide