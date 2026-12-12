import TrLaw

-- Negative Control 04: Deliberately FALSE claim that an AYM m.153/3 annulment deferral can exceed 366 days.
-- The Lean 4 kernel MUST reject this theorem.
def nc04_bad_aym : TrLaw.Logic.AYMDecision where
  esasNo := "2026/999"
  kararNo := "2026/999"
  publishedDay := 100
  deferralDays := 367
  hDeferral := by decide