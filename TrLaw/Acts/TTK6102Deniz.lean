import TrLaw.Logic.OpenTexture
import TrLaw.Struct.Basic

/-!
# TrLaw.Acts.TTK6102Deniz: Turkish Maritime Trade Law (TTK Book 5), Cabotage Law No. 815 & Montreux Convention (1936)

Copyright 2026 ITouch Systems (Cukurova University Technopark).
Licensed under the Apache License, Version 2.0.

Domain review: Capt. Emrah Yurtseven (Maritime Operations & International Maritime Law).

Formalizes in pure Core Lean 4 (zero Mathlib, float-free exact integer arithmetic):
1. **TTK 6102 Art. 1328-1332 (LLMC 1976 / 1996 Protocol Tonnage Liability Limits):**
   Exact SDR ceilings for property claims and personal-injury/death claims with universal
   monotonicity, positive-floor, and exact 2x ratio theorems for all gross tonnages `gt : Nat`.
2. **TTK 6102 Art. 1272-1285 (General Average / Müşterek Avarya):**
   Exact integer pro-rata contribution conservation theorems (`contribution <= loss` and
   `shipShare + cargoShare <= loss`), plus explicit L4 `OpenTexture` boundary for determining
   whether a sacrifice was reasonable and intentional under Art. 1272.
3. **TTK 6102 Maritime Prescription Periods (Art. 1188, 1297, 1319):**
   Cargo/charter (1 year), collision (2 years), and salvage (2 years) exact ordering and expiry.
4. **Law No. 815 (Turkish Cabotage Act, Art. 1-2):**
   Exclusive Turkish-flag reservation for domestic port-to-port maritime transport and harbor
   pilotage/towage, kept distinct from open international voyages.
5. **1936 Montreux Convention Regarding the Regime of the Straits (Art. 2, 13, 14, 18, 21):**
   Peacetime merchant freedom of passage, diplomatic notice periods (8 days Black Sea riparian
   vs. 15 days non-riparian), 15,000-ton simultaneous Straits transit ceiling, 21-day / 30,000-ton
   non-riparian Black Sea limits, and explicit L4 `OpenTexture` boundary for Art. 21 imminent
   threat of war discretion.
-/

namespace TrLaw.Acts.TTK6102Deniz

open TrLaw.Logic
open TrLaw.Struct

private def mkDeniz (kanunNo id : String) (subs : List (String × Durum)) (alinti : String := "") : Madde :=
  { kanunNo := kanunNo, id := id, durum := .yururlukte, altBirimler := subs, alinti := alinti }

def ttk_m1272 := mkDeniz "6102" "1272" [("1", .yururlukte)]
  "Ortak bir deniz serüvenine atılmış olan gemiyi, yükü, diğer eşyayı ve navlunu birlikte tehdit eden bir tehlikeden onları korumak amacıyla ve makul bir hareket tarzı oluşturacak şekilde, bile bile, olağanüstü bir fedakârlık yapılması veya olağanüstü bir gidere katlanılması hâlinde, müşterek avarya hareketi var sayılır."

def ttk_m1328 := mkDeniz "6102" "1328" [("1", .yururlukte)]
  "Deniz alacaklarına karşı sorumluluğun sınırlandırılması hakkında 1976 tarihli Milletlerarası Sözleşme ve 1996 Protokolü hükümleri uygulanır."

def kabotaj_m1 := mkDeniz "815" "1" [("1", .yururlukte)]
  "Türkiye sahillerinin bir noktasından diğerine emtea ve yolcu alıp nakletmek ve sahillerde limanlar dahilinde veya beyninde cer ve kılavuzluk ve herhangi mahiyette olursa olsun bilcümle liman hidematını ifa etmek yalnız Türkiye sancağını hamil sefain ve merakibe münhasırdır."

def denizRefs : List Atif :=
  [ { kaynak := { madde := ttk_m1328, yol := "1", idx := some 0 }
      hedef  := { madde := ttk_m1272, yol := "1", idx := some 0 }
      alinti := "TTK m.1328 sorumluluk sınırları, m.1272 kapsamındaki deniz serüveni alacaklarıyla ilişkilidir." }
  ]

theorem deniz_refs_sound : denizRefs.all Atif.gecerli = true := by decide

