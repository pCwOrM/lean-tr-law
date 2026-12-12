import TrLaw.Logic.Hierarchy
import TrLaw.Logic.OpenTexture
import TrLaw.Acts.AnayasaM90AIHS
import TrLaw.Struct.Basic

/-!
# TrLaw.Acts.HumanRightsTreatyBody: UN HRC Treaty-Body Output & ECHR Multi-Article Bridge

Copyright 2026 ITouch Systems (Cukurova University Technopark).
Licensed under the Apache License, Version 2.0.

Directly addresses the global human-rights formalization gap identified in
`lean-law-map/SYNTHESIS.md` by formalizing:
1. UN Human Rights Committee (HRC) General Comments:
   - GC No. 29 (States of Emergency, ICCPR Art. 4)
   - GC No. 32 (Right to Fair Trial, ICCPR Art. 14)
   - GC No. 34 (Freedoms of Opinion and Expression, ICCPR Art. 19)
2. UN HRC Individual Views (Optional Protocol Art. 5(2)-(4) & GC No. 33) + 180-day follow-up.
3. UN HRC Concluding Observations (ICCPR Art. 40 periodic reporting follow-up grades A-E).
4. Regional ECHR Multi-Article Core beyond Art. 6 (Art. 35 Protocol No. 15, Arts. 8-11, Art. 46)
   and its domestic bridge to Turkish 1982 Constitution Art. 90/5, CMK m.311/1-f & HMK m.375/1-i.
-/

namespace TrLaw.Acts.HumanRightsTreatyBody

open TrLaw.Logic
open TrLaw.Struct
open TrLaw.Acts.AnayasaM90AIHS

/-! ## 1. Structural Anchors & Inter-Instrument Cross-References -/

def gc29Madde : Madde :=
  { kanunNo := "ICCPR-GC29", id := "11", durum := .yururlukte
    altBirimler := [("1", .yururlukte), ("16", .yururlukte)]
    alinti := "States parties may in no circumstances invoke article 4 of the Covenant as justification for acting in violation of humanitarian law or peremptory norms of international law." }

def gc32Madde : Madde :=
  { kanunNo := "ICCPR-GC32", id := "19", durum := .yururlukte
    altBirimler := [("1", .yururlukte), ("54", .yururlukte)]
    alinti := "The requirement of competence, independence and impartiality of a tribunal in the sense of article 14, paragraph 1, is an absolute right that is not subject to any exception." }

def gc34Madde : Madde :=
  { kanunNo := "ICCPR-GC34", id := "9", durum := .yururlukte
    altBirimler := [("1", .yururlukte), ("22", .yururlukte)]
    alinti := "Paragraph 1 of article 19 requires protection of the right to hold opinions without interference. This is a right to which the Covenant permits no exception or restriction." }

def opIccprMadde : Madde :=
  { kanunNo := "OP-ICCPR", id := "5", durum := .yururlukte
    altBirimler := [("2a", .yururlukte), ("2b", .yururlukte), ("4", .yururlukte)]
    alinti := "The Committee shall not consider any communication from an individual unless it has ascertained that the same matter is not being examined under another procedure of international investigation or settlement." }

def echr35Madde : Madde :=
  { kanunNo := "ECHR-35", id := "1", durum := .yururlukte
    altBirimler := [("1", .yururlukte), ("2b", .yururlukte)]
    alinti := "The Court may only deal with the matter after all domestic remedies have been exhausted, according to the generally recognised rules of international law, and within a period of four months from the date on which the final decision was taken." }

def echr46TrMadde : Madde :=
  { kanunNo := "ECHR-46-TR", id := "311", durum := .yururlukte
    altBirimler := [("1f", .yururlukte)]
    alinti := "The High Contracting Parties undertake to abide by the final judgment of the Court in any case to which they are parties." }

