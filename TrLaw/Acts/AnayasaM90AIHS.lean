import TrLaw.Logic.Hierarchy
import TrLaw.Logic.OpenTexture
import TrLaw.Logic.Grid
import TrLaw.Struct.Basic

/-!
# TrLaw.Acts.AnayasaM90AIHS: 1982 Constitution Art. 90/5, Art. 15, Art. 148/3 & ECHR/ICCPR Bridge

Copyright 2026 ITouch Systems (Cukurova University Technopark).
Licensed under the Apache License, Version 2.0.

Addresses the global human-rights formalization gap identified in computational law
surveys by formally bridging:
1. 1982 Constitution Art. 90/5 (human-rights treaty supremacy over conflicting domestic statutes).
2. Non-derogable core overlap across 1982 Constitution Art. 15(2), ECHR Art. 15(2), and ICCPR Art. 4(2).
3. Constitutional Court (AYM) individual application admissibility (Art. 148/3 & Law No. 6216 Art. 47/5):
   exhaustion of domestic remedies (`eksikOlgu` if unknown), 30-day statutory cutoff, and explicit
   open-texture boundary (`acikDoku`) for proportionality review (Art. 13).
4. A 16-cell (`Bool × Bool × Bool × Bool`) parametric reading space for `AY m.90/5 × ECHR Art. 10`.
-/

namespace TrLaw.Acts.AnayasaM90AIHS

open TrLaw.Logic
open TrLaw.Struct

def m15 : Madde :=
  { kanunNo := "2709", id := "15", durum := .yururlukte
    altBirimler := [("1", .yururlukte), ("2", .yururlukte)]
    alinti := "Savaş, seferberlik veya olağanüstü hallerde, milletlerarası hukuktan doğan yükümlülükler ihlal edilmemek kaydıyla, durumun gerektirdiği ölçüde temel hak ve hürriyetlerin kullanılması kısmen veya tamamen durdurulabilir." }

def m90 : Madde :=
  { kanunNo := "2709", id := "90", durum := .yururlukte
    altBirimler := [("5", .yururlukte)]
    alinti := "Usulüne göre yürürlüğe konulmuş temel hak ve özgürlüklere ilişkin milletlerarası andlaşmalarla kanunların aynı konuda farklı hükümler içermesi nedeniyle çıkabilecek uyuşmazlıklarda milletlerarası andlaşma hükümleri esas alınır." }

def m148 : Madde :=
  { kanunNo := "2709", id := "148", durum := .yururlukte
    altBirimler := [("3", .yururlukte), ("4", .yururlukte)]
    alinti := "Herkes, Anayasada güvence altına alınmış temel hak ve özgürlüklerinden, Avrupa İnsan Hakları Sözleşmesi kapsamındaki herhangi birinin kamu gücü tarafından, ihlal edildiği iddiasıyla Anayasa Mahkemesine başvurabilir. Başvuruda bulunabilmek için olağan kanun yollarının tüketilmiş olması şarttır." }

def m90AihsRefs : List Atif :=
  [ { kaynak := { madde := m148, yol := "3", idx := some 0 }
      hedef  := { madde := m90,  yol := "5", idx := some 0 }
      alinti := "AY m.148/3 bireysel başvuru kapsamı, AY m.90/5 AİHS önceliği ile birlikte okunur." }
  , { kaynak := { madde := m15,  yol := "2", idx := some 1 }
      hedef  := { madde := m90,  yol := "5", idx := some 0 }
      alinti := "AY m.15/1-2 milletlerarası hukuktan doğan yükümlülükler sınırı." }
  ]

theorem m90_aihs_refs_sound : m90AihsRefs.all Atif.gecerli = true := by decide

theorem m90_aihs_refs_expanded :
    ∀ a ∈ m90AihsRefs, a.kaynak.madde.var a.kaynak.yol = true ∧ a.hedef.madde.canliMi a.hedef.yol = true :=
  Atif.tum_saglam m90_aihs_refs_sound

/-! ## Non-Derogable Core Overlap (AY m.15/2 × ECHR m.15/2 × ICCPR m.4/2) -/

inductive TemelHak where
  | yasamHakki
  | iskenceYasagi
  | kolelikYasagi
  | sucVeCezaGeriyeYurumez
  | dusunceVicdanInanc
  | ifadeOzgurlugu
  | kisiHurriyeti
  | adilYargilanma
  | ozelHayat
  deriving DecidableEq, Repr, Inhabited

def ayM15Dokunulmaz : TemelHak → Bool
  | .yasamHakki | .iskenceYasagi | .sucVeCezaGeriyeYurumez | .dusunceVicdanInanc => true
  | _ => false

def aihsM15Dokunulmaz : TemelHak → Bool
  | .yasamHakki | .iskenceYasagi | .kolelikYasagi | .sucVeCezaGeriyeYurumez => true
  | _ => false