/-! ## 1. TTK m.1328 / LLMC 1996 Protocol Tonnage Liability Limits (Exact SDR Integers) -/

/-- LLMC 1996 Protocol property-claim liability limit (in exact SDR) by ship gross tonnage (`gt`).
- `gt <= 2,000`: `1,000,000` SDR floor
- `2,001 .. 30,000`: `+ 400` SDR per GT above `2,000`
- `30,001 .. 70,000`: `+ 300` SDR per GT above `30,000`
- `> 70,000`: `+ 200` SDR per GT above `70,000` -/
def donatanMalvarligiLimitiSDR (gt : Nat) : Nat :=
  if gt ≤ 2000 then
    1000000
  else if gt ≤ 30000 then
    1000000 + (gt - 2000) * 400
  else if gt ≤ 70000 then
    1000000 + 28000 * 400 + (gt - 30000) * 300
  else
    1000000 + 28000 * 400 + 40000 * 300 + (gt - 70000) * 200

/-- LLMC 1996 Protocol loss-of-life / personal-injury liability limit (in exact SDR) by gross tonnage (`gt`).
- `gt <= 2,000`: `2,000,000` SDR floor
- `2,001 .. 30,000`: `+ 800` SDR per GT above `2,000`
- `30,001 .. 70,000`: `+ 600` SDR per GT above `30,000`
- `> 70,000`: `+ 400` SDR per GT above `70,000` -/
def donatanCanLimitiSDR (gt : Nat) : Nat :=
  if gt ≤ 2000 then
    2000000
  else if gt ≤ 30000 then
    2000000 + (gt - 2000) * 800
  else if gt ≤ 70000 then
    2000000 + 28000 * 800 + (gt - 30000) * 600
  else
    2000000 + 28000 * 800 + 40000 * 600 + (gt - 70000) * 400

theorem donatan_limit_tabani_pozitif (gt : Nat) :
    1000000 ≤ donatanMalvarligiLimitiSDR gt := by
  unfold donatanMalvarligiLimitiSDR
  split
  · omega
  · split
    · omega
    · split <;> omega

theorem donatan_limit_monoton (g1 g2 : Nat) (h : g1 ≤ g2) :
    donatanMalvarligiLimitiSDR g1 ≤ donatanMalvarligiLimitiSDR g2 := by
  unfold donatanMalvarligiLimitiSDR
  repeat (first | omega | split)

theorem donatan_can_limiti_iki_kat (gt : Nat) :
    donatanCanLimitiSDR gt = 2 * donatanMalvarligiLimitiSDR gt := by
  unfold donatanCanLimitiSDR donatanMalvarligiLimitiSDR
  split
  · omega
  · split
    · omega
    · split <;> omega

theorem donatan_can_limiti_malvarligindan_buyuk (gt : Nat) :
    donatanMalvarligiLimitiSDR gt < donatanCanLimitiSDR gt := by
  have h1 := donatan_limit_tabani_pozitif gt
  have h2 := donatan_can_limiti_iki_kat gt
  omega

/-! ## 2. TTK m.1272-1285 General Average (Müşterek Avarya) Pro-Rata Conservation & Open Texture -/

/-- Exact integer pro-rata General Average contribution: `floor(payDegeri * zarar / toplamDeger)`. -/
def musterekAvaryaKatki (payDegeri toplamDeger zarar : Nat) : Nat :=
  if toplamDeger = 0 then 0 else (payDegeri * zarar) / toplamDeger

theorem musterek_avarya_sifir_zarar (pay toplam : Nat) :
    musterekAvaryaKatki pay toplam 0 = 0 := by
  unfold musterekAvaryaKatki
  split <;> simp

theorem musterek_avarya_katki_zarari_asmaz (pay toplam zarar : Nat) (hp : pay ≤ toplam) :
    musterekAvaryaKatki pay toplam zarar ≤ zarar := by
  unfold musterekAvaryaKatki
  split
  · exact Nat.zero_le _
  · next hne =>
    have hpos : 0 < toplam := Nat.pos_of_ne_zero hne
    have hmul : pay * zarar ≤ toplam * zarar := Nat.mul_le_mul_right zarar hp
    exact (Nat.div_le_iff_le_mul_add_pred hpos).mpr (Nat.le_trans hmul (Nat.le_add_right _ _))

