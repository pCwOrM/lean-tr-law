import TrLaw.Logic.Measure
import TrLaw.Logic.Grid
import TrLaw.Logic.DeonticTR
import TrLaw.Logic.OpenTexture
import TrLaw.Struct.Basic

/-!
# TrLaw.Acts.TTK6102: Turkish Commercial Code (Law No. 6102) — Corporate & Maritime Book 5

Copyright 2026 ITouch Systems (Cukurova University Technopark).
Licensed under the Apache License, Version 2.0.

Formalizes:
1. O(1) cross-references (`m.82`, `m.418`, `m.421`, `m.1186`, `m.1188`, `m.1286`).
2. Joint-stock company (A.Ş.) general assembly quorums (`1/4`, `1/3`, `1/2`, `3/4`, `1/1`)
   in exact float-free `RatTR` arithmetic with monotonicity theorems.
3. Art. 82 commercial book retention (`10`-year `NLaw` grid).
4. Book 5 Maritime Commerce (Deniz Ticareti): Art. 1186 carrier liability ceiling
   (`max (koli * 66667) (kg * 200)` in centi-SDR integer units), Art. 1188 1-year cargo
   prescription, and Art. 1286 collision (*çatma*) open-texture boundary.
-/

namespace TrLaw.Acts.TTK6102

open TrLaw.Logic
open TrLaw.Struct

private def mkTtk (id : String) (subs : List (String × Durum)) (alinti : String := "") : Madde :=
  { kanunNo := "6102", id := id, durum := .yururlukte, altBirimler := subs, alinti := alinti }

def m82   := mkTtk "82"   [("5", .yururlukte)] "Tacir ticari defterleri ve belgeleri on yıl süreyle saklamakla yükümlüdür."
def m418  := mkTtk "418"  [("1", .yururlukte), ("2", .yururlukte)] "Anonim şirket genel kurulu sermayenin en az dörtte birini karşılayan payların sahiplerinin varlığıyla toplanır."
def m421  := mkTtk "421"  [("1", .yururlukte), ("2", .yururlukte), ("3", .yururlukte)] "Esas sözleşme değişikliği toplantı nisabı sermayenin yarısı, ikinci toplantıda üçte biridir."
def m1186 := mkTtk "1186" [("1", .yururlukte)] "Taşıyanın zıya ve hasar sorumluluğu koli veya ünite başına 666,67 SDR veya brüt kilogram başına 2 SDR ile sınırlıdır."
def m1188 := mkTtk "1188" [("1", .yururlukte)] "Deniz taşımasında zıya ve hasar tazminat istemleri bir yıl içinde zamanaşımına uğrar."
def m1286 := mkTtk "1286" [("1", .yururlukte)] "Müşterek kusurlu çatmada donatanların sorumluluğu kusurlarının ağırlığı oranındadır."

def ttkRefs : List Atif :=
  [ { kaynak := { madde := m421,  yol := "1", idx := some 0 }
      hedef  := { madde := m418,  yol := "1", idx := some 0 }
      alinti := "m.421 ağırlaştırılmış nisaplar, m.418 olağan genel kurul nisabının özel halidir." }
  , { kaynak := { madde := m1188, yol := "1", idx := some 0 }
      hedef  := { madde := m1186, yol := "1", idx := some 0 }
      alinti := "m.1188 bir yıllık deniz taşıma zamanaşımı, m.1186 taşıyan sorumluluğuna uygulanır." }
  ]

theorem ttk_refs_sound : ttkRefs.all Atif.gecerli = true := by decide

/-! ## A.Ş. General Assembly Quorums (m.418, m.421) -/

def nisapIlk_1_4          : RatTR := ⟨1, 4, by decide⟩
def nisapEsasIkinci_1_3   : RatTR := ⟨1, 3, by decide⟩
def nisapEsasIlk_1_2      : RatTR := ⟨1, 2, by decide⟩
def nisapAgir_3_4         : RatTR := ⟨3, 4, by decide⟩
def nisapOybirligi_1_1    : RatTR := ⟨1, 1, by decide⟩