def treatyBodyRefs : List Atif :=
  [ { kaynak := { madde := gc29Madde, yol := "1", idx := some 0 }
      hedef  := { madde := TrLaw.Acts.AnayasaM90AIHS.m15, yol := "2", idx := some 1 }
      alinti := "GC No. 29 Art. 4 non-derogability aligns with AY m.15 international obligations limit." }
  , { kaynak := { madde := gc32Madde, yol := "1", idx := some 0 }
      hedef  := { madde := gc29Madde, yol := "16", idx := some 1 }
      alinti := "GC No. 32 fair-trial core links into GC No. 29 para. 16 emergency safeguards." }
  , { kaynak := { madde := gc34Madde, yol := "22", idx := some 1 }
      hedef  := { madde := TrLaw.Acts.AnayasaM90AIHS.m90, yol := "5", idx := some 0 }
      alinti := "GC No. 34 three-part expression test read through AY m.90/5 supremacy." }
  , { kaynak := { madde := opIccprMadde, yol := "2a", idx := some 0 }
      hedef  := { madde := echr35Madde, yol := "2b", idx := some 1 }
      alinti := "OP-ICCPR Art. 5(2)(a) and ECHR Art. 35(2)(b) mutual lis pendens bar." }
  , { kaynak := { madde := echr46TrMadde, yol := "1f", idx := some 0 }
      hedef  := { madde := TrLaw.Acts.AnayasaM90AIHS.m90, yol := "5", idx := some 0 }
      alinti := "ECHR Art. 46 binding judgment enforced via AY m.90/5 & CMK m.311/1-f retrial." }
  ]

theorem treaty_body_refs_sound : treatyBodyRefs.all Atif.gecerli = true := by decide

theorem treaty_body_refs_expanded :
    ∀ a ∈ treatyBodyRefs, a.kaynak.madde.var a.kaynak.yol = true ∧ a.hedef.madde.canliMi a.hedef.yol = true :=
  Atif.tum_saglam treaty_body_refs_sound

/-! ## 2. UN HRC General Comments (GC No. 29, GC No. 32, GC No. 34) -/

/-- GC No. 29 para. 11/16 extends non-derogable core with fundamental fair-trial guarantees. -/
def gc29MutlakCekirdek (h : TemelHak) : Bool :=
  match h with
  | .yasamHakki | .iskenceYasagi | .kolelikYasagi | .sucVeCezaGeriyeYurumez
  | .dusunceVicdanInanc | .adilYargilanma => true
  | _ => false

theorem iccpr_subset_gc29 (h : TemelHak) :
    iccprM4Dokunulmaz h = true → gc29MutlakCekirdek h = true := by
  intro hi
  cases h <;> simp [iccprM4Dokunulmaz, gc29MutlakCekirdek] at hi ⊢

theorem aihs_subset_iccpr_subset_gc29 (h : TemelHak) :
    aihsM15Dokunulmaz h = true → gc29MutlakCekirdek h = true := by
  intro ha
  exact iccpr_subset_gc29 h (aihs_cekirdek_iccpr_icinde h ha)

theorem gc29_strictly_wider_than_iccpr :
    gc29MutlakCekirdek .adilYargilanma = true ∧ iccprM4Dokunulmaz .adilYargilanma = false := by
  decide

/-- Evaluates a state-of-emergency measure under UN HRC General Comment No. 29. -/
def gc29OhalDenetimi (h : TemelHak) (resmiIlan bmBildirimi ayrimcilikVar olcululukTakdiri : Bool) : Hukum :=
  if gc29MutlakCekirdek h then
    .ihlal ["GC No. 29: Mutlak çekirdek hak olağanüstü halde dahi askıya alınamaz"]
  else if !resmiIlan || !bmBildirimi || ayrimcilikVar then
    .ihlal ["GC No. 29: Resmi ilan, BM bildirimi veya ayrımcılık yasağı şartı ihlal edildi"]
  else if olcululukTakdiri then
    .belirsiz .acikDoku ["GC No. 29: Durumun kesinlikle gerektirdiği ölçü yargısal takdir alanındadır"]
  else
    .saglandi ["GC No. 29 olağanüstü hal denetim şartları sağlandı"]

theorem gc29_mutlak_hak_asla_askiya_alinamaz (h : TemelHak) (hm : gc29MutlakCekirdek h = true)
    (r b a o : Bool) : (gc29OhalDenetimi h r b a o).sinif = .ihlal := by
  simp [gc29OhalDenetimi, hm, Hukum.sinif]

theorem gc29_bm_bildirimsiz_ihlal (h : TemelHak) (r a o : Bool) :
    (gc29OhalDenetimi h r false a o).sinif = .ihlal := by
  cases h <;> simp [gc29OhalDenetimi, gc29MutlakCekirdek, Hukum.sinif]