def iccprM4Dokunulmaz : TemelHak → Bool
  | .yasamHakki | .iskenceYasagi | .kolelikYasagi | .sucVeCezaGeriyeYurumez | .dusunceVicdanInanc => true
  | _ => false

/-- Life, prohibition of torture, and non-retroactivity are non-derogable in all three instruments. -/
def ortakMutlakCekirdek (h : TemelHak) : Bool :=
  ayM15Dokunulmaz h && aihsM15Dokunulmaz h && iccprM4Dokunulmaz h

theorem yasam_uc_belgede_dokunulmaz : ortakMutlakCekirdek .yasamHakki = true := by decide
theorem iskence_uc_belgede_dokunulmaz : ortakMutlakCekirdek .iskenceYasagi = true := by decide
theorem geriye_yurumezlik_uc_belgede_dokunulmaz : ortakMutlakCekirdek .sucVeCezaGeriyeYurumez = true := by decide

theorem ortak_cekirdek_ay_ve_aihs_korur (h : TemelHak) :
    ortakMutlakCekirdek h = true → ayM15Dokunulmaz h = true ∧ aihsM15Dokunulmaz h = true := by
  intro ho
  cases h <;> simp [ortakMutlakCekirdek, ayM15Dokunulmaz, aihsM15Dokunulmaz] at ho ⊢

theorem aihs_cekirdek_iccpr_icinde (h : TemelHak) :
    aihsM15Dokunulmaz h = true → iccprM4Dokunulmaz h = true := by
  intro ha
  cases h <;> simp [aihsM15Dokunulmaz, iccprM4Dokunulmaz] at ha ⊢

theorem ifade_ohal_sinirli_askiya_alinabilir :
    ayM15Dokunulmaz .ifadeOzgurlugu = false ∧ aihsM15Dokunulmaz .ifadeOzgurlugu = false := by
  decide

/-! ## AY m.90/5 Treaty Supremacy Over Conflicting Domestic Statutes -/

def m90CatismaLaw : Law Unit Norm where
  rules :=
    [ ⟨"AY m.90/5 Temel Hak Andlaşması (AİHS)", fun _ => True, fun _ => .may⟩
    , ⟨"İç Hukuk Kanunu", fun _ => True, fun _ => .mustNot⟩
    ]
  clash := Norm.Clash

def m90CatismaRank (r : Rule Unit Norm) : Nat :=
  if r.cite = "AY m.90/5 Temel Hak Andlaşması (AİHS)" then NormRank.ay90InsanHaklari.level
  else NormRank.kanunVeOhalCBK.level

theorem ay90_5_aihs_kanunu_yener : NormRank.overrides .ay90InsanHaklari .kanunVeOhalCBK := by decide
theorem ay90_5_anayasa_altinda : NormRank.overrides .anayasa .ay90InsanHaklari := by decide

theorem ay90_5_catisma_tutarli :
    (m90CatismaLaw.prevailing (hierarchyPrefer m90CatismaRank)).Consistent := by
  apply hierarchy_prevailing_consistent
  · exact Norm.clash_irrefl
  · intro _ r₁ h₁ r₂ h₂ _ _ hcl
    simp only [m90CatismaLaw, List.mem_cons, List.not_mem_nil, or_false] at h₁ h₂
    rcases h₁ with rfl | rfl <;> rcases h₂ with rfl | rfl
    · exact absurd (by simpa [m90CatismaLaw] using hcl) (Norm.clash_irrefl _)
    · decide
    · decide
    · exact absurd (by simpa [m90CatismaLaw] using hcl) (Norm.clash_irrefl _)

/-! ## AY m.148/3 Individual Application Admissibility & 30-Day Cutoff -/

/-- Evaluates individual application admissibility (Law No. 6216 Art. 47/5: 30-day window). -/
def m148BireyselBasvuru (icHukukTukendi : Option Bool) (gunFarki : Nat) (olcululukTakdiri : Bool) : Hukum :=
  match icHukukTukendi with
  | none => .belirsiz .eksikOlgu ["Olağan kanun yollarının tüketilip tüketilmediği belirsiz"]
  | some false => .ihlal ["AY m.148/3: Olağan kanun yolları tüketilmemiş"]
  | some true =>
    if gunFarki > 30 then
      .ihlal ["6216 s.K. m.47/5: 30 günlük bireysel başvuru süresi aşılmış"]
    else if olcululukTakdiri then
      .belirsiz .acikDoku ["AY m.13 ölçülülük denetimi yargısal takdir alanındadır"]
    else
      .saglandi ["AY m.148/3 şekli kabul edilebilirlik şartları sağlandı"]

theorem m148_eksik_olgu_ihlal_olmaz (g : Nat) (o : Bool) :
    (m148BireyselBasvuru none g o).sinif = .belirsiz := by
  simp [m148BireyselBasvuru, Hukum.sinif]

theorem m148_ic_hukuk_tukenmezse_ihlal (g : Nat) (o : Bool) :
    (m148BireyselBasvuru (some false) g o).sinif = .ihlal := by
  simp [m148BireyselBasvuru, Hukum.sinif]

