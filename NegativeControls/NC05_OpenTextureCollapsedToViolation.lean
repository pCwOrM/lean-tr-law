import TrLaw

-- Negative Control 05: Deliberately FALSE claim that open-textured uncertainty collapses to a violation (`ihlal`).
-- The Lean 4 kernel MUST reject this theorem.
theorem nc05_open_texture_collapsed_to_violation :
    (TrLaw.Logic.Hukum.ve (.saglandi ["ok"]) (.belirsiz .acikDoku ["takdir"])).sinif = .ihlal := by
  decide