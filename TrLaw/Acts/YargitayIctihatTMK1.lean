import TrLaw.Logic.Hierarchy
import TrLaw.Logic.OpenTexture
import TrLaw.Struct.Basic

/-!
# TrLaw.Acts.YargitayIctihatTMK1: Yargıtay YİBK / HGK / CGK & Statutory Gap-Filling

Copyright 2026 ITouch Systems (Cukurova University Technopark).
Licensed under the Apache License, Version 2.0.

Formalizes Turkish Court of Cassation (Yargıtay) precedent tiers at the statutory level:
- **YİBK** (İçtihadı Birleştirme Kararları, Law No. 2797 Art. 45/5): generally binding.
- **HGK** (Hukuk Genel Kurulu, TMK Art. 1 & HMK Art. 373/5): fills civil-law gaps and binds on resistance (*direnme*).
- **CGK** (Ceza Genel Kurulu, CMK Art. 307/5 & TCK Art. 2/3): binds on criminal resistance while strictly respecting the ban on creating crimes or penalties by analogy.
-/

namespace TrLaw.Acts.YargitayIctihatTMK1

open TrLaw.Logic
open TrLaw.Struct

/-! ## 1. Structural Anchors & Cross-References -/

def tmkM1 : Madde :=
  { kanunNo := "4721", id := "1", durum := .yururlukte
    altBirimler := [("1", .yururlukte), ("2", .yururlukte), ("3", .yururlukte)]
    alinti := "TMK m.1: Kanun boşluğunda örf-adet, hakim hukuku ve bilimsel görüşlerle içtihatlardan yararlanma." }

def yargitayM45 : Madde :=
  { kanunNo := "2797", id := "45", durum := .yururlukte
    altBirimler := [("5", .yururlukte)]
    alinti := "2797 s.K. m.45/5: İçtihadı birleştirme kararları Yargıtay ve diğer adli yargı mercilerini bağlar." }

def hmkM373 : Madde :=
  { kanunNo := "6100", id := "373", durum := .yururlukte
    altBirimler := [("5", .yururlukte)]
    alinti := "HMK m.373/5: Hukuk Genel Kurulu kararına uyulması zorunludur." }

def cmkM307 : Madde :=
  { kanunNo := "5271", id := "307", durum := .yururlukte
    altBirimler := [("5", .yururlukte)]
    alinti := "CMK m.307/5: Yargıtay Ceza Genel Kurulu kararına karşı direnilemez." }

def tckM2 : Madde :=
  { kanunNo := "5237", id := "2", durum := .yururlukte
    altBirimler := [("3", .yururlukte)]
    alinti := "TCK m.2/3: Suç ve ceza içeren hükümlerin uygulanmasında kıyas yapılamaz." }

def yargitayIctihatRefs : List Atif :=
  [ { kaynak := { madde := tmkM1, yol := "3", idx := some 2 }
      hedef  := { madde := yargitayM45, yol := "5", idx := some 0 }
      alinti := "TMK m.1/3 yargısal içtihatlardan yararlanma ilkesi ile 2797 s.K. m.45/5 YİBK bağlayıcılığı." }
  , { kaynak := { madde := hmkM373, yol := "5", idx := some 0 }
      hedef  := { madde := tmkM1, yol := "2", idx := some 1 }
      alinti := "HMK m.373/5 HGK direnme kesinliği ve TMK m.1/2 boşluk doldurma." }
  , { kaynak := { madde := cmkM307, yol := "5", idx := some 0 }
      hedef  := { madde := tckM2, yol := "3", idx := some 0 }
      alinti := "CMK m.307/5 CGK direnme yasağı TCK m.2/3 kıyas yasağı sınırıyla uygulanır." }
  ]

theorem yargitay_ictihat_refs_sound : yargitayIctihatRefs.all Atif.gecerli = true := by decide

theorem yargitay_ictihat_refs_expanded :
    ∀ a ∈ yargitayIctihatRefs, a.kaynak.madde.var a.kaynak.yol = true ∧ a.hedef.madde.canliMi a.hedef.yol = true :=
  Atif.tum_saglam yargitay_ictihat_refs_sound

/-! ## 2. Yargıtay Precedent Types & Binding Scope -/

inductive IctihatTuru where
  | yibk
  | hgk
  | cgk
  deriving DecidableEq, Repr, Inhabited

structure IctihatKarari where
  tur : IctihatTuru
  sonuc : Hukum
  yeniSucVeyaCezaIhdas : Bool
  direnmeKarariMi : Bool
  deriving DecidableEq, Repr, Inhabited

inductive BaglayicilikKapsami where
  | genelBaglayiciErgaOmnes
  | somutDirenmeBaglayici
  | yolGostericiIctihat
  deriving DecidableEq, Repr, Inhabited

/-- Statutory gap-filling rule (TMK m.1 + Anayasa m.38 + TCK m.2/3):
    only `.belirsiz .normBoslugu` may be filled by YİBK/HGK/CGK;
    explicit statutory outcomes and `.acikDoku` / `.eksikOlgu` remain untouched;
    no Yargıtay assembly (CGK, YİBK, or HGK) may create a new crime or penalty by analogy. -/