theorem gc29_ayrimcilik_ihlal (h : TemelHak) (r b o : Bool) :
    (gc29OhalDenetimi h r b true o).sinif = .ihlal := by
  cases h <;> simp [gc29OhalDenetimi, gc29MutlakCekirdek, Hukum.sinif]

theorem gc29_olcululuk_acik_doku :
    (gc29OhalDenetimi .ifadeOzgurlugu true true false true).sinif = .belirsiz := by
  decide

/-- Evaluates fair-trial safeguards under UN HRC General Comment No. 32. -/
def gc32AdilYargilanma (bagimsizMahkeme neBisInIdemIhlal sivilAskeriYargi : Bool) : Hukum :=
  if !bagimsizMahkeme || neBisInIdemIhlal then
    .ihlal ["GC No. 32: Bağımsız mahkeme veya ne bis in idem mutlak güvencesi ihlal edildi"]
  else if sivilAskeriYargi then
    .belirsiz .acikDoku ["GC No. 32: Sivillerin askeri yargıda yargılanması istisnai zorunluluk denetimine tabidir"]
  else
    .saglandi ["GC No. 32 adil yargılanma şartları sağlandı"]

theorem gc32_bagimsiz_olmayan_mahkeme_ihlal (n s : Bool) :
    (gc32AdilYargilanma false n s).sinif = .ihlal := by
  simp [gc32AdilYargilanma, Hukum.sinif]

theorem gc32_ne_bis_in_idem_ihlal (b s : Bool) :
    (gc32AdilYargilanma b true s).sinif = .ihlal := by
  simp [gc32AdilYargilanma, Hukum.sinif]

theorem gc32_sivil_askeri_acik_doku :
    (gc32AdilYargilanma true false true).sinif = .belirsiz := by
  decide

/-- ICCPR Art. 19(1) right to hold opinions without interference (GC No. 34 para. 9): absolute. -/
def gc34FikirOzgurlugu (mudahaleVar _ohalVar : Bool) : Hukum :=
  if mudahaleVar then
    .ihlal ["GC No. 34 para. 9: Kanaat sahibi olma hakkı (m.19/1) hiçbir istisna kabul etmez"]
  else
    .saglandi ["GC No. 34 m.19/1 kanaat özgürlüğü korundu"]

theorem hrc_gc34_opinion_is_absolute (ohalVar : Bool) :
    (gc34FikirOzgurlugu true ohalVar).sinif = .ihlal := by
  simp [gc34FikirOzgurlugu, Hukum.sinif]

/-- ICCPR Art. 19(3) three-part legality/legitimacy/necessity test (GC No. 34 para. 22). -/
def gc34IfadeUcluTest (kanunlaOngorulmus mesruAmac olcululukTakdiri : Bool) : Hukum :=
  if !kanunlaOngorulmus then
    .ihlal ["GC No. 34: Kanunla öngörülme (öngörülebilirlik) şartı sağlanmadı"]
  else if !mesruAmac then
    .ihlal ["GC No. 34: m.19/3 sınırlı meşru amaçlar listesi dışında"]
  else if olcululukTakdiri then
    .belirsiz .acikDoku ["GC No. 34: Gereklilik ve ölçülülük yargısal takdir (açık doku) alanındadır"]
  else
    .saglandi ["GC No. 34 üçlü test sağlandı"]

theorem gc34_kanunsuz_ifade_kisiti_ihlal (m o : Bool) :
    (gc34IfadeUcluTest false m o).sinif = .ihlal := by
  simp [gc34IfadeUcluTest, Hukum.sinif]

theorem gc34_mesru_amacsiz_ihlal (o : Bool) :
    (gc34IfadeUcluTest true false o).sinif = .ihlal := by
  simp [gc34IfadeUcluTest, Hukum.sinif]

theorem gc34_gereklilik_acik_doku_korunur :
    (gc34IfadeUcluTest true true true).sinif = .belirsiz := by
  decide

theorem gc34_uclu_test_tamam_saglandi :
    (gc34IfadeUcluTest true true false).sinif = .saglandi := by
  decide

/-! ## 3. UN HRC Individual Views (OP-ICCPR Art. 5 & GC No. 33) -/

