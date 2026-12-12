import TrLaw

-- Negative Control 07: Deliberately FALSE claim that a worker with 40 months tenure has 14 days notice.
-- The Lean 4 kernel MUST reject this theorem (4857 m.17/d requires 56 days).
theorem nc07_is_kanunu_40_months_notice_14_days :
    TrLaw.Acts.IsKanunu4857.ihbarSuresiGun 40 = 14 := by
  decide