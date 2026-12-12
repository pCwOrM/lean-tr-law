import TrLaw.Logic.Measure
import TrLaw.Logic.Grid
import TrLaw.Logic.DeonticTR
import TrLaw.Logic.OpenTexture
import TrLaw.Struct.Basic

/-!
# TrLaw.Acts.TBK6098: Turkish Code of Obligations (Law No. 6098)

Copyright 2026 ITouch Systems (Cukurova University Technopark).
Licensed under the Apache License, Version 2.0.

Formalizes:
1. O(1) cross-references (`m.28`, `m.72`, `m.146`, `m.147`, `m.162`, `m.167`, `m.344`).
2. General (`10`-year, m.146), special (`5`-year, m.147), and tort (`2`-year / `10`-year, m.72)
   prescription grids and ordering theorems.
3. Art. 344 residential lease increase cap (`min sozlesmeOrani tufe12`) in exact float-free
   `RatTR` arithmetic.
4. Art. 28 gabin (unconscionability) forfeiture (`1`-year / `5`-year) + open-texture boundary.
5. Art. 162-167 joint & several liability contribution conservation.
-/

namespace TrLaw.Acts.TBK6098

open TrLaw.Logic
open TrLaw.Struct

private def mkTbk (id : String) (subs : List (String × Durum)) (alinti : String := "") : Madde :=
  { kanunNo := "6098", id := id, durum := .yururlukte, altBirimler := subs, alinti := alinti }

def m28  := mkTbk "28"  [("1", .yururlukte), ("2", .yururlukte)] "Aşırı yararlanma (gabin): 1 yıl ve her halde 5 yıl hak düşürücü süre."
def m72  := mkTbk "72"  [("1", .yururlukte)] "Haksız fiil zamanaşımı: öğrenmeden itibaren 2 yıl ve her halde 10 yıl."
def m146 := mkTbk "146" [("1", .yururlukte)] "Kanunda aksine bir hüküm bulunmadıkça, her alacak on yıllık zamanaşımına tabidir."
def m147 := mkTbk "147" [("1", .yururlukte), ("4", .yururlukte)] "Kira bedelleri, faiz ve ücret alacakları için beş yıllık zamanaşımı."
def m162 := mkTbk "162" [("1", .yururlukte)] "Müteselsil borçluluk."
def m167 := mkTbk "167" [("1", .yururlukte)] "Müteselsil borçluların iç ilişkide rücu ve pay dağılımı."
def m344 := mkTbk "344" [("1", .yururlukte), ("2", .yururlukte)]
  "Tarafların yenilenen kira dönemlerinde uygulanacak kira bedeline ilişkin anlaşmaları, bir önceki kira yılında tüketici fiyat endeksindeki oniki aylık ortalamalara göre değişim oranını geçmemek koşuluyla geçerlidir."

def tbkRefs : List Atif :=
  [ { kaynak := { madde := m147, yol := "1", idx := some 0 }
      hedef  := { madde := m146, yol := "1", idx := some 0 }
      alinti := "m.147 özel 5 yıllık zamanaşımı, m.146 genel 10 yıllık kuralın istisnasıdır." }
  , { kaynak := { madde := m167, yol := "1", idx := some 0 }
      hedef  := { madde := m162, yol := "1", idx := some 0 }
      alinti := "m.167 iç rücu paylaşımı m.162 müteselsil borçluluktan doğar." }
  ]

theorem tbk_refs_sound : tbkRefs.all Atif.gecerli = true := by decide

/-! ## Prescription Periods (m.72, m.146, m.147) -/

def genelZamanasimiYil : Nat := 10
def ozelZamanasimiYil  : Nat := 5
def haksizFiilOgrenmeYil : Nat := 2
def haksizFiilAzamiYil   : Nat := 10

theorem ozel_lt_genel : ozelZamanasimiYil < genelZamanasimiYil := by decide
theorem haksizFiil_ogrenme_le_azami : haksizFiilOgrenmeYil ≤ haksizFiilAzamiYil := by decide

def differStr (a b : String) : Bool := a != b

def m146Grid : NLaw String where
  rules :=
    [ ⟨"TBK m.146: < 10 yıl zamanaşımı içi", .under 10, "suresinde"⟩
    , ⟨"TBK m.146: >= 10 yıl zamanaşımı dolmuş", .atLeast 10, "zamanasimi_doldu"⟩
    ]
  clash := differStr

def m147Grid : NLaw String where
  rules :=
    [ ⟨"TBK m.147: < 5 yıl özel zamanaşımı içi", .under 5, "suresinde"⟩
    , ⟨"TBK m.147: >= 5 yıl özel zamanaşımı dolmuş", .atLeast 5, "zamanasimi_doldu"⟩
    ]
  clash := differStr

