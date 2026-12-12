import TrLaw.Acts.HumanRightsTreatyBody

-- Negative control: ECHR Arts. 8-11 proportionality discretion (`.acikDoku`) must NOT collapse into `.ihlal`.
theorem nc20_art8_proportionality_collapsed_false :
    (TrLaw.Acts.HumanRightsTreatyBody.aihsM8_11MudahaleTesti true true true).sinif = .ihlal := by
  decide