theorem ttk_nisap_sirasi :
    RatTR.lt nisapIlk_1_4 nisapEsasIkinci_1_3 ∧
    RatTR.lt nisapEsasIkinci_1_3 nisapEsasIlk_1_2 ∧
    RatTR.lt nisapEsasIlk_1_2 nisapAgir_3_4 ∧
    RatTR.lt nisapAgir_3_4 nisapOybirligi_1_1 := by
  decide

def nisapSaglandiMi (katilan sermaye : Nat) (oran : RatTR) : Bool :=
  0 < sermaye && decide (oran.applyToNat sermaye ≤ katilan)

theorem nisap_monoton_katilim (k1 k2 sermaye : Nat) (hk : k1 ≤ k2) (oran : RatTR) :
    nisapSaglandiMi k1 sermaye oran = true → nisapSaglandiMi k2 sermaye oran = true := by
  intro h
  simp only [nisapSaglandiMi, Bool.and_eq_true, decide_eq_true_eq] at h ⊢
  exact ⟨h.1, Nat.le_trans h.2 hk⟩

theorem tam_katilim_her_nisabi_saglar (sermaye : Nat) (hs : 0 < sermaye) (oran : RatTR) (hor : oran.num ≤ oran.den) :
    nisapSaglandiMi sermaye sermaye oran = true := by
  simp only [nisapSaglandiMi, Bool.and_eq_true, decide_eq_true_eq]
  exact ⟨hs, RatTR.apply_le_base_of_le_one oran hor sermaye⟩

/-! ## Art. 82 Commercial Book Retention (10 Years) -/

def differStr (a b : String) : Bool := a != b

def saklamaGrid : NLaw String where
  rules :=
    [ ⟨"TTK m.82/5: < 10 yıl saklama zorunlu", .under 10, "saklama_zorunlu"⟩
    , ⟨"TTK m.82/5: >= 10 yıl saklama süresi doldu", .atLeast 10, "saklama_suresi_doldu"⟩
    ]
  clash := differStr

theorem ttk_m82_10_yil_tutarli : saklamaGrid.toDLaw.toLaw.Consistent := by
  apply saklamaGrid.consistent_iff.2
  have h : (saklamaGrid.toDLaw.contradictions saklamaGrid.points).isEmpty = true := by decide
  exact List.isEmpty_iff.mp h

theorem ttk_m82_10_yil_tam :
    saklamaGrid.toDLaw.toLaw.Complete (fun _ => Cond.always.eval 0 = true) := by
  have hc := (saklamaGrid.complete_iff .always).2 (by decide)
  intro x _
  exact hc x rfl

/-! ## Book 5 Maritime Commerce (m.1186 Carrier SDR Ceiling, m.1188, m.1286) -/

/-- Exact centi-SDR (1/100 SDR) carrier liability cap under TTK m.1186:
    `max (koli * 66667) (kg * 200)` (zero floating-point). -/
def denizTasiyiciTavanCentiSDR (koli kg : Nat) : Nat :=
  max (koli * 66667) (kg * 200)

def denizSorumlulukHesapla (zararCentiSDR koli kg : Nat) : Nat :=
  min zararCentiSDR (denizTasiyiciTavanCentiSDR koli kg)

theorem tasiyici_tavan_koli_alt_sinir (koli kg : Nat) :
    koli * 66667 ≤ denizTasiyiciTavanCentiSDR koli kg := by
  unfold denizTasiyiciTavanCentiSDR
  exact Nat.le_max_left _ _

theorem tasiyici_tavan_kg_alt_sinir (koli kg : Nat) :
    kg * 200 ≤ denizTasiyiciTavanCentiSDR koli kg := by
  unfold denizTasiyiciTavanCentiSDR
  exact Nat.le_max_right _ _

