import TrLaw.Logic.Measure
import TrLaw.Logic.Grid
import TrLaw.Logic.DeonticTR
import TrLaw.Struct.Basic

/-!
# TrLaw.Acts.VUK213KDV3065: Tax Procedure Law (VUK 213) & VAT Law (KDV 3065)

Copyright 2026 ITouch Systems (Cukurova University Technopark).
Licensed under the Apache License, Version 2.0.

Formalizes:
1. O(1) cross-references across VUK 213 (`m.114`, `m.253`, `m.344`, `m.359`) and KDV 3065 (`m.1`, `m.28`).
2. VUK m.114 5-year tax assessment prescription (`NLaw` consistency & completeness) and
   VUK m.253 (5-year) vs TTK m.82 (10-year) retention subsumption.
3. VUK m.344 tax loss penalty multipliers (`1/2`, `1/1`, `3/1`).
4. KDV 3065 m.28 exact rational VAT rates (`1%`, `10%`, `20%`) with monotonicity and
   gross-amount conservation theorems (zero `Float`).
-/

namespace TrLaw.Acts.VUK213KDV3065

open TrLaw.Logic
open TrLaw.Struct

private def mkVuk (id : String) (subs : List (String × Durum)) (alinti : String := "") : Madde :=
  { kanunNo := "213", id := id, durum := .yururlukte, altBirimler := subs, alinti := alinti }

private def mkKdv (id : String) (subs : List (String × Durum)) (alinti : String := "") : Madde :=
  { kanunNo := "3065", id := id, durum := .yururlukte, altBirimler := subs, alinti := alinti }

def vuk114 := mkVuk "114" [("1", .yururlukte)] "Vergi alacağının doğduğu takvim yılını takip eden yılın başından başlayarak beş yıl içinde tarh ve mükellefe tebliğ edilmeyen vergiler zamanaşımına uğrar."
def vuk253 := mkVuk "253" [("1", .yururlukte)] "Bu Kanuna göre defter tutmak mecburiyetinde olanlar, tuttukları defterlerle vesikaları ilgili bulundukları yılı takip eden takvim yılından başlayarak beş yıl süre ile muhafaza etmeye mecburdurlar."
def vuk344 := mkVuk "344" [("1", .yururlukte), ("2", .yururlukte), ("3", .yururlukte)] "Vergi ziyaı cezası ziyaa uğratılan verginin bir katı, kaçakçılıkta üç katıdır."
def vuk359 := mkVuk "359" [("1", .yururlukte)] "Kaçakçılık suçları ve cezaları."
def kdv1   := mkKdv "1"   [("1", .yururlukte)] "Türkiye'de yapılan teslim ve hizmetler KDV'ye tabidir."
def kdv28  := mkKdv "28"  [("1", .yururlukte)] "Katma değer vergisi oranı vergiye tabi her bir işlem için %10'dur; Cumhurbaşkanı bu oranı dört katına kadar artırmaya, %1'e kadar indirmeye yetkilidir."

def vergiRefs : List Atif :=
  [ { kaynak := { madde := vuk344, yol := "2", idx := some 1 }
      hedef  := { madde := vuk359, yol := "1", idx := some 0 }
      alinti := "VUK m.344/2 üç kat vergi ziyaı cezası, m.359 kaçakçılık fiillerine atıf yapar." }
  , { kaynak := { madde := kdv28,  yol := "1", idx := some 0 }
      hedef  := { madde := kdv1,   yol := "1", idx := some 0 }
      alinti := "KDV m.28 oranları m.1 verginin konusunu oluşturan işlemlere uygulanır." }
  ]

theorem vergi_refs_sound : vergiRefs.all Atif.gecerli = true := by decide

/-! ## VUK m.114 Assessment Prescription & m.253 vs TTK m.82 Retention -/

def differStr (a b : String) : Bool := a != b

def vuk114Grid : NLaw String where
  rules :=
    [ ⟨"VUK m.114: < 5 yıl tarh zamanaşımı içi", .under 5, "tarh_edilebilir"⟩
    , ⟨"VUK m.114: >= 5 yıl tarh zamanaşımı dolmuş", .atLeast 5, "tarh_zamanasimi"⟩
    ]
  clash := differStr

theorem vuk_m114_5_yil_tutarli : vuk114Grid.toDLaw.toLaw.Consistent := by
  apply vuk114Grid.consistent_iff.2
  have h : (vuk114Grid.toDLaw.contradictions vuk114Grid.points).isEmpty = true := by decide
  exact List.isEmpty_iff.mp h