def opBireyselBasvuruKabul
    (tarafDevlet anonim baskaMercideDerdest : Bool)
    (icHukukTukendi : Option Bool)
    (makulOlmayanUzama : Bool) : Hukum :=
  if !tarafDevlet || anonim || baskaMercideDerdest then
    .ihlal ["OP-ICCPR m.1/3/5(2)(a): Taraf devlet, anonimlik veya derdestlik engeli"]
  else
    match icHukukTukendi with
    | none => .belirsiz .eksikOlgu ["OP-ICCPR m.5(2)(b): İç hukuk yollarının tüketilmesi olgusu eksik"]
    | some false =>
      if makulOlmayanUzama then
        .saglandi ["OP-ICCPR m.5(2)(b): Makul olmayan uzama istisnası ile kabul edilebilir"]
      else
        .ihlal ["OP-ICCPR m.5(2)(b): İç hukuk yolları tüketilmemiş"]
    | some true =>
      .saglandi ["OP-ICCPR bireysel başvuru kabul edilebilirlik şartları sağlandı"]

theorem op_anonim_red (t d : Bool) (ih : Option Bool) (u : Bool) :
    (opBireyselBasvuruKabul t true d ih u).sinif = .ihlal := by
  simp [opBireyselBasvuruKabul, Hukum.sinif]

theorem op_derdestlik_red (t a : Bool) (ih : Option Bool) (u : Bool) :
    (opBireyselBasvuruKabul t a true ih u).sinif = .ihlal := by
  simp [opBireyselBasvuruKabul, Hukum.sinif]

theorem op_eksik_olgu_belirsiz (u : Bool) :
    (opBireyselBasvuruKabul true false false none u).sinif = .belirsiz := by
  simp [opBireyselBasvuruKabul, Hukum.sinif]

theorem op_makul_olmayan_uzama_istisnasi :
    (opBireyselBasvuruKabul true false false (some false) true).sinif = .saglandi := by
  decide

def hrcTakipSuresi180Gun (gecenGun : Nat) : Hukum :=
  if gecenGun ≤ 180 then
    .saglandi ["HRC Views: 180 günlük takip raporu süresi içinde"]
  else
    .ihlal ["HRC Views: 180 günlük takip raporu süresi aşıldı"]

theorem hrc_takip_180_gun_icinde_saglandi (g : Nat) (hg : g ≤ 180) :
    (hrcTakipSuresi180Gun g).sinif = .saglandi := by
  simp [hrcTakipSuresi180Gun, hg, Hukum.sinif]

theorem hrc_takip_181_gun_ihlal (g : Nat) (hg : 180 < g) :
    (hrcTakipSuresi180Gun g).sinif = .ihlal := by
  have hnot : ¬ (g ≤ 180) := Nat.not_le.2 hg
  simp [hrcTakipSuresi180Gun, hnot, Hukum.sinif]

inductive UluslararasiKararNiteligi where
  | baglayiciYargiKarari          -- ECHR Art. 46 legally binding judgment
  | otoritatifAntlasmaOrganiGorusu -- UN HRC Views (GC No. 33 para. 11-15)
  deriving DecidableEq, Repr, Inhabited

def kararNiteligi (aihsMahkemesiMi : Bool) : UluslararasiKararNiteligi :=
  if aihsMahkemesiMi then .baglayiciYargiKarari else .otoritatifAntlasmaOrganiGorusu

theorem ecthr_art46_vs_hrc_views_distinct :
    kararNiteligi true ≠ kararNiteligi false := by
  decide

/-! ## 4. UN HRC Concluding Observations (ICCPR Art. 40 Follow-up Grades A-E) -/

inductive TakipNotu where
  | A | B | C | D | E
  deriving DecidableEq, Repr, Inhabited

def takipSkoru : TakipNotu → Nat
  | .A => 4
  | .B => 3
  | .C => 2
  | .D => 1
  | .E => 0

