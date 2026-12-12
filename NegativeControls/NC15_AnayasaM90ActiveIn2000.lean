import TrLaw

-- Negative Control 15: Deliberately FALSE claim that AY m.90/5 (enacted 2004-05-22) was active in 2000.
-- The Lean 4 kernel MUST reject this theorem.
theorem nc15_anayasa_m90_active_in_2000 :
    TrLaw.Acts.AnayasaReplay.anayasaKurumAktifMi .ay90_5AndlasmaUstunlugu 20000101 = true := by
  decide