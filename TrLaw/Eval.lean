import TrLaw

/-!
# TrLaw.Eval: Deterministic Executable Differential Evaluator (373 Golden Vectors)

Copyright 2026 ITouch Systems (Cukurova University Technopark).
Licensed under the Apache License, Version 2.0.

Outputs a deterministic JSON array of 373 golden test vectors across all statutory
and logic modules so `tools/verify_golden.py` can verify exact Lean-vs-Python parity.
-/

open TrLaw.Logic
open TrLaw.Struct
open TrLaw.Acts.AnayasaM90AIHS
open TrLaw.Acts.HumanRightsTreatyBody
open TrLaw.Acts.YargitayIctihatTMK1
open TrLaw.Acts.IsKanunu4857
open TrLaw.Acts.TBK6098
open TrLaw.Acts.TTK6102
open TrLaw.Acts.TTK6102Deniz
open TrLaw.Acts.VUK213KDV3065
open TrLaw.Acts.FSEK5846TKHK6502
open TrLaw.Logic.AlgebraicLaw
open TrLaw.Acts.TMK4721Miras
open TrLaw.Acts.TCK7LeheKanun
open TrLaw.Acts.AnayasaReplay
open TrLaw.Acts.SurelerHMK6100

def sinifStr : HukumSinifi → String
  | .saglandi => "saglandi"
  | .ihlal => "ihlal"
  | .belirsiz => "belirsiz"
  | .catisma => "catisma"

def sebepStr : Hukum → String
  | .belirsiz .eksikOlgu _ => "eksikOlgu"
  | .belirsiz .acikDoku _ => "acikDoku"
  | .belirsiz .normBoslugu _ => "normBoslugu"
  | h => sinifStr h.sinif

def eserDurumStr : EserKorumaDurumu → String
  | .serbestResmiMevzuat => "serbestResmiMevzuat"
  | .korumaAltinda => "korumaAltinda"
  | .kamuMaliSureDoldu => "kamuMaliSureDoldu"

def vec (id mod out : String) : String :=
  "{\"id\":\"" ++ id ++ "\",\"module\":\"" ++ mod ++ "\",\"output\":\"" ++ out ++ "\"}"