def sonucGozlemiDegerlendir : TakipNotu → Hukum
  | .A => .saglandi ["Sonuç Gözlemi Not A: Tatmin edici uygulama"]
  | .B => .belirsiz .acikDoku ["Sonuç Gözlemi Not B: Kısmi / ek bilgi gerektiren uygulama"]
  | .C => .ihlal ["Sonuç Gözlemi Not C: Yanıt tavsiye ile örtüşmüyor"]
  | .D => .ihlal ["Sonuç Gözlemi Not D: İş birliği eksikliği / yanıt yok"]
  | .E => .ihlal ["Sonuç Gözlemi Not E: Tavsiyeye aykırı önlem"]

theorem sonuc_gozlemi_A_saglandi : (sonucGozlemiDegerlendir .A).sinif = .saglandi := by decide
theorem sonuc_gozlemi_B_acik_doku : (sonucGozlemiDegerlendir .B).sinif = .belirsiz := by decide
theorem sonuc_gozlemi_E_ihlal : (sonucGozlemiDegerlendir .E).sinif = .ihlal := by decide
theorem takip_skoru_A_ustun_E : takipSkoru .A > takipSkoru .E := by decide

/-! ## 5. Regional ECHR Multi-Article Core (Art. 35 Protocol 15, Arts. 8-11, Art. 46) & Domestic Bridge -/

/-- Protocol No. 15 tightened ECHR Art. 35(1) time limit from 6 months (180d) to 4 months (120d) on 2022-02-01. -/
def aihsM35SureSiniriGun (tarihYYYYMMDD : Nat) : Nat :=
  if tarihYYYYMMDD < 20220201 then 180 else 120

theorem protocol15_before_2022_180 : aihsM35SureSiniriGun 20211231 = 180 := by decide
theorem protocol15_from_2022_120 : aihsM35SureSiniriGun 20220201 = 120 := by decide

theorem protocol15_strictly_tightens (t1 t2 : Nat) (h1 : t1 < 20220201) (h2 : 20220201 ≤ t2) :
    aihsM35SureSiniriGun t2 < aihsM35SureSiniriGun t1 := by
  have hn : ¬ (t2 < 20220201) := Nat.not_lt.2 h2
  simp [aihsM35SureSiniriGun, h1, hn]

def aihsM35KabulEdilebilirlik
    (icHukukTukendi : Option Bool)
    (gunFarki tarihYYYYMMDD : Nat)
    (baskaMercideDerdest : Bool) : Hukum :=
  if baskaMercideDerdest then
    .ihlal ["AİHS m.35/2(b): Başka bir uluslararası usule sunulmuş derdest başvuru"]
  else
    match icHukukTukendi with
    | none => .belirsiz .eksikOlgu ["AİHS m.35/1: İç hukuk yollarının tüketildiği belirsiz"]
    | some false => .ihlal ["AİHS m.35/1: İç hukuk yolları tüketilmemiş"]
    | some true =>
      if gunFarki > aihsM35SureSiniriGun tarihYYYYMMDD then
        .ihlal ["AİHS m.35/1 (Protokol 15): Başvuru süresi aşılmış"]
      else
        .saglandi ["AİHS m.35 kabul edilebilirlik şartları sağlandı"]

theorem aihs_m35_eksik_olgu_belirsiz (g t : Nat) :
    (aihsM35KabulEdilebilirlik none g t false).sinif = .belirsiz := by
  simp [aihsM35KabulEdilebilirlik, Hukum.sinif]

theorem aihs_m35_protocol15_150_gun_red :
    (aihsM35KabulEdilebilirlik (some true) 150 20220201 false).sinif = .ihlal := by
  decide

theorem aihs_m35_derdestlik_red (ih : Option Bool) (g t : Nat) :
    (aihsM35KabulEdilebilirlik ih g t true).sinif = .ihlal := by
  simp [aihsM35KabulEdilebilirlik, Hukum.sinif]

/-- Mutual lis pendens exclusion across UN HRC Optional Protocol and ECHR Art. 35(2)(b). -/
theorem inter_regime_lis_pendens_mutex
    (ih : Option Bool) (g t : Nat) (u : Bool) :
    (opBireyselBasvuruKabul true false true ih u).sinif = .ihlal ∧
    (aihsM35KabulEdilebilirlik ih g t true).sinif = .ihlal := by
  exact ⟨op_derdestlik_red true false ih u, aihs_m35_derdestlik_red ih g t⟩

