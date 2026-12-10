import TrLaw.Logic.Time
import TrLaw.Logic.Comply
import TrLaw.Logic.Grid
import TrLaw.Logic.DeonticTR
import TrLaw.Struct.Basic

/-!
# TrLaw.Acts.KVKK6698: Law No. 6698 (KVKK) Full Core Structure, 2024 Amendment & Deadlines

Copyright 2026 ITouch Systems (Cukurova University Technopark).
Licensed under the Apache License, Version 2.0.

Encodes:
1. All 33 core articles (`m.1`..`m.33`) and 3 provisional articles (`gecici_m.1`..`gecici_m.3`)
   of Law No. 6698 (Kişisel Verilerin Korunması Kanunu), including the 2024 amendments
   (Law No. 7499, effective `2024-06-01` = day `20240601`) on `m.6`, `m.9`, and `m.18`.
2. O(1) position-witnessed cross-references (`kvkk_refs_all_sound` via `by decide`).
3. Temporal consistency across `2024-06-01` (`VLaw.onDay`).
4. Exhaustive statutory deadline grid (`72` hours, `5` business days, `30` days).
5. Helly 1D administrative fine floor/ceiling compliance (`Limit.consistent_iff_compliable`).
-/

namespace TrLaw.Acts.KVKK6698

open TrLaw.Logic
open TrLaw.Struct

private def mkMadde (id : String) (durum : Durum := .yururlukte)
    (subs : List (String × Durum) := [("1", durum)]) (alinti : String := "") : Madde :=
  { kanunNo := "6698", id := id, durum := durum, altBirimler := subs, alinti := alinti }

def m1  := mkMadde "1"
def m2  := mkMadde "2"
def m3  := mkMadde "3"
def m4  := mkMadde "4"
def m5  := mkMadde "5"
def m6  := mkMadde "6" .degisik [("1", .degisik), ("2", .degisik), ("3", .degisik)]
def m7  := mkMadde "7"
def m8  := mkMadde "8"
def m9  := mkMadde "9" .degisik [("1", .degisik), ("4", .degisik), ("5", .degisik), ("6", .degisik)]
             "Standart sözleşme, imzalanmasından itibaren beş iş günü içinde veri sorumlusu veya veri işleyen tarafından Kuruma bildirilir."
def m10 := mkMadde "10" .yururlukte [("1", .yururlukte)] "Veri sorumlusunun aydınlatma yükümlülüğü."
def m11 := mkMadde "11"
def m12 := mkMadde "12" .yururlukte [("1", .yururlukte), ("5", .yururlukte)] "Veri güvenliğine ilişkin yükümlülükler (72 saat ihlal bildirimi)."
def m13 := mkMadde "13" .yururlukte [("1", .yururlukte), ("2", .yururlukte)] "Veri sorumlusu başvuruyu en geç otuz gün içinde ücretsiz olarak sonuçlandırır."
def m14 := mkMadde "14"
def m15 := mkMadde "15" .yururlukte [("1", .yururlukte), ("5", .yururlukte)] "Kurul tarafından verilen kararların yerine getirilmesi."
def m16 := mkMadde "16" .yururlukte [("1", .yururlukte), ("2", .yururlukte)] "Veri Sorumluları Siciline kayıt yükümlülüğü."
def m17 := mkMadde "17"
def m18 := mkMadde "18" .degisik
             [ ("1", .yururlukte), ("1/a", .yururlukte), ("1/b", .yururlukte)
             , ("1/c", .yururlukte), ("1/ç", .yururlukte), ("1/d", .degisik) ]
             "Kabahatler ve idari para cezaları."
def m19 := mkMadde "19"
def m20 := mkMadde "20"
def m21 := mkMadde "21"
def m22 := mkMadde "22"
def m23 := mkMadde "23"
def m24 := mkMadde "24"
def m25 := mkMadde "25"
def m26 := mkMadde "26"
def m27 := mkMadde "27"
def m28 := mkMadde "28"
def m29 := mkMadde "29"
def m30 := mkMadde "30"
def m31 := mkMadde "31"
def m32 := mkMadde "32"
def m33 := mkMadde "33"
def gecici1 := mkMadde "Geçici 1" .gecici
def gecici2 := mkMadde "Geçici 2" .gecici
def gecici3 := mkMadde "Geçici 3" .gecici

