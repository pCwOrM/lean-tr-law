import TrLaw.Logic.Measure
import TrLaw.Logic.Grid
import TrLaw.Logic.DeonticTR
import TrLaw.Logic.OpenTexture
import TrLaw.Struct.Basic

/-!
# TrLaw.Acts.IsKanunu4857: Turkish Labor Law No. 4857 & Severance (1475 Art. 14)

Copyright 2026 ITouch Systems (Cukurova University Technopark).
Licensed under the Apache License, Version 2.0.

Formalizes:
1. O(1) cross-references across Law No. 4857 (`m.17`, `m.24`, `m.25`, `m.26`, `m.41`, `m.53`, `m.63`)
   and Law No. 1475 Art. 14.
2. Art. 17 notice period (`14 / 28 / 42 / 56` days) with monotonicity and exhaustive `NLaw` grid.
3. Art. 53 annual paid leave (`0 / 14 / 20 / 26` days, age `<= 18` or `>= 50` floor of `20`,
   and `+4` underground work bonus).
4. Art. 41 overtime (`%50` = `3/2`) and extra-hours (`%25` = `5/4`) exact rational multipliers.
5. 1475 Art. 14 severance pay ceiling (`min brutUcret tavan * tamYil`).
6. Art. 26 summary termination forfeiture (`6` business days / `365` days) with explicit
   open-texture boundary for just cause (*haklı neden*).
-/

namespace TrLaw.Acts.IsKanunu4857

open TrLaw.Logic
open TrLaw.Struct

private def mkIsk (id : String) (subs : List (String × Durum)) (alinti : String := "") : Madde :=
  { kanunNo := "4857", id := id, durum := .yururlukte, altBirimler := subs, alinti := alinti }

def m17 := mkIsk "17" [("1", .yururlukte), ("2", .yururlukte)]
  "İş sözleşmeleri; işi altı aydan az sürmüş olan işçi için iki hafta, altı aydan birbuçuk yıla kadar dört hafta, birbuçuk yıldan üç yıla kadar altı hafta, üç yıldan fazla sekiz hafta sonra feshedilmiş sayılır."

def m24 := mkIsk "24" [("1", .yururlukte), ("2", .yururlukte)] "İşçinin haklı nedenle derhal fesih hakkı."
def m25 := mkIsk "25" [("1", .yururlukte), ("2", .yururlukte)] "İşverenin haklı nedenle derhal fesih hakkı."
def m26 := mkIsk "26" [("1", .yururlukte)]
  "24 ve 25 inci maddelerde gösterilen ahlak ve iyiniyet kurallarına uymayan hallere dayanarak işçi veya işveren için tanınmış olan sözleşmeyi fesih yetkisi, iki taraftan birinin bu çeşit davranışlarda bulunduğunu diğer tarafın öğrendiği günden başlayarak altı iş günü geçtikten ve her halde fiilin gerçekleşmesinden itibaren bir yıl sonra kullanılamaz."

def m41 := mkIsk "41" [("1", .yururlukte), ("2", .yururlukte), ("3", .yururlukte), ("8", .yururlukte)]
  "Her bir saat fazla çalışma için verilecek ücret normal çalışma ücretinin saat başına düşen miktarının yüzde elli yükseltilmesi suretiyle ödenir."

def m53 := mkIsk "53" [("1", .yururlukte), ("4", .yururlukte), ("5", .yururlukte)]
  "Ancak onsekiz ve daha küçük yaştaki işçilerle elli ve daha yukarı yaştaki işçilere verilecek yıllık ücretli izin süresi yirmi günden az olamaz."

def m63 := mkIsk "63" [("1", .yururlukte)] "Genel bakımdan çalışma süresi haftada en çok kırkbeş saattir."

def m1475_14 : Madde :=
  { kanunNo := "1475", id := "14", durum := .yururlukte
    altBirimler := [("1", .yururlukte), ("14", .yururlukte)]
    alinti := "İşçinin işe başladığı tarihten itibaren hizmet aktinin devamı süresince her geçen tam yıl için işverence işçiye 30 günlük ücreti tutarında kıdem tazminatı ödenir." }

