import TrLaw.Struct.Basic

/-!
# TrLaw.Acts.SurelerHMK6100: National Holidays (Law 2429) & Civil Procedure Deadlines (HMK 6100)

Copyright 2026 ITouch Systems (Cukurova University Technopark).
Licensed under the Apache License, Version 2.0.

Formalizes Turkish procedural deadline computation over day-of-year indices:
1. O(1) cross-references (`2429 s.K. m.1-2` and `HMK 6100 m.93, m.102, m.104`).
2. Fixed national holidays under Law No. 2429 (Jan 1 [1], Apr 23 [113], May 1 [121],
   May 19 [139], Jul 15 [196], Aug 30 [242], Oct 29 [302]) + weekends (`g % 7 = 6` or `0`).
3. Judicial recess (*adli tatil*, HMK m.102: July 20 [201] .. August 31 [243]) and the
   automatic 7-day extension to September 7 [250] (HMK m.104).
4. Structurally recursive `ilkIsGunu` proving non-shrinkage (`g ≤ ilkIsGunu g k`)
   and exact holiday rollover (`302 -> 303`).
-/

namespace TrLaw.Acts.SurelerHMK6100

open TrLaw.Struct

def k2429_1 : Madde :=
  { kanunNo := "2429", id := "1", durum := .yururlukte
    altBirimler := [("1", .yururlukte)]
    alinti := "1923 yılında Cumhuriyetin ilan edildiği 29 Ekim günü Ulusal Bayramdır." }

def hmk93 : Madde :=
  { kanunNo := "6100", id := "93", durum := .yururlukte
    altBirimler := [("1", .yururlukte)]
    alinti := "Resmi tatil günleri süreye dahildir. Sürenin son gününün resmi tatil gününe rastlaması halinde, süre tatili takip eden ilk iş günü çalışma saati sonunda biter." }

def hmk102 : Madde :=
  { kanunNo := "6100", id := "102", durum := .yururlukte
    altBirimler := [("1", .yururlukte)]
    alinti := "Adli tatil, her yıl yirmi temmuzda başlar, otuz bir ağustosta sona erer. Yeni adli yıl bir eylülde başlar." }

def hmk104 : Madde :=
  { kanunNo := "6100", id := "104", durum := .yururlukte
    altBirimler := [("1", .yururlukte)]
    alinti := "Adli tatile tabi olan dava ve işlerde, bu Kanunun tayin ettiği sürelerin bitmesi tatil zamanına rastlarsa, bu süreler ayrıca bir karara gerek olmaksızın adli tatilin bittiği günden itibaren bir hafta uzatılmış sayılır." }

def hmkSureRefs : List Atif :=
  [ { kaynak := { madde := hmk104, yol := "1", idx := some 0 }
      hedef  := { madde := hmk102, yol := "1", idx := some 0 }
      alinti := "HMK m.104 bir haftalık uzama, m.102 adli tatilin bitimine bağlıdır." }
  , { kaynak := { madde := hmk93,  yol := "1", idx := some 0 }
      hedef  := { madde := k2429_1, yol := "1", idx := some 0 }
      alinti := "HMK m.93 resmi tatil uzaması 2429 s.K. bayram günlerini kapsar." }
  ]

theorem hmk_sure_refs_sound : hmkSureRefs.all Atif.gecerli = true := by decide

/-! ## National Holidays (2429), Weekends, Judicial Recess (HMK m.102/104) -/

def resmiTatilMi (yilGunu : Nat) : Bool :=
  yilGunu == 1 || yilGunu == 113 || yilGunu == 121 || yilGunu == 139 ||
  yilGunu == 196 || yilGunu == 242 || yilGunu == 302

def haftaSonuMu (yilGunu : Nat) : Bool :=
  (yilGunu % 7 == 6) || (yilGunu % 7 == 0)

def isGunuDegil (yilGunu : Nat) : Bool :=
  resmiTatilMi yilGunu || haftaSonuMu yilGunu

def adliTatilMi (yilGunu : Nat) : Bool :=
  decide (201 ≤ yilGunu && yilGunu ≤ 243)

/-- Rolls forward to the first business day using structural fuel `adim`. -/
def ilkIsGunu (g : Nat) : Nat → Nat
  | 0 => g
  | adim + 1 => if isGunuDegil g then ilkIsGunu (g + 1) adim else g

/-- Computes HMK procedural deadline end day-of-year. -/
def hmkSureSonu (baslangic sure : Nat) (adliTatileTabi : Bool) : Nat :=
  let ham := baslangic + sure
  if adliTatileTabi && adliTatilMi ham then
    ilkIsGunu 250 10
  else
    ilkIsGunu ham 10

theorem cumhuriyet_bayrami_tatil : resmiTatilMi 302 = true := by decide
theorem zafer_bayrami_tatil : resmiTatilMi 242 = true := by decide
theorem adli_tatil_araligi_dogru :
    adliTatilMi 200 = false ∧ adliTatilMi 201 = true ∧ adliTatilMi 243 = true ∧ adliTatilMi 244 = false := by
  decide

theorem ilkIsGunu_asla_geri_gitmez (g adim : Nat) : g ≤ ilkIsGunu g adim := by
  induction adim generalizing g with
  | zero => exact Nat.le_refl _
  | succ k ih =>
    unfold ilkIsGunu
    split
    · exact Nat.le_trans (Nat.le_succ g) (ih (g + 1))
    · exact Nat.le_refl _

theorem ilkIsGunu_is_gununde_sabit (g k : Nat) (h : isGunuDegil g = false) :
    ilkIsGunu g (k + 1) = g := by
  simp [ilkIsGunu, h]

theorem hmk_adli_tatil_7_gun_uzar (b s : Nat) (had : adliTatilMi (b + s) = true) :
    250 ≤ hmkSureSonu b s true := by
  simp only [hmkSureSonu, Bool.true_and, had, ↓reduceIte]
  exact ilkIsGunu_asla_geri_gitmez 250 10

theorem hmk_sure_asla_kisalmaz (b s : Nat) :
    b + s ≤ hmkSureSonu b s false := by
  simp only [hmkSureSonu, Bool.false_and, Bool.false_eq_true, ↓reduceIte]
  exact ilkIsGunu_asla_geri_gitmez (b + s) 10

theorem hmk_29_ekim_30_ekime_sarkar : ilkIsGunu 302 10 = 303 := by decide
theorem hmk_19_mayis_ilk_is_gunu_141 : ilkIsGunu 139 10 = 141 := by decide

theorem adli_tatil_sonu_30_agustos_icin_250 :
    hmkSureSonu 232 10 true = 250 := by decide

end TrLaw.Acts.SurelerHMK6100