import TrLaw

-- Negative Control 14: Deliberately FALSE claim that TCK m.7/2 picks the harsher 36-month penalty over 24 months.
-- The Lean 4 kernel MUST reject this theorem (TCK m.7/2 lex mitior).
theorem nc14_tck7_harsher_law_picked :
    TrLaw.Acts.TCK7LeheKanun.leheCeza2 24 36 = 36 := by
  decide