import TrLaw.Logic.Hierarchy

/-!
# TrLaw.Acts.AnayasaReplay: 1982–2026 Point-in-Time Constitutional Replay

Copyright 2026 ITouch Systems (Cukurova University Technopark).
Licensed under the Apache License, Version 2.0.

Models the historical evolution of the 1982 Turkish Constitution (Law No. 2709)
across key constitutional milestones:
- `19821109`: Original enactment (`m.1-4` unamendable core).
- `20040522`: Law No. 5170 (`m.90/5` human-rights treaty supremacy).
- `20100912`: Law No. 5982 (`m.148/3` AYM individual application).
- `20170416`: Law No. 6771 (`m.104/17` Presidential Decree hierarchy).

Proves monotonicity of constitutional guarantees over valid dates and exact
point-in-time status at each milestone.
-/

namespace TrLaw.Acts.AnayasaReplay

inductive AnayasalKurum where
  | ilkDortMadde
  | ay90_5AndlasmaUstunlugu
  | aymBireyselBasvuru
  | cbkNormHiyerarsisi
  deriving DecidableEq, Repr, Inhabited

def yururlukTarihi : AnayasalKurum → Nat
  | .ilkDortMadde           => 19821109
  | .ay90_5AndlasmaUstunlugu => 20040522
  | .aymBireyselBasvuru     => 20100912
  | .cbkNormHiyerarsisi     => 20170416

def anayasaKurumAktifMi (k : AnayasalKurum) (tarihYYYYMMDD : Nat) : Bool :=
  decide (yururlukTarihi k ≤ tarihYYYYMMDD)

theorem ilk_dort_madde_1982den_beri_degismez (t : Nat) (ht : 19821109 ≤ t) :
    anayasaKurumAktifMi .ilkDortMadde t = true := by
  simp [anayasaKurumAktifMi, yururlukTarihi, ht]

theorem m90_5_2004_oncesi_yok (t : Nat) (ht : t < 20040522) :
    anayasaKurumAktifMi .ay90_5AndlasmaUstunlugu t = false := by
  have hnot : ¬ (20040522 ≤ t) := Nat.not_le.2 ht
  simp [anayasaKurumAktifMi, yururlukTarihi, hnot]

theorem m90_5_2004_ve_sonrasi_aktif (t : Nat) (ht : 20040522 ≤ t) :
    anayasaKurumAktifMi .ay90_5AndlasmaUstunlugu t = true := by
  simp [anayasaKurumAktifMi, yururlukTarihi, ht]

theorem m148_3_2010_oncesi_yok (t : Nat) (ht : t < 20100912) :
    anayasaKurumAktifMi .aymBireyselBasvuru t = false := by
  have hnot : ¬ (20100912 ≤ t) := Nat.not_le.2 ht
  simp [anayasaKurumAktifMi, yururlukTarihi, hnot]

theorem m148_3_2010_ve_sonrasi_aktif (t : Nat) (ht : 20100912 ≤ t) :
    anayasaKurumAktifMi .aymBireyselBasvuru t = true := by
  simp [anayasaKurumAktifMi, yururlukTarihi, ht]

theorem m104_17_2017_oncesi_yok (t : Nat) (ht : t < 20170416) :
    anayasaKurumAktifMi .cbkNormHiyerarsisi t = false := by
  have hnot : ¬ (20170416 ≤ t) := Nat.not_le.2 ht
  simp [anayasaKurumAktifMi, yururlukTarihi, hnot]

theorem m104_17_2017_ve_sonrasi_aktif (t : Nat) (ht : 20170416 ≤ t) :
    anayasaKurumAktifMi .cbkNormHiyerarsisi t = true := by
  simp [anayasaKurumAktifMi, yururlukTarihi, ht]

theorem anayasa_replay_monoton (k : AnayasalKurum) (t1 t2 : Nat) (ht : t1 ≤ t2) :
    anayasaKurumAktifMi k t1 = true → anayasaKurumAktifMi k t2 = true := by
  intro h
  simp only [anayasaKurumAktifMi, decide_eq_true_eq] at h ⊢
  exact Nat.le_trans h ht

theorem anayasa_2026_tum_kurumlar_aktif (k : AnayasalKurum) :
    anayasaKurumAktifMi k 20261212 = true := by
  cases k <;> decide

theorem anayasa_1982_yalniz_cekirdek_aktif :
    anayasaKurumAktifMi .ilkDortMadde 19821109 = true ∧
    anayasaKurumAktifMi .ay90_5AndlasmaUstunlugu 19821109 = false ∧
    anayasaKurumAktifMi .aymBireyselBasvuru 19821109 = false ∧
    anayasaKurumAktifMi .cbkNormHiyerarsisi 19821109 = false := by
  decide

theorem ay90_5_bireysel_basvurudan_once_geldi :
    yururlukTarihi .ay90_5AndlasmaUstunlugu < yururlukTarihi .aymBireyselBasvuru := by
  decide

theorem bireysel_basvuru_cbk_oncesi_geldi :
    yururlukTarihi .aymBireyselBasvuru < yururlukTarihi .cbkNormHiyerarsisi := by
  decide

end TrLaw.Acts.AnayasaReplay