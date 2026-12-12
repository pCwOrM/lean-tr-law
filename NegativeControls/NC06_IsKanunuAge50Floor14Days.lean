import TrLaw

-- Negative Control 06: Deliberately FALSE claim that a 50-year-old worker gets only 14 days annual leave.
-- The Lean 4 kernel MUST reject this theorem (4857 m.53/4 floor is 20 days).
theorem nc06_is_kanunu_age50_floor_14_days :
    TrLaw.Acts.IsKanunu4857.yillikIzinGun 2 50 false = 14 := by
  decide