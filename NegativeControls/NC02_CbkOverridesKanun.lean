import TrLaw

-- Negative Control 02: Deliberately FALSE claim that an ordinary CBK outranks a Statute (Kanun).
-- The Lean 4 kernel MUST reject this theorem (AY m.104/17).
theorem nc02_cbk_overrides_kanun :
    TrLaw.Logic.NormRank.overrides .olaganCBK .kanunVeOhalCBK := by
  decide