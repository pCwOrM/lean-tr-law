import TrLaw

-- Negative Control 12: Deliberately FALSE claim that TKHK m.48 distance withdrawal on day 10 is a violation.
-- The Lean 4 kernel MUST reject this theorem.
theorem nc12_tkhk_withdrawal_denied_day10 :
    (TrLaw.Acts.FSEK5846TKHK6502.caymaHakkiDegerlendir true 10).sinif = .ihlal := by
  decide