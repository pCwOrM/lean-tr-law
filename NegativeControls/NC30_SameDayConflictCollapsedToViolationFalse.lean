import TrLaw.Corpus.TemporalAudit

/-!
# NC30: Collapsing a Same-Day Amendment Tie to Hard Violation (MUST FAIL)

Two conflicting amendments taking effect on the exact same day `d` cannot be ordered by
*lex posterior* and must route to `.belirsiz .acikDoku` (4-valued `OpenTexture`).
Collapsing a same-day tie to `.ihlal` must be rejected by the Lean 4 kernel.
-/

open TrLaw.Corpus.TemporalAudit

theorem nc30_same_day_conflict_collapsed_to_violation_false :
    (degisiklikCakismaDurumu 20130529 20130529).toHukum.sinif = .ihlal := by
  decide