theorem tasiyici_tavan_monoton_koli (k1 k2 kg : Nat) (hk : k1 ≤ k2) :
    denizTasiyiciTavanCentiSDR k1 kg ≤ denizTasiyiciTavanCentiSDR k2 kg := by
  unfold denizTasiyiciTavanCentiSDR
  have hm : k1 * 66667 ≤ k2 * 66667 := Nat.mul_le_mul_right 66667 hk
  omega

theorem tasiyici_tavan_monoton_kg (koli g1 g2 : Nat) (hg : g1 ≤ g2) :
    denizTasiyiciTavanCentiSDR koli g1 ≤ denizTasiyiciTavanCentiSDR koli g2 := by
  unfold denizTasiyiciTavanCentiSDR
  have hm : g1 * 200 ≤ g2 * 200 := Nat.mul_le_mul_right 200 hg
  omega

theorem tasiyici_sorumluluk_tavan_asmaz (zarar koli kg : Nat) :
    denizSorumlulukHesapla zarar koli kg ≤ denizTasiyiciTavanCentiSDR koli kg := by
  unfold denizSorumlulukHesapla
  exact Nat.min_le_right _ _

theorem tasiyici_sorumluluk_zarari_asmaz (zarar koli kg : Nat) :
    denizSorumlulukHesapla zarar koli kg ≤ zarar := by
  unfold denizSorumlulukHesapla
  exact Nat.min_le_left _ _

def denizZamanasimiYil : Nat := 1

theorem deniz_zamanasimi_1_yil_lt_tbk_10_yil : denizZamanasimiYil < 10 := by decide

def m1188Grid : NLaw String where
  rules :=
    [ ⟨"TTK m.1188: < 1 yıl deniz yük istemi süresi içi", .under 1, "suresinde"⟩
    , ⟨"TTK m.1188: >= 1 yıl deniz yük zamanaşımı dolmuş", .atLeast 1, "zamanasimi_doldu"⟩
    ]
  clash := differStr

theorem ttk_m1188_consistent : m1188Grid.toDLaw.toLaw.Consistent := by
  apply m1188Grid.consistent_iff.2
  have h : (m1188Grid.toDLaw.contradictions m1188Grid.points).isEmpty = true := by decide
  exact List.isEmpty_iff.mp h

theorem ttk_m1188_complete :
    m1188Grid.toDLaw.toLaw.Complete (fun _ => Cond.always.eval 0 = true) := by
  have hc := (m1188Grid.complete_iff .always).2 (by decide)
  intro x _
  exact hc x rfl

/-- Art. 1286 maritime collision (*çatma*) fault apportionment is L4 open texture when disputed. -/
def catmaDegerlendir (gecenYil : Nat) (kusurOraniTartismali : Bool) : Hukum :=
  if gecenYil ≥ 2 then
    .ihlal ["TTK m.1296: Çatmadan doğan istemler 2 yılda zamanaşımına uğrar"]
  else if kusurOraniTartismali then
    .belirsiz .acikDoku ["TTK m.1286 seyir kusuru oranı teknik bilirkişi ve yargı takdirindedir"]
  else
    .saglandi ["TTK m.1286/1296 süre ve kusur şartları açık"]

theorem catma_kusur_orani_acik_doku (yil : Nat) (hy : yil < 2) :
    (catmaDegerlendir yil true).sinif = .belirsiz := by
  have hn : ¬ (yil ≥ 2) := Nat.not_le.2 hy
  simp [catmaDegerlendir, hn, Hukum.sinif]

theorem catma_iki_yil_zamanasimi_ihlal (yil : Nat) (hy : 2 ≤ yil) (k : Bool) :
    (catmaDegerlendir yil k).sinif = .ihlal := by
  simp [catmaDegerlendir, hy, Hukum.sinif]

end TrLaw.Acts.TTK6102