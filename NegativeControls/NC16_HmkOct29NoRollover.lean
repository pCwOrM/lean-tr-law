import TrLaw

-- Negative Control 16: Deliberately FALSE claim that Oct 29 (Republic Day, day 302) does not roll over to day 303.
-- The Lean 4 kernel MUST reject this theorem (HMK m.93 + 2429 s.K.).
theorem nc16_hmk_oct29_no_rollover :
    TrLaw.Acts.SurelerHMK6100.ilkIsGunu 302 10 = 302 := by
  decide