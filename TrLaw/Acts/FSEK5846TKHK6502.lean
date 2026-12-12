import TrLaw.Logic.Measure
import TrLaw.Logic.Grid
import TrLaw.Logic.OpenTexture
import TrLaw.Struct.Basic

/-!
# TrLaw.Acts.FSEK5846TKHK6502: Intellectual Property (FSEK 5846) & Consumer Protection (TKHK 6502)

Copyright 2026 ITouch Systems (Cukurova University Technopark).
Licensed under the Apache License, Version 2.0.

Formalizes:
1. O(1) cross-references across FSEK 5846 (`m.27`, `m.31`) and TKHK 6502 (`m.10`, `m.12`, `m.48`).
2. FSEK m.27 (70-year post-mortem copyright protection) and m.31 (official legislation,
   parliamentary acts, and court rulings are permanently exempt from copyright).
3. TKHK 6502 m.48 distance-contract withdrawal right (`14` days, extended to `365` days if
   the seller fails to provide statutory pre-contract information).
4. TKHK m.10 (`6`-month defect presumption) and m.12 (`2`-year movable / `5`-year immovable
   statutory liability limits).
-/

namespace TrLaw.Acts.FSEK5846TKHK6502

open TrLaw.Logic
open TrLaw.Struct

private def mkFsek (id : String) (subs : List (String × Durum)) (alinti : String := "") : Madde :=
  { kanunNo := "5846", id := id, durum := .yururlukte, altBirimler := subs, alinti := alinti }

private def mkTkhk (id : String) (subs : List (String × Durum)) (alinti : String := "") : Madde :=
  { kanunNo := "6502", id := id, durum := .yururlukte, altBirimler := subs, alinti := alinti }

def fsek27 := mkFsek "27" [("1", .yururlukte)] "Koruma süresi eser sahibinin yaşadığı müddetçe ve ölümünden itibaren 70 yıl devam eder."
def fsek31 := mkFsek "31" [("1", .yururlukte)] "Resmen yayımlanan veya ilan olunan kanun, Cumhurbaşkanlığı kararnamesi, yönetmelik, tebliğ, genelge ve kazai kararların çoğaltılması, yayılması, işlenmesi veya herhangi bir suretle bunlardan faydalanma serbesttir."
def tkhk10 := mkTkhk "10" [("1", .yururlukte)] "Teslim tarihinden itibaren altı ay içinde ortaya çıkan ayıpların, teslim tarihinde var olduğu kabul edilir."
def tkhk12 := mkTkhk "12" [("1", .yururlukte)] "Ayıplı maldan sorumluluk, taşınırlarda iki yıl, konut veya tatil amaçlı taşınmazlarda beş yıllık zamanaşımına tabidir."
def tkhk48 := mkTkhk "48" [("4", .yururlukte)] "Tüketici, ondört gün içinde herhangi bir gerekçe göstermeksizin ve cezai şart ödemeksizin sözleşmeden cayma hakkına sahiptir."

def fsekTkhkRefs : List Atif :=
  [ { kaynak := { madde := fsek31, yol := "1", idx := some 0 }
      hedef  := { madde := fsek27, yol := "1", idx := some 0 }
      alinti := "FSEK m.31 resmi mevzuat serbestisi, m.27 genel koruma süresinin açık istisnasıdır." }
  , { kaynak := { madde := tkhk12, yol := "1", idx := some 0 }
      hedef  := { madde := tkhk10, yol := "1", idx := some 0 }
      alinti := "TKHK m.12 ayıplı mal zamanaşımı, m.10 ispat yükü karinesi ile birlikte uygulanır." }
  ]

theorem fsek_tkhk_refs_sound : fsekTkhkRefs.all Atif.gecerli = true := by decide

/-! ## FSEK 5846 m.27 (70 Years) & m.31 (Official Legislation Exemption) -/

inductive EserKorumaDurumu where
  | serbestResmiMevzuat
  | korumaAltinda
  | kamuMaliSureDoldu
  deriving DecidableEq, Repr, Inhabited

def fsekKorumaDurumu (resmiMevzuatMi : Bool) (olumdenGecenYil : Nat) : EserKorumaDurumu :=
  if resmiMevzuatMi then .serbestResmiMevzuat
  else if olumdenGecenYil ≤ 70 then .korumaAltinda
  else .kamuMaliSureDoldu

theorem fsek_m31_resmi_mevzuat_daima_serbest (yil : Nat) :
    fsekKorumaDurumu true yil = .serbestResmiMevzuat := by
  simp [fsekKorumaDurumu]