theorem vuk_m114_5_yil_tam :
    vuk114Grid.toDLaw.toLaw.Complete (fun _ => Cond.always.eval 0 = true) := by
  have hc := (vuk114Grid.complete_iff .always).2 (by decide)
  intro x _
  exact hc x rfl

/-- Any retention duration satisfying TTK m.82 (10 years) automatically satisfies VUK m.253 (5 years). -/
theorem ttk_saklama_vuk_saklamayi_kapsar (yil : Nat) (h : 10 ≤ yil) : 5 ≤ yil := by
  omega

/-! ## VUK m.344 Tax Loss Penalty Multipliers -/

def cezaGecBeyan_1_2   : RatTR := ⟨1, 2, by decide⟩
def cezaStandart_1_1   : RatTR := ⟨1, 1, by decide⟩
def cezaKacakcilik_3_1 : RatTR := ⟨3, 1, by decide⟩

theorem vergi_ziyai_sirasi :
    RatTR.lt cezaGecBeyan_1_2 cezaStandart_1_1 ∧ RatTR.lt cezaStandart_1_1 cezaKacakcilik_3_1 := by
  decide

theorem kacakcilik_standart_uc_kati (vergi : Nat) :
    cezaKacakcilik_3_1.applyToNat vergi = 3 * cezaStandart_1_1.applyToNat vergi := by
  unfold RatTR.applyToNat cezaKacakcilik_3_1 cezaStandart_1_1
  simp only [Nat.div_one, Nat.mul_one]
  omega

theorem gec_beyan_standarttan_az (vergi : Nat) (hv : 0 < vergi) :
    cezaGecBeyan_1_2.applyToNat vergi < cezaStandart_1_1.applyToNat vergi := by
  unfold cezaStandart_1_1 RatTR.applyToNat
  simp only [Nat.mul_one, Nat.div_one]
  exact RatTR.penalty_reduction_lt_base cezaGecBeyan_1_2 (by decide) vergi hv

/-! ## KDV 3065 m.28 Exact Rational VAT Brackets (`1%`, `10%`, `20%`) -/

def kdvIndirimli1  : RatTR := ⟨1,  100, by decide⟩
def kdvIndirimli10 : RatTR := ⟨10, 100, by decide⟩
def kdvGenel20     : RatTR := ⟨20, 100, by decide⟩

def kdvHesapla (matrah : Nat) (oran : RatTR) : Nat :=
  oran.applyToNat matrah

def brutTutar (matrah : Nat) (oran : RatTR) : Nat :=
  matrah + kdvHesapla matrah oran

theorem kdv_oran_sirasi :
    RatTR.lt kdvIndirimli1 kdvIndirimli10 ∧ RatTR.lt kdvIndirimli10 kdvGenel20 := by
  decide

theorem kdv_monoton_matrah (m1 m2 : Nat) (hm : m1 ≤ m2) (oran : RatTR) :
    kdvHesapla m1 oran ≤ kdvHesapla m2 oran := by
  unfold kdvHesapla RatTR.applyToNat
  exact Nat.div_le_div_right (Nat.mul_le_mul_right oran.num hm)

theorem kdv_1_le_10 (matrah : Nat) :
    kdvHesapla matrah kdvIndirimli1 ≤ kdvHesapla matrah kdvIndirimli10 := by
  unfold kdvHesapla RatTR.applyToNat kdvIndirimli1 kdvIndirimli10
  simp only
  exact Nat.div_le_div_right (by omega)

theorem kdv_10_le_20 (matrah : Nat) :
    kdvHesapla matrah kdvIndirimli10 ≤ kdvHesapla matrah kdvGenel20 := by
  unfold kdvHesapla RatTR.applyToNat kdvIndirimli10 kdvGenel20
  simp only
  exact Nat.div_le_div_right (by omega)

theorem kdv_brut_ge_matrah (matrah : Nat) (oran : RatTR) :
    matrah ≤ brutTutar matrah oran := by
  unfold brutTutar
  exact Nat.le_add_right _ _

theorem kdv_sifir_matrah_sifir (oran : RatTR) :
    kdvHesapla 0 oran = 0 := by
  unfold kdvHesapla RatTR.applyToNat
  simp

theorem kdv_brut_korunum (matrah : Nat) (oran : RatTR) :
    brutTutar matrah oran - matrah = kdvHesapla matrah oran := by
  unfold brutTutar
  omega

end TrLaw.Acts.VUK213KDV3065