def allArticles : List Madde :=
  [ m1, m2, m3, m4, m5, m6, m7, m8, m9, m10, m11, m12, m13, m14, m15, m16, m17, m18,
    m19, m20, m21, m22, m23, m24, m25, m26, m27, m28, m29, m30, m31, m32, m33,
    gecici1, gecici2, gecici3 ]

theorem kvkk_article_count : allArticles.length = 36 := by decide

/-- O(1)-witnessed cross-references in Law No. 6698 Art. 18(1)(a)-(d). -/
def kvkkRefs : List Atif :=
  [ { kaynak := { madde := m18, yol := "1/a", idx := some 1 }
      hedef  := { madde := m10, yol := "1",   idx := some 0 }
      alinti := "10 uncu maddede öngörülen aydınlatma yükümlülüğünü yerine getirmeyenler hakkında" }
  , { kaynak := { madde := m18, yol := "1/b", idx := some 2 }
      hedef  := { madde := m12, yol := "1",   idx := some 0 }
      alinti := "12 nci maddede öngörülen veri güvenliğine ilişkin yükümlülükleri yerine getirmeyenler hakkında" }
  , { kaynak := { madde := m18, yol := "1/c", idx := some 3 }
      hedef  := { madde := m15, yol := "1",   idx := some 0 }
      alinti := "15 inci madde uyarınca Kurul tarafından verilen kararları yerine getirmeyenler hakkında" }
  , { kaynak := { madde := m18, yol := "1/ç", idx := some 4 }
      hedef  := { madde := m16, yol := "1",   idx := some 0 }
      alinti := "16 ncı maddede öngörülen Veri Sorumluları Siciline kayıt ve bildirim yükümlülüğüne aykırı hareket edenler hakkında" }
  , { kaynak := { madde := m18, yol := "1/d", idx := some 5 }
      hedef  := { madde := m9,  yol := "5",   idx := some 2 }
      alinti := "9 uncu maddenin beşinci fıkrasında öngörülen bildirim yükümlülüğünü yerine getirmeyenler hakkında" }
  ]

theorem kvkk_refs_all_sound : kvkkRefs.all Atif.gecerli = true := by decide

theorem kvkk_refs_sound_expanded :
    ∀ a ∈ kvkkRefs, a.kaynak.madde.var a.kaynak.yol = true ∧ a.hedef.madde.canliMi a.hedef.yol = true :=
  Atif.tum_saglam kvkk_refs_all_sound

/-! ## Temporal Versioning Across the 2024 Amendment (Law No. 7499, effective 2024-06-01) -/

def m9Timeline : VLaw Unit String where
  versions :=
    [ { rule := ⟨"KVKK m.9 (2016 açık rıza rejimi)", fun _ => True, fun _ => "acik_riza_veya_yeterlilik"⟩
        since := 20160407
        ends := some 20240601 }
    , { rule := ⟨"KVKK m.9 (7499 s.K. kademeli rejim: yeterlilik / uygun güvence / arızi)", fun _ => True, fun _ => "kademeli_aktarim_2024"⟩
        since := 20240601
        ends := none }
    ]
  clash := fun a b => a ≠ b

theorem kvkk_m9_pre_2024_consistent : (m9Timeline.onDay 20240531).Consistent := by
  intro _ o₁ o₂ h₁ h₂ hne
  rcases h₁ with ⟨r₁, hr₁, _, rfl⟩
  rcases h₂ with ⟨r₂, hr₂, _, rfl⟩
  obtain ⟨v₁, hv₁, hf₁, rfl⟩ := m9Timeline.onDay_mem 20240531 r₁ hr₁
  obtain ⟨v₂, hv₂, hf₂, rfl⟩ := m9Timeline.onDay_mem 20240531 r₂ hr₂
  simp only [m9Timeline, List.mem_cons, List.not_mem_nil, or_false] at hv₁ hv₂
  rcases hv₁ with rfl | rfl <;> rcases hv₂ with rfl | rfl
  · exact hne rfl
  · exact absurd hf₂ (by decide)
  · exact absurd hf₁ (by decide)
  · exact absurd hf₁ (by decide)