theorem fsek_m27_70_yil_icinde_korunur (yil : Nat) (hy : yil ≤ 70) :
    fsekKorumaDurumu false yil = .korumaAltinda := by
  simp [fsekKorumaDurumu, hy]

theorem fsek_m27_70_yil_sonrasi_kamu_mali (yil : Nat) (hy : 70 < yil) :
    fsekKorumaDurumu false yil = .kamuMaliSureDoldu := by
  have hn : ¬ (yil ≤ 70) := Nat.not_le.2 hy
  simp [fsekKorumaDurumu, hn]

def differStr (a b : String) : Bool := a != b

def fsek27Grid : NLaw String where
  rules :=
    [ ⟨"FSEK m.27: <= 70 yıl koruma altında", .under 71, "koruma_altinda"⟩
    , ⟨"FSEK m.27: > 70 yıl kamu malı", .atLeast 71, "kamu_mali"⟩
    ]
  clash := differStr

theorem fsek_m27_grid_consistent : fsek27Grid.toDLaw.toLaw.Consistent := by
  apply fsek27Grid.consistent_iff.2
  have h : (fsek27Grid.toDLaw.contradictions fsek27Grid.points).isEmpty = true := by decide
  exact List.isEmpty_iff.mp h

theorem fsek_m27_grid_complete :
    fsek27Grid.toDLaw.toLaw.Complete (fun _ => Cond.always.eval 0 = true) := by
  have hc := (fsek27Grid.complete_iff .always).2 (by decide)
  intro x _
  exact hc x rfl

/-! ## TKHK 6502 m.48 Distance Contract Withdrawal & m.10/12 Defect Liability -/

def caymaHakkiDegerlendir (bilgilendirmeYapildi : Bool) (gecenGun : Nat) : Hukum :=
  let sinir := if bilgilendirmeYapildi then 14 else 365
  if gecenGun ≤ sinir then
    .saglandi ["TKHK m.48: Gerekçesiz ve cezai şartsız cayma hakkı süresi içinde"]
  else
    .ihlal ["TKHK m.48: Cayma hakkı süresi dolmuş"]

theorem cayma_14_gun_ici_saglandi (b : Bool) (g : Nat) (hg : g ≤ 14) :
    (caymaHakkiDegerlendir b g).sinif = .saglandi := by
  unfold caymaHakkiDegerlendir
  cases b
  · have h365 : g ≤ 365 := Nat.le_trans hg (by decide)
    simp [h365, Hukum.sinif]
  · simp [hg, Hukum.sinif]

theorem cayma_14_gun_sonrasi_bilgilendirmeli_ihlal (g : Nat) (hg : 14 < g) :
    (caymaHakkiDegerlendir true g).sinif = .ihlal := by
  have hn : ¬ (g ≤ 14) := Nat.not_le.2 hg
  simp [caymaHakkiDegerlendir, hn, Hukum.sinif]

theorem cayma_bilgilendirme_yoksa_365_gun (g : Nat) (hg : g ≤ 365) :
    (caymaHakkiDegerlendir false g).sinif = .saglandi := by
  simp [caymaHakkiDegerlendir, hg, Hukum.sinif]

theorem cayma_365_gun_sonrasi_ihlal (g : Nat) (hg : 365 < g) :
    (caymaHakkiDegerlendir false g).sinif = .ihlal := by
  have hn : ¬ (g ≤ 365) := Nat.not_le.2 hg
  simp [caymaHakkiDegerlendir, hn, Hukum.sinif]

theorem cayma_suresi_bilgilendirmesiz_uzar (g : Nat) (h1 : 14 < g) (h2 : g ≤ 365) :
    (caymaHakkiDegerlendir true g).sinif = .ihlal ∧ (caymaHakkiDegerlendir false g).sinif = .saglandi :=
  ⟨cayma_14_gun_sonrasi_bilgilendirmeli_ihlal g h1, cayma_bilgilendirme_yoksa_365_gun g h2⟩

def tkhkAyipKarinesiGecerliMi (teslimdenGun : Nat) : Bool := teslimdenGun ≤ 180

theorem tkhk_alti_ay_karine_saglandi (g : Nat) (hg : g ≤ 180) :
    tkhkAyipKarinesiGecerliMi g = true := by
  simp [tkhkAyipKarinesiGecerliMi, hg]

def tkhkTasinirZamanasimiYil   : Nat := 2
def tkhkTasinmazZamanasimiYil  : Nat := 5

theorem tkhk_tasinmaz_tasinirdan_uzun : tkhkTasinirZamanasimiYil < tkhkTasinmazZamanasimiYil := by decide

end TrLaw.Acts.FSEK5846TKHK6502