theorem m148_30_gun_asimi_ihlal (g : Nat) (hg : 30 < g) (o : Bool) :
    (m148BireyselBasvuru (some true) g o).sinif = .ihlal := by
  simp [m148BireyselBasvuru, hg, Hukum.sinif]

theorem m148_olcululuk_acik_doku_korunur (g : Nat) (hg : g ≤ 30) :
    m148BireyselBasvuru (some true) g true = .belirsiz .acikDoku ["AY m.13 ölçülülük denetimi yargısal takdir alanındadır"] := by
  have hnot : ¬ (g > 30) := Nat.not_lt.2 hg
  simp [m148BireyselBasvuru, hnot]

theorem m148_suresinde_ve_acik_saglandi (g : Nat) (hg : g ≤ 30) :
    (m148BireyselBasvuru (some true) g false).sinif = .saglandi := by
  have hnot : ¬ (g > 30) := Nat.not_lt.2 hg
  simp [m148BireyselBasvuru, hnot, Hukum.sinif]

theorem m148_acik_doku_asla_ihlal_degil (g : Nat) (hg : g ≤ 30) :
    (m148BireyselBasvuru (some true) g true).sinif ≠ .ihlal := by
  rw [m148_olcululuk_acik_doku_korunur g hg]
  exact Hukum.belirsiz_asla_ihlal_degil _ _

def differStr (a b : String) : Bool := a != b

def m148SureGrid : NLaw String where
  rules :=
    [ ⟨"6216 m.47/5: <= 30 gün", .under 31, "suresinde"⟩
    , ⟨"6216 m.47/5: > 30 gün", .atLeast 31, "sure_asimi"⟩
    ]
  clash := differStr

theorem m148_sure_grid_consistent : m148SureGrid.toDLaw.toLaw.Consistent := by
  apply m148SureGrid.consistent_iff.2
  have h : (m148SureGrid.toDLaw.contradictions m148SureGrid.points).isEmpty = true := by decide
  exact List.isEmpty_iff.mp h

theorem m148_sure_grid_complete :
    m148SureGrid.toDLaw.toLaw.Complete (fun _ => Cond.always.eval 0 = true) := by
  have hc := (m148SureGrid.complete_iff .always).2 (by decide)
  intro x _
  exact hc x rfl

/-! ## 16-Cell Parametric Reading Space: AY m.90/5 × AİHS m.10 × Domestic Restriction -/

structure M90OkumaParametresi where
  andlasmaUsuluneUygun : Bool
  temelHakAlani : Bool
  kanunlaCatismaVar : Bool
  sinirlamaOlculu : Bool
  deriving DecidableEq, Repr

def tumM90Okumalari : List M90OkumaParametresi :=
  [true, false].flatMap fun a =>
  [true, false].flatMap fun b =>
  [true, false].flatMap fun c =>
  [true, false].map fun d =>
    ⟨a, b, c, d⟩

def m90OkumaDegerlendir (p : M90OkumaParametresi) : Hukum :=
  if !p.andlasmaUsuluneUygun then
    .ihlal ["AY m.90/1-5: Andlaşma usulüne göre yürürlüğe girmemiş"]
  else if !p.temelHakAlani then
    .belirsiz .acikDoku ["Temel hak ve özgürlük kapsamı yorumu gerekli"]
  else if p.kanunlaCatismaVar then
    if p.sinirlamaOlculu then
      .saglandi ["AY m.90/5 gereği AİHS hükmü esas alındı ve sınırlama ölçülü"]
    else
      .ihlal ["AY m.90/5 gereği AİHS ihlali (ölçüsüz sınırlama)"]
  else
    .saglandi ["Kanun ve AİHS uyumlu"]

theorem m90_okuma_uzayi_16_hucre : tumM90Okumalari.length = 16 := by decide

theorem m90_okuma_usul_eksik_ihlal (b c d : Bool) :
    (m90OkumaDegerlendir ⟨false, b, c, d⟩).sinif = .ihlal := by
  simp [m90OkumaDegerlendir, Hukum.sinif]

theorem m90_okuma_temel_hak_disi_belirsiz (c d : Bool) :
    (m90OkumaDegerlendir ⟨true, false, c, d⟩).sinif = .belirsiz := by
  simp [m90OkumaDegerlendir, Hukum.sinif]

theorem m90_okuma_uyumlu_daima_saglandi (d : Bool) :
    (m90OkumaDegerlendir ⟨true, true, false, d⟩).sinif = .saglandi := by
  simp [m90OkumaDegerlendir, Hukum.sinif]

theorem m90_okuma_uzayi_catisma_uretir :
    (Hukum.yorumUzayiDegerlendir tumM90Okumalari m90OkumaDegerlendir).sinif = .catisma := by
  decide

end TrLaw.Acts.AnayasaM90AIHS