def isKanunuRefs : List Atif :=
  [ { kaynak := { madde := m26, yol := "1", idx := some 0 }
      hedef  := { madde := m24, yol := "2", idx := some 1 }
      alinti := "m.26 altı iş günü hak düşürücü süre m.24/2 haklı feshe atıf yapar." }
  , { kaynak := { madde := m26, yol := "1", idx := some 0 }
      hedef  := { madde := m25, yol := "2", idx := some 1 }
      alinti := "m.26 altı iş günü hak düşürücü süre m.25/2 haklı feshe atıf yapar." }
  , { kaynak := { madde := m41, yol := "1", idx := some 0 }
      hedef  := { madde := m63, yol := "1", idx := some 0 }
      alinti := "m.41 fazla çalışma haftalık 45 saatlik m.63 eşiğine dayanır." }
  , { kaynak := { madde := m1475_14, yol := "1", idx := some 0 }
      hedef  := { madde := m24, yol := "1", idx := some 0 }
      alinti := "1475 s.K. m.14 kıdem tazminatı haklı fesih bağlantısı." }
  ]

theorem isKanunu_refs_sound : isKanunuRefs.all Atif.gecerli = true := by decide

theorem isKanunu_refs_expanded :
    ∀ a ∈ isKanunuRefs, a.kaynak.madde.var a.kaynak.yol = true ∧ a.hedef.madde.canliMi a.hedef.yol = true :=
  Atif.tum_saglam isKanunu_refs_sound

/-! ## Art. 17 Notice Period (İhbar Süresi) -/

def ihbarSuresiGun (kidemAy : Nat) : Nat :=
  if kidemAy < 6 then 14
  else if kidemAy < 18 then 28
  else if kidemAy < 36 then 42
  else 56

theorem ihbar_alt_sinir (kidemAy : Nat) : 14 ≤ ihbarSuresiGun kidemAy := by
  unfold ihbarSuresiGun
  by_cases h1 : kidemAy < 6 <;> by_cases h2 : kidemAy < 18 <;> by_cases h3 : kidemAy < 36 <;>
  simp [h1, h2, h3]

theorem ihbar_ust_sinir (kidemAy : Nat) : ihbarSuresiGun kidemAy ≤ 56 := by
  unfold ihbarSuresiGun
  by_cases h1 : kidemAy < 6 <;> by_cases h2 : kidemAy < 18 <;> by_cases h3 : kidemAy < 36 <;>
  simp [h1, h2, h3]

theorem ihbar_monoton (a b : Nat) (h : a ≤ b) : ihbarSuresiGun a ≤ ihbarSuresiGun b := by
  unfold ihbarSuresiGun
  by_cases ha1 : a < 6 <;> by_cases ha2 : a < 18 <;> by_cases ha3 : a < 36 <;>
  by_cases hb1 : b < 6 <;> by_cases hb2 : b < 18 <;> by_cases hb3 : b < 36 <;>
  simp [ha1, ha2, ha3, hb1, hb2, hb3] <;> omega

def differStr (a b : String) : Bool := a != b

def ihbarGrid : NLaw String where
  rules :=
    [ ⟨"4857 m.17/a: < 6 ay -> 2 hafta", .under 6, "14_gun"⟩
    , ⟨"4857 m.17/b: 6-17 ay -> 4 hafta", .both (.atLeast 6) (.under 18), "28_gun"⟩
    , ⟨"4857 m.17/c: 18-35 ay -> 6 hafta", .both (.atLeast 18) (.under 36), "42_gun"⟩
    , ⟨"4857 m.17/d: >= 36 ay -> 8 hafta", .atLeast 36, "56_gun"⟩
    ]
  clash := differStr

theorem ihbar_grid_consistent : ihbarGrid.toDLaw.toLaw.Consistent := by
  apply ihbarGrid.consistent_iff.2
  have h : (ihbarGrid.toDLaw.contradictions ihbarGrid.points).isEmpty = true := by decide
  exact List.isEmpty_iff.mp h

theorem ihbar_grid_complete :
    ihbarGrid.toDLaw.toLaw.Complete (fun _ => Cond.always.eval 0 = true) := by
  have hc := (ihbarGrid.complete_iff .always).2 (by decide)
  intro x _
  exact hc x rfl

/-! ## Art. 53 Annual Paid Leave (Yıllık Ücretli İzin) -/

def temelYillikIzin (kidemYil : Nat) : Nat :=
  if kidemYil < 1 then 0
  else if kidemYil ≤ 5 then 14
  else if kidemYil < 15 then 20
  else 26

