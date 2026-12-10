import TrLaw.Logic.Hierarchy
import TrLaw.Logic.AYM
import TrLaw.Struct.Basic

/-!
# TrLaw.Acts.Anayasa1982: 1982 Turkish Constitution Core Hierarchy & AYM m.153/3 Pilot

Copyright 2026 ITouch Systems (Cukurova University Technopark).
Licensed under the Apache License, Version 2.0.

Demonstrates:
1. O(1) structural verification of core constitutional articles (`m.11`, `m.90`, `m.104`, `m.153`).
2. Kelsen hierarchy resolution (`Anayasa > AY m.90/5 > Kanun > CBK`).
3. Live AYM m.153/3 9-month (270-day) deferred annulment timeline proving
   explicit `Gap` witness on the effective day and gap closure upon replacement.
-/

namespace TrLaw.Acts.Anayasa1982

open TrLaw.Logic
open TrLaw.Struct

def m11 : Madde :=
  { kanunNo := "2709", id := "11", durum := .yururlukte
    altBirimler := [("1", .yururlukte), ("2", .yururlukte)]
    alinti := "Anayasa hükümleri, yasama, yürütme ve yargı organlarını, idare makamlarını ve diğer kuruluş ve kişileri bağlayan temel hukuk kurallarıdır." }

def m90 : Madde :=
  { kanunNo := "2709", id := "90", durum := .yururlukte
    altBirimler := [("1", .yururlukte), ("2", .yururlukte), ("3", .yururlukte), ("4", .yururlukte), ("5", .yururlukte)]
    alinti := "Usulüne göre yürürlüğe konulmuş temel hak ve özgürlüklere ilişkin milletlerarası andlaşmalarla kanunların aynı konuda farklı hükümler içermesi nedeniyle çıkabilecek uyuşmazlıklarda milletlerarası andlaşma hükümleri esas alınır." }

def m104 : Madde :=
  { kanunNo := "2709", id := "104", durum := .yururlukte
    altBirimler := [("1", .yururlukte), ("17", .yururlukte)]
    alinti := "Cumhurbaşkanlığı kararnamesi ile kanunlarda farklı hükümler bulunması halinde, kanun hükümleri uygulanır." }

def m153 : Madde :=
  { kanunNo := "2709", id := "153", durum := .yururlukte
    altBirimler := [("1", .yururlukte), ("2", .yururlukte), ("3", .yururlukte)]
    alinti := "İptal hükmünün yürürlüğe gireceği tarih ayrıca kararlaştırılabilir. Bu tarih, kararın Resmî Gazetede yayımlandığı günden başlayarak bir yılı geçemez." }

def coreRefs : List Atif :=
  [ { kaynak := { madde := m104, yol := "17", idx := some 1 }
      hedef := { madde := m11, yol := "1", idx := some 0 }
      alinti := "AY m.104/17 kanun üstünlüğü ilkesi, AY m.11 normlar hiyerarşisi ile uyumludur." }
  , { kaynak := { madde := m90, yol := "5", idx := some 4 }
      hedef := { madde := m11, yol := "2", idx := some 1 }
      alinti := "AY m.90/5 temel hak andlaşmaları önceliği." }
  ]

theorem core_refs_sound : coreRefs.all Atif.gecerli = true := by decide

theorem anayasa_m11_over_kanun : NormRank.overrides .anayasa .kanunVeOhalCBK := by decide
theorem anayasa_m90_5_over_kanun : NormRank.overrides .ay90InsanHaklari .kanunVeOhalCBK := by decide
theorem kanun_over_cbk_m104_17 : NormRank.overrides .kanunVeOhalCBK .olaganCBK := by decide

/-- Concrete Kelsen conflict between a Law (`kanunVeOhalCBK`) and an ordinary CBK (`olaganCBK`). -/
def cbkVsKanunLaw : Law Unit Norm where
  rules := [ ⟨"Kanun (m.104/17 gereği üstün)", fun _ => True, fun _ => .must⟩
           , ⟨"Olağan CBK", fun _ => True, fun _ => .mustNot⟩ ]
  clash := Norm.Clash

def cbkVsKanunRank (r : Rule Unit Norm) : Nat :=
  if r.cite = "Kanun (m.104/17 gereği üstün)" then NormRank.kanunVeOhalCBK.level
  else NormRank.olaganCBK.level

theorem cbk_vs_kanun_resolved_consistent :
    (cbkVsKanunLaw.prevailing (hierarchyPrefer cbkVsKanunRank)).Consistent := by
  apply hierarchy_prevailing_consistent
  · exact Norm.clash_irrefl
  · intro _ r₁ h₁ r₂ h₂ _ _ hcl
    simp only [cbkVsKanunLaw, List.mem_cons, List.not_mem_nil, or_false] at h₁ h₂
    rcases h₁ with rfl | rfl <;> rcases h₂ with rfl | rfl
    · exact absurd (by simpa [cbkVsKanunLaw] using hcl) (Norm.clash_irrefl _)
    · decide
    · decide
    · exact absurd (by simpa [cbkVsKanunLaw] using hcl) (Norm.clash_irrefl _)

/-! ## AYM m.153/3 9-Month (270-Day) Deferred Annulment Scenario -/

def sampleAYM : AYMDecision where
  esasNo := "2025/101"
  kararNo := "2026/14"
  publishedDay := 1000
  deferralDays := 270
  hDeferral := by decide

def annulledProvision : AYMVersioned Unit Norm where
  rule := ⟨"İptal Edilen Kanun Hükmü", fun _ => True, fun _ => .must⟩
  since := 100
  annulment := some sampleAYM

def timelineLaw : AYMLaw Unit Norm where
  versions := [annulledProvision]
  clash := Norm.Clash

theorem aym_270_still_active_day_1269 :
    annulledProvision.inForceOn 1269 = true := by
  exact inForce_during_deferral annulledProvision sampleAYM rfl 1269 (by decide) (by decide)

def aym_270_gap_on_effective_day :
    Gap (timelineLaw.onDay sampleAYM.effectiveDay) (fun _ => True) :=
  annulment_effective_creates_gap timelineLaw (fun _ => True) sampleAYM () trivial (by
    intro v hv hin
    simp only [timelineLaw, List.mem_cons, List.not_mem_nil, or_false] at hv
    subst hv
    have hf : annulledProvision.inForceOn sampleAYM.effectiveDay = false :=
      not_inForce_after_effective annulledProvision sampleAYM rfl sampleAYM.effectiveDay (Nat.le_refl _)
    rw [hf] at hin
    exact Bool.noConfusion hin)

def replacementProvision : AYMVersioned Unit Norm where
  rule := ⟨"TBMM Yeni Düzenleme Hükmü", fun _ => True, fun _ => .must⟩
  since := 1270
  annulment := none

theorem aym_270_repaired_complete :
    ({ versions := replacementProvision :: timelineLaw.versions, clash := timelineLaw.clash : AYMLaw Unit Norm }.onDay 1270).Complete (fun _ => True) :=
  replacement_closes_annulment_gap timelineLaw replacementProvision 1270 (by decide) (fun _ => True) (fun _ _ => Or.inl trivial)

end TrLaw.Acts.Anayasa1982
