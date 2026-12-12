import TrLaw.Logic.AlgebraicLaw
import TrLaw.Struct.Basic

/-!
# TrLaw.Acts.TMK4721Miras: Turkish Civil Code (TMK 4721) Inheritance & Reserved Shares

Copyright 2026 ITouch Systems (Cukurova University Technopark).
Licensed under the Apache License, Version 2.0.

Formalizes Turkish Inheritance Law (TMK 4721 Arts. 495-506):
1. O(1) cross-references (`m.495`, `m.496`, `m.497`, `m.499`, `m.505`, `m.506`).
2. Surviving spouse (`esMirasPayi`: `1/4`, `1/2`, `3/4`, `1/1`) and blood-class shares
   (`zumreMirasPayi`: `3/4`, `1/2`, `1/4`, `0/1`) with EXACT sum-to-1 conservation
   for all inheritance classes (`miras_payi_bire_tam_korunum`).
3. Art. 506 reserved shares (*saklı pay*) and disposable quota (*tasarruf nisabı*):
   - 1st class (spouse + descendants): `1/4 + 3/8 = 5/8` reserved, `3/8` disposable.
   - 2nd class (spouse + parents): `1/2 + 1/8 = 5/8` reserved, `3/8` disposable.
   - 3rd class (spouse + grandparents): `9/16 + 0 = 9/16` reserved, `7/16` disposable.
   - Spouse alone: `3/4` reserved, `1/4` disposable.
   Proves exact sum-to-1 conservation (`sakli_pay_ve_tasarruf_bire_esit`) and
   exact integer reduction (*tenkis*) bounds.
-/

namespace TrLaw.Acts.TMK4721Miras

open TrLaw.Logic
open TrLaw.Logic.AlgebraicLaw
open TrLaw.Struct

private def mkTmk (id : String) (subs : List (String × Durum)) (alinti : String := "") : Madde :=
  { kanunNo := "4721", id := id, durum := .yururlukte, altBirimler := subs, alinti := alinti }

def m495 := mkTmk "495" [("1", .yururlukte)] "Mirasbırakanın birinci derece mirasçıları, onun altsoyudur."
def m496 := mkTmk "496" [("1", .yururlukte)] "Altsoyu bulunmayan mirasbırakanın mirasçıları, ana ve babasıdır."
def m497 := mkTmk "497" [("1", .yururlukte)] "Altsoyu, ana ve babası ve onların altsoyu bulunmayan mirasbırakanın mirasçıları, büyük ana ve büyük babalarıdır."
def m499 := mkTmk "499" [("1", .yururlukte)] "Sağ kalan eş, birlikte bulunduğu zümreye göre mirasbırakana aşağıdaki oranlarda mirasçı olur."
def m505 := mkTmk "505" [("1", .yururlukte)] "Mirasçı olarak altsoyu, ana ve babası veya eşi bulunan mirasbırakan, mirasının saklı paylar dışında kalan kısmında ölüme bağlı tasarrufta bulunabilir."
def m506 := mkTmk "506" [("1", .yururlukte)] "Saklı pay aşağıdaki oranlardan ibarettir: Altsoy için yasal miras payının yarısı, ana ve babadan her biri için yasal miras payının dörtte biri, sağ kalan eş için birinci ve ikinci zümreyle birlikte mirasçı olması halinde yasal miras payının tamamı, diğer hallerde dörtte üçü."

def tmkMirasRefs : List Atif :=
  [ { kaynak := { madde := m499, yol := "1", idx := some 0 }
      hedef  := { madde := m495, yol := "1", idx := some 0 }
      alinti := "m.499 sağ kalan eşin birinci zümre ile miras payı m.495 altsoya bağlıdır." }
  , { kaynak := { madde := m506, yol := "1", idx := some 0 }
      hedef  := { madde := m505, yol := "1", idx := some 0 }
      alinti := "m.506 saklı pay oranları m.505 tasarruf özgürlüğünün sınırını belirler." }
  , { kaynak := { madde := m506, yol := "1", idx := some 0 }
      hedef  := { madde := m499, yol := "1", idx := some 0 }
      alinti := "m.506 sağ kalan eş saklı payı m.499 yasal miras payına dayanır." }
  ]

theorem tmk_miras_refs_sound : tmkMirasRefs.all Atif.gecerli = true := by decide

/-! ## Legal Inheritance Shares (TMK m.499) & Sum-to-1 Conservation -/

inductive MirasZumresi where
  | birinciAltsoy
  | ikinciAnneBaba
  | ucuncuBuyuk
  | yalnizEs
  deriving DecidableEq, Repr, Inhabited

def esMirasPayi : MirasZumresi → RatTR
  | .birinciAltsoy  => ⟨1, 4, by decide⟩
  | .ikinciAnneBaba => ⟨1, 2, by decide⟩
  | .ucuncuBuyuk    => ⟨3, 4, by decide⟩
  | .yalnizEs       => ⟨1, 1, by decide⟩

