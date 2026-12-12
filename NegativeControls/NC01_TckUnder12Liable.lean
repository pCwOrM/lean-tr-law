import TrLaw

-- Negative Control 01: Deliberately FALSE claim that age 10 is criminally liable under TCK m.31.
-- The Lean 4 kernel MUST reject this theorem.
theorem nc01_tck_under_12_liable :
    TrLaw.Acts.TCK5237.m31AgeLaw.rules.head!.yields 10 = "tam_ceza_ehliyeti" := by
  decide