theorem musterek_avarya_iki_taraf_toplami_sinirli (gemi yuk zarar : Nat) :
    musterekAvaryaKatki gemi (gemi + yuk) zarar + musterekAvaryaKatki yuk (gemi + yuk) zarar ≤ zarar := by
  unfold musterekAvaryaKatki
  by_cases h0 : gemi + yuk = 0
  · simp [h0]
  · simp only [h0, ↓reduceIte]
    have hpos : 0 < gemi + yuk := Nat.pos_of_ne_zero h0
    have h1 : (gemi * zarar) / (gemi + yuk) * (gemi + yuk) ≤ gemi * zarar :=
      Nat.div_mul_le_self (gemi * zarar) (gemi + yuk)
    have h2 : (yuk * zarar) / (gemi + yuk) * (gemi + yuk) ≤ yuk * zarar :=
      Nat.div_mul_le_self (yuk * zarar) (gemi + yuk)
    have hsum :
        ((gemi * zarar) / (gemi + yuk) + (yuk * zarar) / (gemi + yuk)) * (gemi + yuk) ≤
        zarar * (gemi + yuk) := by
      rw [Nat.add_mul, Nat.mul_comm zarar (gemi + yuk), Nat.add_mul]
      exact Nat.add_le_add h1 h2
    exact Nat.le_of_mul_le_mul_right hsum hpos

/-- TTK Art. 1272 open-texture evaluation: whether a maritime sacrifice was "reasonable and intentional"
(`makulHareketBelirli = false`) lies in judicial/adjuster discretion (`.belirsiz .acikDoku`). -/
def musterekAvaryaDegerlendir (ortakTehlike olaganustuFedakarlik makulHareketBelirli : Bool) : Hukum :=
  if !ortakTehlike || !olaganustuFedakarlik then
    .ihlal ["TTK m.1272 zorunlu unsurları (ortak tehlike veya olağanüstü fedakârlık) yok"]
  else if !makulHareketBelirli then
    .belirsiz .acikDoku ["TTK m.1272 makul hareket ve kast unsuru yargısal/dispeç takdirindedir"]
  else
    .saglandi ["TTK m.1272 müşterek avarya unsurları sağlandı"]

theorem musterek_avarya_makuliyet_acik_doku :
    (musterekAvaryaDegerlendir true true false).sinif = .belirsiz ∧
    (musterekAvaryaDegerlendir true true false).sebep = some .acikDoku := by
  decide

/-! ## 3. TTK Book 5 Maritime Prescription Periods (Art. 1188, 1297, 1319) -/

inductive DenizAlacagiTuru where
  | navlunTasima  -- TTK m.1188 (1 year)
  | catma         -- TTK m.1297 (2 years)
  | kurtarma      -- TTK m.1319 (2 years)
  deriving DecidableEq, Repr, Inhabited

def denizZamanasimiYil : DenizAlacagiTuru → Nat
  | .navlunTasima => 1
  | .catma        => 2
  | .kurtarma     => 2

def denizAlacagiSuresindeMi (tur : DenizAlacagiTuru) (gecenYil : Nat) : Bool :=
  decide (gecenYil ≤ denizZamanasimiYil tur)

theorem deniz_zamanasimi_navlun_en_kisa :
    denizZamanasimiYil .navlunTasima < denizZamanasimiYil .catma ∧
    denizZamanasimiYil .catma = denizZamanasimiYil .kurtarma := by
  decide

/-! ## 4. Law No. 815 (Turkish Cabotage Act, Art. 1-2) -/

/-- Evaluates maritime carriage legality under Law No. 815 Art. 1:
domestic Turkish port-to-port carriage (`icHat = true`) is reserved exclusively to
Turkish-flagged vessels (`turkBayragi = true`). -/
def kabotajUygunluk (icHat turkBayragi : Bool) : Hukum :=
  if icHat && !turkBayragi then
    .ihlal ["815 s.K. m.1: Türkiye limanları arası kabotaj yalnızca Türk bayraklı gemilere münhasırdır"]
  else
    .saglandi ["815 s.K. kabotaj kurallarına uygun"]

theorem kabotaj_yabanci_bayrak_yasak :
    (kabotajUygunluk true false).sinif = .ihlal := by
  decide

theorem kabotaj_turk_bayrak_izinli :
    (kabotajUygunluk true true).sinif = .saglandi := by
  decide

