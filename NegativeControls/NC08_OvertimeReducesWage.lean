import TrLaw

-- Negative Control 08: Deliberately FALSE claim that 50% overtime reduces hourly wage.
-- The Lean 4 kernel MUST reject this theorem (4857 m.41).
theorem nc08_overtime_reduces_wage :
    TrLaw.Acts.IsKanunu4857.fazlaCalismaKatsayi.applyToNat 200 < 200 := by
  decide