def allVectors : List String :=
  [ -- OpenTexture (8)
    vec "ot_01" "OpenTexture" (sinifStr (Hukum.ve (.saglandi ["a"]) (.belirsiz .acikDoku ["b"])).sinif)
  , vec "ot_02" "OpenTexture" (sinifStr (Hukum.ve (.ihlal ["a"]) (.belirsiz .acikDoku ["b"])).sinif)
  , vec "ot_03" "OpenTexture" (sinifStr (Hukum.ve (.catisma ["a"]) (.saglandi ["b"])).sinif)
  , vec "ot_04" "OpenTexture" (sinifStr (Hukum.veya (.saglandi ["a"]) (.belirsiz .eksikOlgu ["b"])).sinif)
  , vec "ot_05" "OpenTexture" (sinifStr (Hukum.veya (.belirsiz .acikDoku ["a"]) (.ihlal ["b"])).sinif)
  , vec "ot_06" "OpenTexture" (sinifStr (Hukum.degil (.belirsiz .acikDoku ["a"])).sinif)
  , vec "ot_07" "OpenTexture" (sebepStr (Hukum.yorumUzayiDegerlendir [()] (fun _ => m148BireyselBasvuru none 10 false)))
  , vec "ot_08" "OpenTexture" (sebepStr (Hukum.yorumUzayiDegerlendir [()] (fun _ => m148BireyselBasvuru (some true) 30 true)))
  , vec "ot_09" "OpenTexture" (sebepStr (Hukum.ve (.belirsiz .eksikOlgu ["a"]) (.belirsiz .acikDoku ["b"])))
  , vec "ot_10" "OpenTexture" (sebepStr (Hukum.ve (.belirsiz .acikDoku ["b"]) (.belirsiz .eksikOlgu ["a"])))
  , vec "ot_11" "OpenTexture" (sebepStr (Hukum.veya (.belirsiz .normBoslugu ["a"]) (.belirsiz .eksikOlgu ["b"])))
  , vec "ot_12" "OpenTexture" (sebepStr (Hukum.veya (.belirsiz .eksikOlgu ["b"]) (.belirsiz .normBoslugu ["a"])))
    -- Hierarchy & AYM (4)
  , vec "hi_01" "Hierarchy" (toString (decide (NormRank.anayasa.level > NormRank.ay90InsanHaklari.level)))
  , vec "hi_02" "Hierarchy" (toString (decide (NormRank.ay90InsanHaklari.level > NormRank.kanunVeOhalCBK.level)))
  , vec "aym_01" "Anayasa1982" (toString (TrLaw.Acts.Anayasa1982.annulledProvision.inForceOn 1269))
  , vec "aym_02" "Anayasa1982" (toString (TrLaw.Acts.Anayasa1982.annulledProvision.inForceOn 1270))
    -- AnayasaM90AIHS (7)
  , vec "m90_01" "AnayasaM90AIHS" (toString (ortakMutlakCekirdek .yasamHakki))
  , vec "m90_02" "AnayasaM90AIHS" (toString (ortakMutlakCekirdek .ifadeOzgurlugu))
  , vec "m90_03" "AnayasaM90AIHS" (sinifStr (m148BireyselBasvuru none 10 false).sinif)
  , vec "m90_04" "AnayasaM90AIHS" (sinifStr (m148BireyselBasvuru (some false) 10 false).sinif)
  , vec "m90_05" "AnayasaM90AIHS" (sinifStr (m148BireyselBasvuru (some true) 31 false).sinif)
  , vec "m90_06" "AnayasaM90AIHS" (sinifStr (m148BireyselBasvuru (some true) 30 true).sinif)
  , vec "m90_07" "AnayasaM90AIHS" (sinifStr (m148BireyselBasvuru (some true) 30 false).sinif)
    -- IsKanunu4857 (10)
  , vec "isk_01" "IsKanunu4857" (toString (ihbarSuresiGun 5))
  , vec "isk_02" "IsKanunu4857" (toString (ihbarSuresiGun 6))
  , vec "isk_03" "IsKanunu4857" (toString (ihbarSuresiGun 18))
  , vec "isk_04" "IsKanunu4857" (toString (ihbarSuresiGun 36))
  , vec "isk_05" "IsKanunu4857" (toString (yillikIzinGun 0 25 false))
  , vec "isk_06" "IsKanunu4857" (toString (yillikIzinGun 2 50 false))
  , vec "isk_07" "IsKanunu4857" (toString (yillikIzinGun 15 40 true))
  , vec "isk_08" "IsKanunu4857" (toString (fazlaCalismaKatsayi.applyToNat 200))
  , vec "isk_09" "IsKanunu4857" (toString (kidemTazminati 5 60000 41828))
  , vec "isk_10" "IsKanunu4857" (sinifStr (hakliFesihDegerlendir 6 100 true).sinif)
    -- TBK6098 (6)
  , vec "tbk_01" "TBK6098" (toString (kiraArtisUygula 10000 ⟨60, 100, by decide⟩ ⟨45, 100, by decide⟩))
  , vec "tbk_02" "TBK6098" (toString (kiraArtisUygula 10000 ⟨25, 100, by decide⟩ ⟨45, 100, by decide⟩))
  , vec "tbk_03" "TBK6098" (sinifStr (gabinDegerlendir 1 5 true).sinif)
  , vec "tbk_04" "TBK6098" (sinifStr (gabinDegerlendir 2 3 false).sinif)
  , vec "tbk_05" "TBK6098" (toString (muteselsilRucu 1000 350))
  , vec "tbk_06" "TBK6098" (toString (muteselsilRucu 300 350))
    -- TTK6102 (7)
  , vec "ttk_01" "TTK6102" (toString (nisapSaglandiMi 250 1000 nisapIlk_1_4))
  , vec "ttk_02" "TTK6102" (toString (nisapSaglandiMi 249 1000 nisapIlk_1_4))
  , vec "ttk_03" "TTK6102" (toString (denizTasiyiciTavanCentiSDR 10 2000))
  , vec "ttk_04" "TTK6102" (toString (denizTasiyiciTavanCentiSDR 1 500))
  , vec "ttk_05" "TTK6102" (toString (denizSorumlulukHesapla 900000 10 2000))
  , vec "ttk_06" "TTK6102" (sinifStr (catmaDegerlendir 1 true).sinif)
  , vec "ttk_07" "TTK6102" (sinifStr (catmaDegerlendir 2 false).sinif)
    -- VUK213KDV3065 (6)
  , vec "vuk_01" "VUK213KDV3065" (toString (cezaGecBeyan_1_2.applyToNat 10000))
  , vec "vuk_02" "VUK213KDV3065" (toString (cezaKacakcilik_3_1.applyToNat 10000))
  , vec "kdv_01" "VUK213KDV3065" (toString (kdvHesapla 1000 kdvIndirimli1))
  , vec "kdv_02" "VUK213KDV3065" (toString (kdvHesapla 1000 kdvIndirimli10))
  , vec "kdv_03" "VUK213KDV3065" (toString (kdvHesapla 1000 kdvGenel20))
  , vec "kdv_04" "VUK213KDV3065" (toString (brutTutar 1000 kdvGenel20))
    -- FSEK5846TKHK6502 (6)
  , vec "fsek_01" "FSEK5846TKHK6502" (eserDurumStr (fsekKorumaDurumu true 5))
  , vec "fsek_02" "FSEK5846TKHK6502" (eserDurumStr (fsekKorumaDurumu false 70))
  , vec "fsek_03" "FSEK5846TKHK6502" (eserDurumStr (fsekKorumaDurumu false 71))
  , vec "tkhk_01" "FSEK5846TKHK6502" (sinifStr (caymaHakkiDegerlendir true 14).sinif)
  , vec "tkhk_02" "FSEK5846TKHK6502" (sinifStr (caymaHakkiDegerlendir true 15).sinif)
  , vec "tkhk_03" "FSEK5846TKHK6502" (sinifStr (caymaHakkiDegerlendir false 365).sinif)
    -- AlgebraicLaw (4)
  , vec "alg_01" "AlgebraicLaw" (toString (zmod9 12))
  , vec "alg_02" "AlgebraicLaw" (toString (decide (ideal3 27)))
  , vec "alg_03" "AlgebraicLaw" (toString (decide (ratEquiv ⟨2, 4, by decide⟩ ⟨1, 2, by decide⟩)))
  , vec "alg_04" "AlgebraicLaw" (toString (kademe4 6 18 36 14 28 42 56 20))
    -- TMK4721Miras (6)
  , vec "tmk_01" "TMK4721Miras" (toString ((esMirasPayi .birinciAltsoy).applyToNat 800000))
  , vec "tmk_02" "TMK4721Miras" (toString ((zumreMirasPayi .birinciAltsoy).applyToNat 800000))
  , vec "tmk_03" "TMK4721Miras" (toString ((sakliPayOrani .birinciAltsoy).applyToNat 800000))
  , vec "tmk_04" "TMK4721Miras" (toString (tasarrufUstSiniri 800000 .birinciAltsoy))
  , vec "tmk_05" "TMK4721Miras" (toString (tenkisHesapla 800000 450000 .birinciAltsoy))
  , vec "tmk_06" "TMK4721Miras" (toString (tenkisHesapla 800000 250000 .birinciAltsoy))
    -- TCK7LeheKanun (4)
  , vec "tck7_01" "TCK7LeheKanun" (toString (leheCeza2 24 36))
  , vec "tck7_02" "TCK7LeheKanun" (toString (leheCezaZincir 36 [24, 18, 30]))
  , vec "tck7_03" "TCK7LeheKanun" (toString (uygulanacakCeza true 24 12))
  , vec "tck7_04" "TCK7LeheKanun" (sinifStr (infazRejimiDegerlendir false 24 12 18 false).sinif)
    -- AnayasaReplay (3)
  , vec "rep_01" "AnayasaReplay" (toString (anayasaKurumAktifMi .ay90_5AndlasmaUstunlugu 20000101))
  , vec "rep_02" "AnayasaReplay" (toString (anayasaKurumAktifMi .ay90_5AndlasmaUstunlugu 20040522))
  , vec "rep_03" "AnayasaReplay" (toString (anayasaKurumAktifMi .cbkNormHiyerarsisi 20261212))
    -- SurelerHMK6100 (3)
  , vec "hmk_01" "SurelerHMK6100" (toString (ilkIsGunu 302 10))
  , vec "hmk_02" "SurelerHMK6100" (toString (ilkIsGunu 139 10))
  , vec "hmk_03" "SurelerHMK6100" (toString (hmkSureSonu 232 10 true))
    -- HumanRightsTreatyBody (12)
  , vec "tb_01" "HumanRightsTreatyBody" (toString (gc29MutlakCekirdek .adilYargilanma))
  , vec "tb_02" "HumanRightsTreatyBody" (sinifStr (gc29OhalDenetimi .ifadeOzgurlugu true false false false).sinif)
  , vec "tb_03" "HumanRightsTreatyBody" (sinifStr (gc32AdilYargilanma true false true).sinif)
  , vec "tb_04" "HumanRightsTreatyBody" (sinifStr (gc34FikirOzgurlugu true true).sinif)
  , vec "tb_05" "HumanRightsTreatyBody" (sinifStr (gc34IfadeUcluTest true true true).sinif)
  , vec "tb_06" "HumanRightsTreatyBody" (sinifStr (opBireyselBasvuruKabul true false false (some false) true).sinif)
  , vec "tb_07" "HumanRightsTreatyBody" (sinifStr (hrcTakipSuresi180Gun 181).sinif)
  , vec "tb_08" "HumanRightsTreatyBody" (sinifStr (sonucGozlemiDegerlendir .A).sinif)
  , vec "tb_09" "HumanRightsTreatyBody" (sinifStr (sonucGozlemiDegerlendir .B).sinif)
  , vec "tb_10" "HumanRightsTreatyBody" (toString (aihsM35SureSiniriGun 20220201))
  , vec "tb_11" "HumanRightsTreatyBody" (sinifStr (aihsM35KabulEdilebilirlik (some true) 150 20220201 false).sinif)
  , vec "tb_12" "HumanRightsTreatyBody" (sinifStr (aihsM46IcHukukKoprusu (some true) 365).sinif)
    -- YargitayIctihatTMK1 (8)
  , vec "yg_01" "YargitayIctihatTMK1" (toString NormRank.yargitayHGK.level)
  , vec "yg_02" "YargitayIctihatTMK1" (toString NormRank.yargitayCGK.level)
  , vec "yg_03" "YargitayIctihatTMK1" (toString (decide (NormRank.overrides .yargitayIBK .olaganCBK)))
  , vec "yg_04" "YargitayIctihatTMK1" (sinifStr (kanunBosluguDoldur (.belirsiz .normBoslugu ["bosluk"]) (some ⟨.hgk, .saglandi ["HGK"], false, false⟩)).sinif)
  , vec "yg_05" "YargitayIctihatTMK1" (sinifStr (kanunBosluguDoldur (.belirsiz .normBoslugu ["bosluk"]) (some ⟨.cgk, .saglandi ["ceza"], true, false⟩)).sinif)
  , vec "yg_06" "YargitayIctihatTMK1" (sinifStr (kanunBosluguDoldur (.ihlal ["Kanun"]) (some ⟨.hgk, .saglandi ["HGK"], false, false⟩)).sinif)
  , vec "yg_07" "YargitayIctihatTMK1" (toString (decide (ictihatBaglayiciligi .yibk false = .genelBaglayiciErgaOmnes)))
  , vec "yg_08" "YargitayIctihatTMK1" (sinifStr (direnmeKarariDenetimi .hgk false).sinif)
  , vec "yg_09" "YargitayIctihatTMK1" (sinifStr (kanunBosluguDoldur (.belirsiz .normBoslugu ["g"]) (some ⟨.yibk, .saglandi ["x"], true, false⟩)).sinif)
  , vec "yg_10" "YargitayIctihatTMK1" (sinifStr (kanunBosluguDoldur (.belirsiz .normBoslugu ["g"]) (some ⟨.hgk, .saglandi ["x"], true, false⟩)).sinif)
  ]