theorem kabotaj_uluslararasi_sefer_serbest (turkBayragi : Bool) :
    (kabotajUygunluk false turkBayragi).sinif = .saglandi := by
  cases turkBayragi <;> decide

/-! ## 5. 1936 Montreux Convention Regarding the Regime of the Straits (Art. 2, 13, 14, 18, 21) -/

inductive GemiTuru where
  | ticaretGemisi
  | savasGemisi
  deriving DecidableEq, Repr, Inhabited

/-- Diplomatic prior-notice requirement (Art. 13): 8 days for Black Sea riparian states,
15 days for non-riparian states. -/
def montroBildirimGunu (karadenizKiyidasi : Bool) : Nat :=
  if karadenizKiyidasi then 8 else 15

theorem montro_bildirim_kiyidas_daha_kisa :
    montroBildirimGunu true < montroBildirimGunu false := by
  decide

/-- Evaluates Straits passage compliance under Montreux Convention Arts. 2, 13, 14, 18, 21. -/
def montroGecisDegerlendir
    (tur : GemiTuru)
    (karadenizKiyidasi : Bool)
    (bildirimGunu : Nat)
    (gecisTonaji : Nat)
    (karadenizToplamTonaj : Nat)
    (kalmaGunu : Nat)
    (savasTehdidiTakdiri : Bool) : Hukum :=
  if savasTehdidiTakdiri then
    .belirsiz .acikDoku ["Montrö m.21: Yakın savaş tehlikesi takdiri Türkiye'nin egemen değerlendirme alanındadır"]
  else
    match tur with
    | .ticaretGemisi =>
      .saglandi ["Montrö m.2: Barış zamanında ticaret gemileri tam geçiş ve gidiş-geliş serbestisine sahiptir"]
    | .savasGemisi =>
      if bildirimGunu < montroBildirimGunu karadenizKiyidasi then
        .ihlal ["Montrö m.13: Diplomatik ön bildirim süresi (8 / 15 gün) karşılanmadı"]
      else if 15000 < gecisTonaji then
        .ihlal ["Montrö m.14: Boğazlarda aynı anda geçiş yapan toplam savaş gemisi tonajı 15.000 tonu aşamaz"]
      else if !karadenizKiyidasi && (30000 < karadenizToplamTonaj || 21 < kalmaGunu) then
        .ihlal ["Montrö m.18: Karadeniz'e kıyıdaş olmayan devlet savaş gemileri 30.000 ton ve 21 gün sınırına tabidir"]
      else
        .saglandi ["Montrö m.13-18 savaş gemisi barış zamanı geçiş şartları sağlandı"]

theorem montro_ticaret_baris_serbest (k : Bool) (b g t d : Nat) :
    (montroGecisDegerlendir .ticaretGemisi k b g t d false).sinif = .saglandi := by
  rfl

theorem montro_m21_savas_tehdidi_acik_doku (tur : GemiTuru) (k : Bool) (b g t d : Nat) :
    (montroGecisDegerlendir tur k b g t d true).sinif = .belirsiz ∧
    (montroGecisDegerlendir tur k b g t d true).sebep = some .acikDoku := by
  simp [montroGecisDegerlendir, Hukum.sinif, Hukum.sebep]

theorem montro_m14_15000_ton_asimi_ihlal (k : Bool) (b g t d : Nat)
    (hb : montroBildirimGunu k ≤ b) (hg : 15000 < g) :
    (montroGecisDegerlendir .savasGemisi k b g t d false).sinif = .ihlal := by
  have hnb : ¬ (b < montroBildirimGunu k) := Nat.not_lt.mpr hb
  simp [montroGecisDegerlendir, hnb, hg, Hukum.sinif]

theorem montro_m18_21_gun_asimi_ihlal (b g t d : Nat)
    (hb : 15 ≤ b) (hg : g ≤ 15000) (hd : 21 < d) :
    (montroGecisDegerlendir .savasGemisi false b g t d false).sinif = .ihlal := by
  have hnb : ¬ (b < 15) := Nat.not_lt.mpr hb
  have hng : ¬ (15000 < g) := Nat.not_lt.mpr hg
  simp [montroGecisDegerlendir, montroBildirimGunu, hnb, hng, hd, Hukum.sinif]

end TrLaw.Acts.TTK6102Deniz