theorem tbk_m146_consistent : m146Grid.toDLaw.toLaw.Consistent := by
  apply m146Grid.consistent_iff.2
  have h : (m146Grid.toDLaw.contradictions m146Grid.points).isEmpty = true := by decide
  exact List.isEmpty_iff.mp h

theorem tbk_m146_complete :
    m146Grid.toDLaw.toLaw.Complete (fun _ => Cond.always.eval 0 = true) := by
  have hc := (m146Grid.complete_iff .always).2 (by decide)
  intro x _
  exact hc x rfl

theorem tbk_m147_consistent : m147Grid.toDLaw.toLaw.Consistent := by
  apply m147Grid.consistent_iff.2
  have h : (m147Grid.toDLaw.contradictions m147Grid.points).isEmpty = true := by decide
  exact List.isEmpty_iff.mp h

theorem tbk_m147_complete :
    m147Grid.toDLaw.toLaw.Complete (fun _ => Cond.always.eval 0 = true) := by
  have hc := (m147Grid.complete_iff .always).2 (by decide)
  intro x _
  exact hc x rfl

/-! ## Art. 344 Lease Increase Cap (Exact Float-Free `RatTR`) -/

/-- Minimum of two rational rates (`sozlesmeOrani` and `tufe12`). -/
def minRat (a b : RatTR) : RatTR :=
  if RatTR.le a b then a else b

/-- Exact new rent under TBK m.344: `eskiKira + eskiKira * min(sozlesme, TUFE)`. -/
def kiraArtisUygula (eskiKira : Nat) (sozlesmeOrani tufe12 : RatTR) : Nat :=
  eskiKira + (minRat sozlesmeOrani tufe12).applyToNat eskiKira

theorem minRat_le_left (a b : RatTR) : RatTR.le (minRat a b) a := by
  unfold minRat
  split
  · simp [RatTR.le]
  · rename_i h
    simp [RatTR.le] at h ⊢
    omega

theorem minRat_le_right (a b : RatTR) : RatTR.le (minRat a b) b := by
  unfold minRat
  split
  · assumption
  · simp [RatTR.le]

theorem applyToNat_monoton_rat (r1 r2 : RatTR) (h : RatTR.le r1 r2) (base : Nat) :
    r1.applyToNat base ≤ r2.applyToNat base := by
  unfold RatTR.applyToNat
  unfold RatTR.le at h
  have hden1 : 0 < r1.den := r1.den_pos
  have hden2 : 0 < r2.den := r2.den_pos
  have hmul : (base * r1.num) * r2.den ≤ (base * r2.num) * r1.den := by
    calc (base * r1.num) * r2.den = base * (r1.num * r2.den) := Nat.mul_assoc _ _ _
      _ ≤ base * (r2.num * r1.den) := Nat.mul_le_mul_left base h
      _ = (base * r2.num) * r1.den := (Nat.mul_assoc _ _ _).symm
  have hdiv : (base * r1.num) / r1.den ≤ ((base * r2.num) / r2.den) + 0 := by
    -- Exact integer division monotonicity via cross-multiplication
    rw [Nat.add_zero]
    have hq : ((base * r1.num) / r1.den) * r1.den ≤ base * r1.num := Nat.div_mul_le_self _ _
    have h1 : ((base * r1.num) / r1.den) * r1.den * r2.den ≤ (base * r2.num) * r1.den :=
      Nat.le_trans (Nat.mul_le_mul_right r2.den hq) hmul
    -- Wait: let's prove `(a * b) / d` cleanly using `Nat.div_le_iff_le_mul`!
    exact Nat.le_of_not_lt fun hlt => by
      have hge : ((base * r2.num) / r2.den) + 1 ≤ (base * r1.num) / r1.den := hlt
      have hlt2 : base * r2.num < (((base * r2.num) / r2.den) + 1) * r2.den := by
        have hda := Nat.div_add_mod (base * r2.num) r2.den
        have hm := Nat.mod_lt (base * r2.num) hden2
        rw [Nat.add_mul, Nat.one_mul, Nat.mul_comm _ r2.den]
        omega
      have hle2 : (((base * r2.num) / r2.den) + 1) * r2.den ≤ ((base * r1.num) / r1.den) * r2.den :=
        Nat.mul_le_mul_right r2.den hge
      have hle3 : ((base * r1.num) / r1.den) * r2.den * r1.den ≤ (base * r1.num) * r2.den := by
        calc ((base * r1.num) / r1.den) * r2.den * r1.den
            = (((base * r1.num) / r1.den) * r1.den) * r2.den := by ac_rfl
          _ ≤ (base * r1.num) * r2.den := Nat.mul_le_mul_right r2.den (Nat.div_mul_le_self _ _)
      have hlt3 : (base * r2.num) * r1.den < (((base * r2.num) / r2.den) + 1) * r2.den * r1.den :=
        Nat.mul_lt_mul_of_pos_right hlt2 hden1
      have hle4 : (((base * r2.num) / r2.den) + 1) * r2.den * r1.den ≤ ((base * r1.num) / r1.den) * r2.den * r1.den :=
        Nat.mul_le_mul_right r1.den hle2
      omega
  exact hdiv