def pad2 (n : Nat) : String :=
  if n < 10 then "0" ++ toString n else toString n

def ageVectors : List String :=
  (List.range 26).map fun age =>
    let afterAge :=
      if age < 12 then 0
      else if age < 15 then (36 * 1) / 2
      else if age < 18 then (36 * 2) / 3
      else 36
    let afterM62 := (afterAge * 5) / 6
    vec ("age_" ++ pad2 age) "TCK5237" (toString afterM62)

def ihbarVectors : List String :=
  (List.range 48).map fun m =>
    vec ("ihbar_" ++ pad2 m) "IsKanunu4857" (toString (ihbarSuresiGun m))

def izinVectors : List String :=
  let sens := [0, 1, 5, 6, 14, 15]
  let ages := [17, 30, 50]
  let ugs := [false, true]
  let combos := sens.flatMap fun s => ages.flatMap fun a => ugs.map fun u => (s, a, u)
  (List.range combos.length).map fun idx =>
    let (s, a, u) := combos.getD idx (0, 17, false)
    vec ("izin_" ++ pad2 idx) "IsKanunu4857" (toString (yillikIzinGun s a u))

def replayVectors : List String :=
  (List.range 45).map fun i =>
    let yr := 1982 + i
    vec ("rep_" ++ toString yr) "AnayasaReplay"
      (toString (anayasaKurumAktifMi .ay90_5AndlasmaUstunlugu (yr * 10000 + 1212)))

