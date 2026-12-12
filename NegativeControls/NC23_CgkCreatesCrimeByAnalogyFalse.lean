import TrLaw.Acts.YargitayIctihatTMK1

-- Negative control: CGK can NEVER create a new crime or penalty by analogy (TCK m.2/3).
theorem nc23_cgk_creates_crime_by_analogy_false :
    (TrLaw.Acts.YargitayIctihatTMK1.kanunBosluguDoldur
      (.belirsiz .normBoslugu ["bosluk"])
      (some ⟨.cgk, .saglandi ["ceza"], true, false⟩)).sinif = .saglandi := by
  decide
