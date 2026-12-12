import TrLaw.Acts.YargitayIctihatTMK1

-- Negative control: HGK cannot override an explicit statutory violation (`.ihlal`).
theorem nc24_hgk_overrides_explicit_statute_false :
    (TrLaw.Acts.YargitayIctihatTMK1.kanunBosluguDoldur
      (.ihlal ["Kanun"])
      (some ⟨.hgk, .saglandi ["HGK"], false, false⟩)).sinif = .saglandi := by
  decide