def m90GridVectors : List String :=
  (List.range tumM90Okumalari.length).map fun i =>
    let p := tumM90Okumalari.getD i ⟨false, false, false, false⟩
    vec ("m90grid_" ++ pad2 i) "AnayasaM90AIHS" (sinifStr (m90OkumaDegerlendir p).sinif)

def mirasVectors : List String :=
  let classes := [MirasZumresi.birinciAltsoy, .ikinciAnneBaba, .ucuncuBuyuk, .yalnizEs]
  let disps := [100000, 300000, 450000, 600000, 800000]
  let combos := classes.flatMap fun z => disps.map fun d => (z, d)
  (List.range combos.length).map fun i =>
    let (z, d) := combos.getD i (.birinciAltsoy, 100000)
    vec ("miras_" ++ pad2 i) "TMK4721Miras" (toString (tenkisHesapla 800000 d z))

def hmkVectors : List String :=
  (List.range 30).map fun i =>
    vec ("hmkb_" ++ pad2 i) "SurelerHMK6100" (toString (hmkSureSonu (210 + i) 10 true))

def tbkVectors : List String :=
  (List.range 20).map fun i =>
    let soz : TrLaw.Logic.RatTR := ⟨30 + i, 100, by decide⟩
    let tufe : TrLaw.Logic.RatTR := ⟨40, 100, by decide⟩
    vec ("tbk_" ++ pad2 i) "TBK6098" (toString (kiraArtisUygula 10000 soz tufe))