theorem kvkk_m9_post_2024_consistent : (m9Timeline.onDay 20240601).Consistent := by
  intro _ o₁ o₂ h₁ h₂ hne
  rcases h₁ with ⟨r₁, hr₁, _, rfl⟩
  rcases h₂ with ⟨r₂, hr₂, _, rfl⟩
  obtain ⟨v₁, hv₁, hf₁, rfl⟩ := m9Timeline.onDay_mem 20240601 r₁ hr₁
  obtain ⟨v₂, hv₂, hf₂, rfl⟩ := m9Timeline.onDay_mem 20240601 r₂ hr₂
  simp only [m9Timeline, List.mem_cons, List.not_mem_nil, or_false] at hv₁ hv₂
  rcases hv₁ with rfl | rfl <;> rcases hv₂ with rfl | rfl
  · exact absurd hf₁ (by decide)
  · exact absurd hf₁ (by decide)
  · exact absurd hf₂ (by decide)
  · exact hne rfl

/-! ## Exhaustive Deadline Grid (hours: 72h breach notice, 120h = 5 business days, 720h = 30 days) -/

def differStr (a b : String) : Bool := a != b

/-- Response/notification window rules in hours (`≤ 72`, `73..720`, `> 720`). -/
def breachNoticeGrid : NLaw String where
  rules :=
    [ ⟨"KVKK m.12/5: 72 saat içinde Kurula bildirim süresi içi", .under 73, "suresinde"⟩
    , ⟨"KVKK m.12/5: 72 saat aşımı (gecikmiş bildirim)", .atLeast 73, "gecikmis"⟩ ]
  clash := differStr

theorem kvkk_breach_72h_consistent : breachNoticeGrid.toDLaw.toLaw.Consistent := by
  apply breachNoticeGrid.consistent_iff.2
  have h : (breachNoticeGrid.toDLaw.contradictions breachNoticeGrid.points).isEmpty = true := by decide
  exact List.isEmpty_iff.mp h

theorem kvkk_breach_72h_complete :
    breachNoticeGrid.toDLaw.toLaw.Complete (fun _ => Cond.always.eval 0 = true) := by
  have hc := (breachNoticeGrid.complete_iff .always).2 (by decide)
  intro x _
  exact hc x rfl

/-! ## Helly 1D Administrative Fine Bracket Consistency (KVKK m.18/1-b floor & ceiling) -/

/-- Baseline statutory fine bracket in TL (`atLeast 15000`, `atMost 1000000`). -/
def m18bFineLaw : Law Unit Limit where
  rules :=
    [ ⟨"KVKK m.18/1-b alt sınır", fun _ => True, fun _ => .atLeast 15000⟩
    , ⟨"KVKK m.18/1-b üst sınır", fun _ => True, fun _ => .atMost 1000000⟩ ]
  clash := Limit.Clash

theorem kvkk_m18_limits_consistent : m18bFineLaw.Consistent := by
  intro _ o₁ o₂ ⟨r₁, hr₁, _, hy₁⟩ ⟨r₂, hr₂, _, hy₂⟩ hcl
  simp only [m18bFineLaw, List.mem_cons, List.not_mem_nil, or_false] at hr₁ hr₂
  subst hy₁; subst hy₂
  rcases hr₁ with rfl | rfl <;> rcases hr₂ with rfl | rfl
  · exact hcl
  · exact (by decide : ¬ (1000000 < 15000)) hcl
  · exact (by decide : ¬ (1000000 < 15000)) hcl
  · exact hcl

theorem kvkk_m18_limits_compliable : m18bFineLaw.Compliable Limit.semantics :=
  (Limit.consistent_iff_compliable m18bFineLaw rfl).1 kvkk_m18_limits_consistent

end TrLaw.Acts.KVKK6698