def zumreMirasPayi : MirasZumresi → RatTR
  | .birinciAltsoy  => ⟨3, 4, by decide⟩
  | .ikinciAnneBaba => ⟨1, 2, by decide⟩
  | .ucuncuBuyuk    => ⟨1, 4, by decide⟩
  | .yalnizEs       => ⟨0, 1, by decide⟩

theorem miras_payi_bire_tam_korunum (z : MirasZumresi) :
    ratEquiv (RatTR.add (esMirasPayi z) (zumreMirasPayi z)) RatTR.one := by
  cases z <;> decide

theorem es_payi_zumre_arttikca_buyur :
    RatTR.lt (esMirasPayi .birinciAltsoy) (esMirasPayi .ikinciAnneBaba) ∧
    RatTR.lt (esMirasPayi .ikinciAnneBaba) (esMirasPayi .ucuncuBuyuk) ∧
    RatTR.lt (esMirasPayi .ucuncuBuyuk) (esMirasPayi .yalnizEs) := by
  decide

theorem tereke_dagitimi_tereke_asmaz (z : MirasZumresi) (tereke : Nat) :
    (esMirasPayi z).applyToNat tereke + (zumreMirasPayi z).applyToNat tereke ≤ tereke := by
  cases z <;> simp [esMirasPayi, zumreMirasPayi, RatTR.applyToNat] <;> omega

/-! ## Reserved Shares (*Saklı Pay*, TMK m.506) & Disposable Quota (*Tasarruf Nisabı*) -/

/-- Total reserved share ratio of the estate under TMK m.506:
    1st class: `1/4 + 3/8 = 5/8`; 2nd class: `1/2 + 1/8 = 5/8`;
    3rd class: `3/4 * 3/4 = 9/16`; Spouse alone: `3/4`. -/
def sakliPayOrani : MirasZumresi → RatTR
  | .birinciAltsoy  => ⟨5, 8, by decide⟩
  | .ikinciAnneBaba => ⟨5, 8, by decide⟩
  | .ucuncuBuyuk    => ⟨9, 16, by decide⟩
  | .yalnizEs       => ⟨3, 4, by decide⟩

/-- Disposable portion (`tasarruf nisabı = 1 - saklı pay`) under TMK m.505. -/
def tasarrufNisabi : MirasZumresi → RatTR
  | .birinciAltsoy  => ⟨3, 8, by decide⟩
  | .ikinciAnneBaba => ⟨3, 8, by decide⟩
  | .ucuncuBuyuk    => ⟨7, 16, by decide⟩
  | .yalnizEs       => ⟨1, 4, by decide⟩

theorem sakli_pay_ve_tasarruf_bire_esit (z : MirasZumresi) :
    ratEquiv (RatTR.add (sakliPayOrani z) (tasarrufNisabi z)) RatTR.one := by
  cases z <;> decide

theorem sakli_pay_biri_asmaz (z : MirasZumresi) :
    RatTR.le (sakliPayOrani z) RatTR.one := by
  cases z <;> decide

theorem birinci_ve_ikinci_zumre_sakli_pay_esit :
    sakliPayOrani .birinciAltsoy = sakliPayOrani .ikinciAnneBaba := by
  rfl

def tasarrufUstSiniri (tereke : Nat) (z : MirasZumresi) : Nat :=
  (tasarrufNisabi z).applyToNat tereke

/-- Reduction (*tenkis*) amount if testamentary disposition exceeds disposable quota. -/
def tenkisHesapla (tereke tasarrufTutari : Nat) (z : MirasZumresi) : Nat :=
  let sinir := tasarrufUstSiniri tereke z
  if sinir < tasarrufTutari then tasarrufTutari - sinir else 0

theorem tenkis_sinir_icinde_sifir (tereke tasarrufTutari : Nat) (z : MirasZumresi)
    (h : tasarrufTutari ≤ tasarrufUstSiniri tereke z) :
    tenkisHesapla tereke tasarrufTutari z = 0 := by
  have hnot : ¬ (tasarrufUstSiniri tereke z < tasarrufTutari) := Nat.not_lt.2 h
  simp [tenkisHesapla, hnot]

theorem tenkis_tasarrufu_asmaz (tereke tasarrufTutari : Nat) (z : MirasZumresi) :
    tenkisHesapla tereke tasarrufTutari z ≤ tasarrufTutari := by
  unfold tenkisHesapla
  dsimp only
  split <;> omega

theorem tenkis_sonrasi_sinir_icinde (tereke tasarrufTutari : Nat) (z : MirasZumresi) :
    tasarrufTutari - tenkisHesapla tereke tasarrufTutari z ≤ tasarrufUstSiniri tereke z := by
  unfold tenkisHesapla
  dsimp only
  split <;> omega

theorem tereke_korunumu_sakli_ve_tasarruf (z : MirasZumresi) (tereke : Nat) :
    (sakliPayOrani z).applyToNat tereke + (tasarrufNisabi z).applyToNat tereke ≤ tereke := by
  cases z <;> simp [sakliPayOrani, tasarrufNisabi, RatTR.applyToNat] <;> omega

end TrLaw.Acts.TMK4721Miras