def yillikIzinGun (kidemYil yas : Nat) (yerAlti : Bool) : Nat :=
  if kidemYil < 1 then 0
  else
    let taban := temelYillikIzin kidemYil
    let yasTaban := if yas ≤ 18 || yas ≥ 50 then max taban 20 else taban
    if yerAlti then yasTaban + 4 else yasTaban

theorem yillikIzin_bir_yil_alti_sifir (yas : Nat) (yerAlti : Bool) :
    yillikIzinGun 0 yas yerAlti = 0 := by
  simp [yillikIzinGun]

theorem yillikIzin_yas_18_alti_taban_20 (kidemYil yas : Nat) (hk : 1 ≤ kidemYil) (hy : yas ≤ 18) (yerAlti : Bool) :
    20 ≤ yillikIzinGun kidemYil yas yerAlti := by
  have hnot : ¬ (kidemYil < 1) := Nat.not_lt.2 hk
  have hyb : (decide (yas ≤ 18) || decide (yas ≥ 50)) = true := by simp [hy]
  simp only [yillikIzinGun, hnot, ↓reduceIte, hyb]
  cases yerAlti <;> simp <;> omega

theorem yillikIzin_yas_50_ustu_taban_20 (kidemYil yas : Nat) (hk : 1 ≤ kidemYil) (hy : 50 ≤ yas) (yerAlti : Bool) :
    20 ≤ yillikIzinGun kidemYil yas yerAlti := by
  have hnot : ¬ (kidemYil < 1) := Nat.not_lt.2 hk
  have hyb : (decide (yas ≤ 18) || decide (yas ≥ 50)) = true := by simp [hy]
  simp only [yillikIzinGun, hnot, ↓reduceIte, hyb]
  cases yerAlti <;> simp <;> omega

theorem yillikIzin_yeralti_arti4 (kidemYil yas : Nat) (hk : 1 ≤ kidemYil) :
    yillikIzinGun kidemYil yas true = yillikIzinGun kidemYil yas false + 4 := by
  have hnot : ¬ (kidemYil < 1) := Nat.not_lt.2 hk
  simp [yillikIzinGun, hnot]

theorem temelYillikIzin_monoton (a b : Nat) (h : a ≤ b) : temelYillikIzin a ≤ temelYillikIzin b := by
  unfold temelYillikIzin
  by_cases ha1 : a < 1 <;> by_cases ha2 : a ≤ 5 <;> by_cases ha3 : a < 15 <;>
  by_cases hb1 : b < 1 <;> by_cases hb2 : b ≤ 5 <;> by_cases hb3 : b < 15 <;>
  simp [ha1, ha2, ha3, hb1, hb2, hb3] <;> omega

theorem yillikIzin_ust_sinir_30 (kidemYil yas : Nat) (yerAlti : Bool) :
    yillikIzinGun kidemYil yas yerAlti ≤ 30 := by
  unfold yillikIzinGun temelYillikIzin
  by_cases hk : kidemYil < 1
  · simp [hk]
  · by_cases h5 : kidemYil ≤ 5 <;> by_cases h15 : kidemYil < 15 <;>
    by_cases hy : (yas ≤ 18 || yas ≥ 50) = true <;> cases yerAlti <;>
    simp [hk, h5, h15, hy] <;> omega

/-! ## Art. 41 Overtime & 1475 Art. 14 Severance Ceiling -/

def fazlaCalismaKatsayi : RatTR := ⟨3, 2, by decide⟩ -- +50%
def fazlaSureKatsayi    : RatTR := ⟨5, 4, by decide⟩ -- +25%

theorem fazlaSure_lt_fazlaCalisma : RatTR.lt fazlaSureKatsayi fazlaCalismaKatsayi := by decide

theorem fazlaCalisma_ucret_artirir (saatUcreti : Nat) (hu : 2 ≤ saatUcreti) :
    saatUcreti < fazlaCalismaKatsayi.applyToNat saatUcreti := by
  unfold RatTR.applyToNat fazlaCalismaKatsayi
  simp only
  omega

theorem fazlaSure_ucret_artirir (saatUcreti : Nat) (hu : 4 ≤ saatUcreti) :
    saatUcreti < fazlaSureKatsayi.applyToNat saatUcreti := by
  unfold RatTR.applyToNat fazlaSureKatsayi
  simp only
  omega

def fazlaCalismaGerekliMi (haftalikSaat : Nat) : Bool := 45 < haftalikSaat