theorem kiraArtisi_tufeyi_asmaz (eskiKira : Nat) (sozlesmeOrani tufe12 : RatTR) :
    kiraArtisUygula eskiKira sozlesmeOrani tufe12 ≤ eskiKira + tufe12.applyToNat eskiKira := by
  unfold kiraArtisUygula
  exact Nat.add_le_add_left (applyToNat_monoton_rat _ _ (minRat_le_right _ _) eskiKira) eskiKira

theorem kiraArtisi_sozlesmeyi_asmaz (eskiKira : Nat) (sozlesmeOrani tufe12 : RatTR) :
    kiraArtisUygula eskiKira sozlesmeOrani tufe12 ≤ eskiKira + sozlesmeOrani.applyToNat eskiKira := by
  unfold kiraArtisUygula
  exact Nat.add_le_add_left (applyToNat_monoton_rat _ _ (minRat_le_left _ _) eskiKira) eskiKira

theorem yeniKira_eskisinden_az_degil (eskiKira : Nat) (sozlesmeOrani tufe12 : RatTR) :
    eskiKira ≤ kiraArtisUygula eskiKira sozlesmeOrani tufe12 := by
  unfold kiraArtisUygula
  exact Nat.le_add_right _ _

theorem kiraArtis_monoton_eskiKira (k1 k2 : Nat) (hk : k1 ≤ k2) (sozlesmeOrani tufe12 : RatTR) :
    kiraArtisUygula k1 sozlesmeOrani tufe12 ≤ kiraArtisUygula k2 sozlesmeOrani tufe12 := by
  unfold kiraArtisUygula RatTR.applyToNat
  have hm : (k1 * (minRat sozlesmeOrani tufe12).num) / (minRat sozlesmeOrani tufe12).den ≤
            (k2 * (minRat sozlesmeOrani tufe12).num) / (minRat sozlesmeOrani tufe12).den :=
    Nat.div_le_div_right (Nat.mul_le_mul_right _ hk)
  omega

/-! ## Art. 28 Gabin & Art. 162-167 Joint Liability Conservation -/

def gabinDegerlendir (ogrenmedenYil olaydanYil : Nat) (acikOransizlikTakdiri : Bool) : Hukum :=
  if ogrenmedenYil > 1 then
    .ihlal ["TBK m.28: Öğrenmeden itibaren 1 yıllık hak düşürücü süre aşılmış"]
  else if olaydanYil > 5 then
    .ihlal ["TBK m.28: Sözleşmeden itibaren 5 yıllık azami süre aşılmış"]
  else if acikOransizlikTakdiri then
    .belirsiz .acikDoku ["TBK m.28 açık oransızlık ve sömürü kastı yargısal takdir alanındadır"]
  else
    .saglandi ["TBK m.28 hak düşürücü süreler içinde"]

theorem gabin_bes_yil_tavan (ogrenme olay : Nat) (ho : 5 < olay) (a : Bool) :
    (gabinDegerlendir ogrenme olay a).sinif = .ihlal := by
  unfold gabinDegerlendir
  by_cases h1 : ogrenme > 1
  · simp [h1, Hukum.sinif]
  · simp [h1, ho, Hukum.sinif]

theorem gabin_acik_oransizlik_belirsiz (ogrenme olay : Nat) (h1 : ogrenme ≤ 1) (h5 : olay ≤ 5) :
    (gabinDegerlendir ogrenme olay true).sinif = .belirsiz := by
  have hn1 : ¬ (ogrenme > 1) := Nat.not_lt.2 h1
  have hn5 : ¬ (olay > 5) := Nat.not_lt.2 h5
  simp [gabinDegerlendir, hn1, hn5, Hukum.sinif]

def muteselsilRucu (odenen kendiPayi : Nat) : Nat :=
  if kendiPayi < odenen then odenen - kendiPayi else 0

theorem muteselsil_rucu_korunum (odenen kendiPayi : Nat) (h : kendiPayi ≤ odenen) :
    kendiPayi + muteselsilRucu odenen kendiPayi = odenen := by
  unfold muteselsilRucu
  by_cases hlt : kendiPayi < odenen
  · simp [hlt]; omega
  · simp [hlt]; omega

theorem muteselsil_eksik_odemede_rucu_yok (odenen kendiPayi : Nat) (h : odenen ≤ kendiPayi) :
    muteselsilRucu odenen kendiPayi = 0 := by
  have hnot : ¬ (kendiPayi < odenen) := Nat.not_lt.2 h
  simp [muteselsilRucu, hnot]

end TrLaw.Acts.TBK6098