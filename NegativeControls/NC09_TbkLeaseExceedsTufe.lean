import TrLaw

-- Negative Control 09: Deliberately FALSE claim that TBK m.344 allows rent increase above 12-month CPI (TUFE).
-- The Lean 4 kernel MUST reject this theorem.
theorem nc09_tbk_lease_exceeds_tufe :
    TrLaw.Acts.TBK6098.kiraArtisUygula 10000 ⟨60, 100, by decide⟩ ⟨45, 100, by decide⟩ = 16000 := by
  decide