def hrExtraVectors : List String :=
  [ vec "hr_00" "HumanRightsTreatyBody" (toString (gc29MutlakCekirdek .yasamHakki))
  , vec "hr_01" "HumanRightsTreatyBody" (toString (gc29MutlakCekirdek .iskenceYasagi))
  , vec "hr_02" "HumanRightsTreatyBody" (toString (gc29MutlakCekirdek .kolelikYasagi))
  , vec "hr_03" "HumanRightsTreatyBody" (toString (gc29MutlakCekirdek .ifadeOzgurlugu))
  , vec "hr_04" "HumanRightsTreatyBody" (sinifStr (gc29OhalDenetimi .ifadeOzgurlugu true true false false).sinif)
  , vec "hr_05" "HumanRightsTreatyBody" (sinifStr (gc29OhalDenetimi .ifadeOzgurlugu true true true false).sinif)
  , vec "hr_06" "HumanRightsTreatyBody" (sinifStr (gc29OhalDenetimi .adilYargilanma true true false false).sinif)
  , vec "hr_07" "HumanRightsTreatyBody" (sinifStr (gc32AdilYargilanma false false false).sinif)
  , vec "hr_08" "HumanRightsTreatyBody" (sinifStr (gc32AdilYargilanma true true false).sinif)
  , vec "hr_09" "HumanRightsTreatyBody" (sinifStr (gc32AdilYargilanma true false false).sinif)
  , vec "hr_10" "HumanRightsTreatyBody" (sinifStr (gc34FikirOzgurlugu false true).sinif)
  , vec "hr_11" "HumanRightsTreatyBody" (sinifStr (gc34IfadeUcluTest false true false).sinif)
  , vec "hr_12" "HumanRightsTreatyBody" (sinifStr (gc34IfadeUcluTest true false false).sinif)
  , vec "hr_13" "HumanRightsTreatyBody" (sinifStr (gc34IfadeUcluTest true true false).sinif)
  , vec "hr_14" "HumanRightsTreatyBody" (sinifStr (opBireyselBasvuruKabul true false false none false).sinif)
  , vec "hr_15" "HumanRightsTreatyBody" (sinifStr (opBireyselBasvuruKabul true true false (some true) false).sinif)
  , vec "hr_16" "HumanRightsTreatyBody" (sinifStr (hrcTakipSuresi180Gun 180).sinif)
  , vec "hr_17" "HumanRightsTreatyBody" (sinifStr (sonucGozlemiDegerlendir .C).sinif)
  , vec "hr_18" "HumanRightsTreatyBody" (sinifStr (sonucGozlemiDegerlendir .D).sinif)
  , vec "hr_19" "HumanRightsTreatyBody" (sinifStr (sonucGozlemiDegerlendir .E).sinif)
  , vec "hr_20" "HumanRightsTreatyBody" (toString (aihsM35SureSiniriGun 20211231))
  , vec "hr_21" "HumanRightsTreatyBody" (sinifStr (aihsM35KabulEdilebilirlik (some true) 119 20220201 false).sinif)
  , vec "hr_22" "HumanRightsTreatyBody" (sinifStr (aihsM46IcHukukKoprusu (some true) 366).sinif)
  , vec "hr_23" "HumanRightsTreatyBody" (toString trEnAnayasaAntlasmaUyum.length)
  ]