/-- ECHR Arts. 8-11 shared three-part interference test (legality, legitimate aim, necessity). -/
def aihsM8_11MudahaleTesti (kanunlaOngorulmus mesruAmac orantililikTakdiri : Bool) : Hukum :=
  if !kanunlaOngorulmus then
    .ihlal ["AİHS m.8-11: Kanunla öngörülme şartı sağlanmadı"]
  else if !mesruAmac then
    .ihlal ["AİHS m.8-11: Meşru amaç şartı sağlanmadı"]
  else if orantililikTakdiri then
    .belirsiz .acikDoku ["AİHS m.8-11: Demokratik toplumda gereklilik ve orantılılık açık dokudadır"]
  else
    .saglandi ["AİHS m.8-11 müdahale şartları sağlandı"]

theorem aihs_m8_11_ve_gc34_izomorf (k m o : Bool) :
    (aihsM8_11MudahaleTesti k m o).sinif = (gc34IfadeUcluTest k m o).sinif := by
  cases k <;> cases m <;> cases o <;> decide

theorem aihs_m8_11_orantililik_acik_doku :
    (aihsM8_11MudahaleTesti true true true).sinif = .belirsiz := by
  decide

/-- Bridges ECHR Art. 46 final judgment into Turkish CMK m.311/1-f & HMK m.375/1-i 1-year (365d) retrial. -/
def aihsM46IcHukukKoprusu (kesinlesmisIhlal : Option Bool) (yargilamaYenilemeGun : Nat) : Hukum :=
  match kesinlesmisIhlal with
  | none => .belirsiz .eksikOlgu ["AİHS m.46: AİHM kararının kesinleşme durumu belirsiz"]
  | some false => .ihlal ["AİHS m.46: Kesinleşmiş ihlal kararı bulunmuyor"]
  | some true =>
    if yargilamaYenilemeGun ≤ 365 then
      .saglandi ["CMK m.311/1-f / HMK m.375/1-i: 1 yıllık yargılamanın yenilenmesi süresi içinde"]
    else
      .ihlal ["CMK m.311/1-f / HMK m.375/1-i: 1 yıllık yargılamanın yenilenmesi süresi aşılmış"]

theorem aihs_m46_kesinlesmemis_belirsiz (g : Nat) :
    (aihsM46IcHukukKoprusu none g).sinif = .belirsiz := by
  simp [aihsM46IcHukukKoprusu, Hukum.sinif]

theorem aihs_m46_365_gun_icinde_yenileme_saglandi (g : Nat) (hg : g ≤ 365) :
    (aihsM46IcHukukKoprusu (some true) g).sinif = .saglandi := by
  simp [aihsM46IcHukukKoprusu, hg, Hukum.sinif]

theorem aihs_m46_365_gun_asimi_ihlal (g : Nat) (hg : 365 < g) :
    (aihsM46IcHukukKoprusu (some true) g).sinif = .ihlal := by
  have hnot : ¬ (g ≤ 365) := Nat.not_le.2 hg
  simp [aihsM46IcHukukKoprusu, hnot, Hukum.sinif]

/-! ## 6. Bilingual TR <-> EN Constitutional & Treaty Concordance (`multilingual`) -/

structure CiftDilliNormEslesmesi where
  trMadde : String
  enTreaty : String
  ortakDokunulmaz : Bool
  deriving DecidableEq, Repr, Inhabited

def trEnAnayasaAntlasmaUyum : List CiftDilliNormEslesmesi :=
  [ ⟨"1982 Anayasası m.15/2", "ECHR Art. 15(2) / ICCPR Art. 4(2)", true⟩
  , ⟨"1982 Anayasası m.90/5", "ECHR Art. 46(1)", true⟩
  , ⟨"1982 Anayasası m.148/3", "ECHR Art. 35(1)", false⟩
  , ⟨"1982 Anayasası m.26", "ECHR Art. 10 / ICCPR GC No. 34", false⟩
  ]

theorem tr_en_cift_dilli_eslesme_bos_degil :
    trEnAnayasaAntlasmaUyum.length = 4 := by decide

theorem tr_en_cift_dilli_uyum_tam :
    trEnAnayasaAntlasmaUyum.all (fun x => !x.trMadde.isEmpty && !x.enTreaty.isEmpty) = true := by decide

end TrLaw.Acts.HumanRightsTreatyBody