theorem haftalik_45_saat_esik (s : Nat) :
    fazlaCalismaGerekliMi s = true ↔ 45 < s := by
  simp [fazlaCalismaGerekliMi]

def yillikFazlaCalismaSinirIci (yillikSaat : Nat) : Bool := yillikSaat ≤ 270

theorem yillik_270_saat_tavan_kontrol (s : Nat) :
    yillikFazlaCalismaSinirIci s = true ↔ s ≤ 270 := by
  simp [yillikFazlaCalismaSinirIci]

def kidemTazminati (tamYil brutUcret tavan : Nat) : Nat :=
  if tamYil = 0 then 0 else min brutUcret tavan * tamYil

theorem kidem_sifir_yil (brutUcret tavan : Nat) :
    kidemTazminati 0 brutUcret tavan = 0 := by
  simp [kidemTazminati]

theorem kidem_tavan_asmaz (tamYil brutUcret tavan : Nat) :
    kidemTazminati tamYil brutUcret tavan ≤ tavan * tamYil := by
  unfold kidemTazminati
  by_cases h : tamYil = 0
  · simp [h]
  · simp only [h, ↓reduceIte]
    exact Nat.mul_le_mul_right tamYil (Nat.min_le_right brutUcret tavan)

theorem kidem_monoton_yil (y1 y2 brutUcret tavan : Nat) (hy : y1 ≤ y2) :
    kidemTazminati y1 brutUcret tavan ≤ kidemTazminati y2 brutUcret tavan := by
  unfold kidemTazminati
  by_cases h1 : y1 = 0 <;> by_cases h2 : y2 = 0
  · simp [h1, h2]
  · simp [h1, h2]
  · omega
  · simp only [h1, h2, ↓reduceIte]
    exact Nat.mul_le_mul_left (min brutUcret tavan) hy

theorem kidem_monoton_ucret (tamYil u1 u2 tavan : Nat) (hu : u1 ≤ u2) :
    kidemTazminati tamYil u1 tavan ≤ kidemTazminati tamYil u2 tavan := by
  unfold kidemTazminati
  by_cases h : tamYil = 0
  · simp [h]
  · simp only [h, ↓reduceIte]
    have hm : min u1 tavan ≤ min u2 tavan := by omega
    exact Nat.mul_le_mul_right tamYil hm

/-! ## Art. 26 Forfeiture & Open-Texture Just-Cause Boundary -/

def hakliFesihDegerlendir (ogrenmedenIsGunu olaydanGun : Nat) (hakliNedenAcikDoku : Bool) : Hukum :=
  if ogrenmedenIsGunu > 6 then
    .ihlal ["4857 m.26: Öğrenmeden itibaren 6 iş günü hak düşürücü süresi aşılmış"]
  else if olaydanGun > 365 then
    .ihlal ["4857 m.26: Olaydan itibaren 1 yıllık azami süre aşılmış"]
  else if hakliNedenAcikDoku then
    .belirsiz .acikDoku ["4857 m.24-25 haklı neden değerlendirmesi yargısal takdir alanındadır"]
  else
    .saglandi ["4857 m.26 hak düşürücü süreler içinde"]

theorem hakliFesih_alti_isgunu_asimi_ihlal (g o : Nat) (hg : 6 < g) (a : Bool) :
    (hakliFesihDegerlendir g o a).sinif = .ihlal := by
  simp [hakliFesihDegerlendir, hg, Hukum.sinif]

theorem hakliFesih_bir_yil_asimi_ihlal (g o : Nat) (hg : g ≤ 6) (ho : 365 < o) (a : Bool) :
    (hakliFesihDegerlendir g o a).sinif = .ihlal := by
  have hn : ¬ (g > 6) := Nat.not_lt.2 hg
  simp [hakliFesihDegerlendir, hn, ho, Hukum.sinif]

theorem hakliFesih_acikDoku_ihlal_degil (g o : Nat) (hg : g ≤ 6) (ho : o ≤ 365) :
    (hakliFesihDegerlendir g o true).sinif ≠ .ihlal := by
  have hn1 : ¬ (g > 6) := Nat.not_lt.2 hg
  have hn2 : ¬ (o > 365) := Nat.not_lt.2 ho
  simp [hakliFesihDegerlendir, hn1, hn2, Hukum.sinif]

end TrLaw.Acts.IsKanunu4857