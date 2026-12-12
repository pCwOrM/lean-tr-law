import TrLaw

/-!
# TrLaw.Eval: Deterministic Executable Differential Evaluator (52 Golden Vectors)

Copyright 2026 ITouch Systems (Cukurova University Technopark).
Licensed under the Apache License, Version 2.0.

Outputs a deterministic JSON array of 52 golden test vectors across all statutory
and logic modules so `tools/verify_golden.py` can verify exact Lean-vs-Python parity.
-/

open TrLaw.Logic
open TrLaw.Acts.AnayasaM90AIHS
open TrLaw.Acts.IsKanunu4857
open TrLaw.Acts.TBK6098
open TrLaw.Acts.TTK6102
open TrLaw.Acts.VUK213KDV3065
open TrLaw.Acts.FSEK5846TKHK6502

def sinifStr : HukumSinifi → String
  | .saglandi => "saglandi"
  | .ihlal => "ihlal"
  | .belirsiz => "belirsiz"
  | .catisma => "catisma"

def eserDurumStr : EserKorumaDurumu → String
  | .serbestResmiMevzuat => "serbestResmiMevzuat"
  | .korumaAltinda => "korumaAltinda"
  | .kamuMaliSureDoldu => "kamuMaliSureDoldu"

def vec (id mod out : String) : String :=
  "{\"id\":\"" ++ id ++ "\",\"module\":\"" ++ mod ++ "\",\"output\":\"" ++ out ++ "\"}"

def allVectors : List String :=
  [ -- OpenTexture (6)
    vec "ot_01" "OpenTexture" (sinifStr (Hukum.ve (.saglandi ["a"]) (.belirsiz .acikDoku ["b"])).sinif)
  , vec "ot_02" "OpenTexture" (sinifStr (Hukum.ve (.ihlal ["a"]) (.belirsiz .acikDoku ["b"])).sinif)
  , vec "ot_03" "OpenTexture" (sinifStr (Hukum.ve (.catisma ["a"]) (.saglandi ["b"])).sinif)
  , vec "ot_04" "OpenTexture" (sinifStr (Hukum.veya (.saglandi ["a"]) (.belirsiz .eksikOlgu ["b"])).sinif)
  , vec "ot_05" "OpenTexture" (sinifStr (Hukum.veya (.belirsiz .acikDoku ["a"]) (.ihlal ["b"])).sinif)
  , vec "ot_06" "OpenTexture" (sinifStr (Hukum.degil (.belirsiz .acikDoku ["a"])).sinif)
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
  ]

def main : IO Unit := do
  let body := String.intercalate "," allVectors
  IO.println ("{\"vectors\":[" ++ body ++ "]}")