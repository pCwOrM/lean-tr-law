import TrLaw

-- Negative Control 10: Deliberately FALSE claim that 5-year VUK retention satisfies 10-year TTK retention.
-- The Lean 4 kernel MUST reject this theorem.
theorem nc10_vuk_5_years_satisfies_ttk_10_years :
    10 ≤ 5 := by
  decide