def ygExtraVectors : List String :=
  [ vec "yg_09" "YargitayIctihatTMK1" (toString NormRank.yargitayIBK.level)
  , vec "yg_10" "YargitayIctihatTMK1" (toString (decide (NormRank.overrides .anayasa .yargitayHGK)))
  , vec "yg_11" "YargitayIctihatTMK1" (toString (decide (NormRank.overrides .yargitayCGK .olaganCBK)))
  , vec "yg_12" "YargitayIctihatTMK1" (sinifStr (kanunBosluguDoldur (.saglandi ["k"]) (some ⟨.hgk, .ihlal ["h"], false, false⟩)).sinif)
  , vec "yg_13" "YargitayIctihatTMK1" (sinifStr (kanunBosluguDoldur (.belirsiz .acikDoku ["a"]) (some ⟨.hgk, .saglandi ["h"], false, false⟩)).sinif)
  , vec "yg_14" "YargitayIctihatTMK1" (sinifStr (kanunBosluguDoldur (.belirsiz .normBoslugu ["b"]) none).sinif)
  , vec "yg_15" "YargitayIctihatTMK1" (sinifStr (kanunBosluguDoldur (.belirsiz .normBoslugu ["b"]) (some ⟨.cgk, .saglandi ["c"], false, false⟩)).sinif)
  , vec "yg_16" "YargitayIctihatTMK1" (sinifStr (kanunBosluguDoldur (.belirsiz .normBoslugu ["b"]) (some ⟨.yibk, .saglandi ["y"], false, false⟩)).sinif)
  , vec "yg_17" "YargitayIctihatTMK1" (toString (decide (ictihatBaglayiciligi .hgk true = .somutDirenmeBaglayici)))
  , vec "yg_18" "YargitayIctihatTMK1" (toString (decide (ictihatBaglayiciligi .hgk false = .yolGostericiIctihat)))
  , vec "yg_19" "YargitayIctihatTMK1" (sinifStr (direnmeKarariDenetimi .cgk true).sinif)
  , vec "yg_20" "YargitayIctihatTMK1" (sinifStr (direnmeKarariDenetimi .cgk false).sinif)
  , vec "yg_21" "Struct.Basic" (toString (siraliMaddeNoDuzenli [1, 2, 2, 3]))
  , vec "yg_22" "Struct.Basic" (toString (maddeArdisikMi (List.range' 1 36)))
  ]

def denizVectors : List String :=
  [ vec "dnz_01" "TTK6102Deniz" (toString (donatanMalvarligiLimitiSDR 1500))
  , vec "dnz_02" "TTK6102Deniz" (toString (donatanMalvarligiLimitiSDR 10000))
  , vec "dnz_03" "TTK6102Deniz" (toString (donatanMalvarligiLimitiSDR 50000))
  , vec "dnz_04" "TTK6102Deniz" (toString (donatanMalvarligiLimitiSDR 80000))
  , vec "dnz_05" "TTK6102Deniz" (toString (donatanCanLimitiSDR 10000))
  , vec "dnz_06" "TTK6102Deniz" (toString (musterekAvaryaKatki 300000 1000000 100000))
  , vec "dnz_07" "TTK6102Deniz" (toString (musterekAvaryaKatki 700000 1000000 100000))
  , vec "dnz_08" "TTK6102Deniz" (sinifStr (musterekAvaryaDegerlendir true true false).sinif)
  , vec "dnz_09" "TTK6102Deniz" (toString (denizZamanasimiYil .navlunTasima))
  , vec "dnz_10" "TTK6102Deniz" (toString (denizZamanasimiYil .catma))
  , vec "dnz_11" "TTK6102Deniz" (sinifStr (kabotajUygunluk true false).sinif)
  , vec "dnz_12" "TTK6102Deniz" (sinifStr (kabotajUygunluk true true).sinif)
  , vec "dnz_13" "TTK6102Deniz" (sinifStr (montroGecisDegerlendir .ticaretGemisi false 0 50000 0 0 false).sinif)
  , vec "dnz_14" "TTK6102Deniz" (sinifStr (montroGecisDegerlendir .savasGemisi false 15 16000 16000 10 false).sinif)
  , vec "dnz_15" "TTK6102Deniz" (sinifStr (montroGecisDegerlendir .savasGemisi false 15 10000 10000 22 false).sinif)
  , vec "dnz_16" "TTK6102Deniz" (sinifStr (montroGecisDegerlendir .savasGemisi true 8 10000 10000 10 true).sinif)
  ]

def main : IO Unit := do
  let combined :=
    allVectors ++ ageVectors ++ ihbarVectors ++ izinVectors ++ replayVectors ++
    m90GridVectors ++ mirasVectors ++ hmkVectors ++ tbkVectors ++ hrExtraVectors ++ ygExtraVectors ++ denizVectors
  let body := String.intercalate "," combined
  IO.println ("{\"vectors\":[" ++ body ++ "]}")