def kanunBosluguDoldur (kanunSonucu : Hukum) (ictihat : Option IctihatKarari) : Hukum :=
  match kanunSonucu with
  | .belirsiz .normBoslugu _ =>
    match ictihat with
    | none => kanunSonucu
    | some k =>
      if k.yeniSucVeyaCezaIhdas then
        .ihlal ["TCK m.2/3: Ceza hukukunda kıyas yoluyla yeni suç veya ceza ihdas edilemez"]
      else
        k.sonuc
  | _ => kanunSonucu

def ictihatBaglayiciligi (tur : IctihatTuru) (direnmeDosyasiMi : Bool) : BaglayicilikKapsami :=
  match tur, direnmeDosyasiMi with
  | .yibk, _ => .genelBaglayiciErgaOmnes
  | .hgk, true => .somutDirenmeBaglayici
  | .cgk, true => .somutDirenmeBaglayici
  | .hgk, false => .yolGostericiIctihat
  | .cgk, false => .yolGostericiIctihat

def direnmeKarariDenetimi (tur : IctihatTuru) (yerelMahkemeUyduMu : Bool) : Hukum :=
  let etiket := match tur with
    | .yibk => "YİBK (2797 s.K. m.45/5)"
    | .hgk  => "HGK (HMK m.373/5)"
    | .cgk  => "CGK (CMK m.307/5)"
  if yerelMahkemeUyduMu then
    .saglandi [etiket ++ ": Yerel mahkeme genel kurul kararına uydu"]
  else
    .ihlal [etiket ++ ": Direnme sonrası genel kurul kararına uyulması zorunludur"]

/-! ## 3. Core Doctrinal & Constitutional Guard Theorems -/

theorem acik_kanun_ihlal_ictihatla_bozulamaz (gs : List String) (ict : Option IctihatKarari) :
    kanunBosluguDoldur (.ihlal gs) ict = .ihlal gs := by
  rfl

theorem acik_kanun_saglandi_ictihatla_bozulamaz (gs : List String) (ict : Option IctihatKarari) :
    kanunBosluguDoldur (.saglandi gs) ict = .saglandi gs := by
  rfl

theorem acik_doku_takdiri_ictihatla_kapatilmaz (gs : List String) (ict : Option IctihatKarari) :
    kanunBosluguDoldur (.belirsiz .acikDoku gs) ict = .belirsiz .acikDoku gs := by
  rfl

theorem ictihat_yoksa_bosluk_kalir (gs : List String) :
    kanunBosluguDoldur (.belirsiz .normBoslugu gs) none = .belirsiz .normBoslugu gs := by
  rfl

theorem hgk_kanun_boslugunu_doldurur (gs : List String) (h : Hukum) (d : Bool) :
    kanunBosluguDoldur (.belirsiz .normBoslugu gs) (some ⟨.hgk, h, false, d⟩) = h := by
  rfl

theorem cgk_kanun_boslugunu_doldurur (gs : List String) (h : Hukum) (d : Bool) :
    kanunBosluguDoldur (.belirsiz .normBoslugu gs) (some ⟨.cgk, h, false, d⟩) = h := by
  rfl

theorem yibk_kanun_boslugunu_doldurur (gs : List String) (h : Hukum) (d : Bool) :
    kanunBosluguDoldur (.belirsiz .normBoslugu gs) (some ⟨.yibk, h, false, d⟩) = h := by
  rfl

theorem cgk_kiyasla_yeni_suc_ihdas_edemez (gs : List String) (h : Hukum) (d : Bool) :
    (kanunBosluguDoldur (.belirsiz .normBoslugu gs) (some ⟨.cgk, h, true, d⟩)).sinif = .ihlal := by
  rfl

theorem tum_ictihat_turleri_tck_m2_kiyas_yasagina_tabi (gs : List String) (k : IctihatKarari)
    (hk : k.yeniSucVeyaCezaIhdas = true) :
    (kanunBosluguDoldur (.belirsiz .normBoslugu gs) (some k)).sinif = .ihlal := by
  simp [kanunBosluguDoldur, hk, Hukum.sinif]

theorem yibk_her_zaman_genel_baglayici (d : Bool) :
    ictihatBaglayiciligi .yibk d = .genelBaglayiciErgaOmnes := by
  rfl

theorem hgk_direnmede_kesin_baglayici :
    ictihatBaglayiciligi .hgk true = .somutDirenmeBaglayici := by
  decide

theorem cgk_direnmede_kesin_baglayici :
    ictihatBaglayiciligi .cgk true = .somutDirenmeBaglayici := by
  decide

theorem hgk_genel_dosyada_yol_gosterici :
    ictihatBaglayiciligi .hgk false = .yolGostericiIctihat := by
  decide

theorem direnme_uyma_zorunlu_uymama_ihlal (t : IctihatTuru) :
    (direnmeKarariDenetimi t false).sinif = .ihlal := by
  cases t <;> rfl

theorem direnme_uyma_saglandi (t : IctihatTuru) :
    (direnmeKarariDenetimi t true).sinif = .saglandi := by
  cases t <;> rfl

end TrLaw.Acts.YargitayIctihatTMK1
