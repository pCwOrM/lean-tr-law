import TrLaw.Logic.OpenTexture
import TrLaw.Struct.Basic

/-!
# TrLaw.Acts.TCK7LeheKanun: Lex Mitior & Non-Retroactivity (TCK Art. 7 & Constitution Art. 38)

Copyright 2026 ITouch Systems (Cukurova University Technopark).
Licensed under the Apache License, Version 2.0.

Formalizes temporal criminal-law applicability under 1982 Constitution Art. 38 and
Turkish Penal Code (TCK 5237) Art. 7:
1. O(1) cross-references (`TCK m.7/1, m.7/2, m.7/4` and `AY m.38/1`).
2. `leheCeza2 pOlay pKarar := min pOlay pKarar` (non-retroactivity + *lex mitior*).
3. `leheCezaZincir`: arbitrary finite list of intervening statutory amendments (`List Nat`),
   proving global minimality (`∀ p ∈ sonrakiler, leheCezaZincir pOlay sonrakiler ≤ p`)
   and decriminalization absorption (`0` penalty yields `0`).
4. `TCK m.7/4` temporary/exceptional statute rule (`geciciKanunMu = true` applies `pOlay`).
5. Bounded open-texture wrapper `infazRejimiDegerlendir` keeping disputed execution
   regime boundaries as `belirsiz .acikDoku`.
-/

namespace TrLaw.Acts.TCK7LeheKanun

open TrLaw.Logic
open TrLaw.Struct

def ay38 : Madde :=
  { kanunNo := "2709", id := "38", durum := .yururlukte
    altBirimler := [("1", .yururlukte)]
    alinti := "Kimse, işlendiği zaman yürürlükte bulunan kanunun suç saymadığı bir fiilden dolayı cezalandırılamaz; kimseye suçu işlediği zaman kanunda o suç için konulmuş olan cezadan daha ağır bir ceza verilemez." }

def tck7 : Madde :=
  { kanunNo := "5237", id := "7", durum := .yururlukte
    altBirimler := [("1", .yururlukte), ("2", .yururlukte), ("4", .yururlukte)]
    alinti := "Suçun işlendiği zaman yürürlükte bulunan kanun ile sonradan yürürlüğe giren kanunların hükümleri farklı ise, failin lehine olan kanun uygulanır ve infaz olunur." }

def tck7Refs : List Atif :=
  [ { kaynak := { madde := tck7, yol := "1", idx := some 0 }
      hedef  := { madde := ay38, yol := "1", idx := some 0 }
      alinti := "TCK m.7/1 kanunilik ve aleyhe geçmişe yürüme yasağı AY m.38/1 ile uyumludur." }
  , { kaynak := { madde := tck7, yol := "2", idx := some 1 }
      hedef  := { madde := ay38, yol := "1", idx := some 0 }
      alinti := "TCK m.7/2 lehe kanun uygulaması AY m.38/1 güvencesini somutlaştırır." }
  ]

theorem tck7_refs_sound : tck7Refs.all Atif.gecerli = true := by decide

/-! ## Lex Mitior Minimization & Chain Invariants -/

def leheCeza2 (pOlay pKarar : Nat) : Nat := min pOlay pKarar

def leheCezaZincir (pOlay : Nat) (sonrakiler : List Nat) : Nat :=
  sonrakiler.foldl min pOlay

def uygulanacakCeza (geciciKanunMu : Bool) (pOlay pKarar : Nat) : Nat :=
  if geciciKanunMu then pOlay else leheCeza2 pOlay pKarar

theorem lehe_olaydan_agir_olamaz (pOlay pKarar : Nat) :
    leheCeza2 pOlay pKarar ≤ pOlay :=
  Nat.min_le_left pOlay pKarar

theorem lehe_karardan_agir_olamaz (pOlay pKarar : Nat) :
    leheCeza2 pOlay pKarar ≤ pKarar :=
  Nat.min_le_right pOlay pKarar

theorem lehe_global_optimal (pOlay pKarar x : Nat) (h1 : x ≤ pOlay) (h2 : x ≤ pKarar) :
    x ≤ leheCeza2 pOlay pKarar := by
  unfold leheCeza2
  omega

theorem lehe_komutatif (a b : Nat) : leheCeza2 a b = leheCeza2 b a := by
  unfold leheCeza2
  exact Nat.min_comm a b

theorem lehe_idempotent (a : Nat) : leheCeza2 a a = a := by
  unfold leheCeza2
  exact Nat.min_self a

theorem lehe_monoton (a1 a2 b1 b2 : Nat) (ha : a1 ≤ a2) (hb : b1 ≤ b2) :
    leheCeza2 a1 b1 ≤ leheCeza2 a2 b2 := by
  unfold leheCeza2
  omega

theorem suc_olmaktan_cikarma_sifir (pOlay : Nat) :
    leheCeza2 pOlay 0 = 0 := by
  unfold leheCeza2
  omega

private theorem foldl_min_le_init (init : Nat) (xs : List Nat) :
    xs.foldl min init ≤ init := by
  induction xs generalizing init with
  | nil => exact Nat.le_refl _
  | cons y ys ih =>
    simp only [List.foldl_cons]
    exact Nat.le_trans (ih (min init y)) (Nat.min_le_left _ _)

private theorem foldl_min_le_mem (init : Nat) (xs : List Nat) :
    ∀ x ∈ xs, xs.foldl min init ≤ x := by
  induction xs generalizing init with
  | nil => intro x hx; cases hx
  | cons y ys ih =>
    intro x hx
    simp only [List.foldl_cons]
    rcases List.mem_cons.1 hx with rfl | hmem
    · exact Nat.le_trans (foldl_min_le_init (min init x) ys) (Nat.min_le_right _ _)
    · exact ih (min init y) x hmem

theorem leheZincir_olaydan_agir_olamaz (pOlay : Nat) (sonrakiler : List Nat) :
    leheCezaZincir pOlay sonrakiler ≤ pOlay :=
  foldl_min_le_init pOlay sonrakiler

theorem leheZincir_her_elemandan_kucuk_esit (pOlay : Nat) (sonrakiler : List Nat) :
    ∀ p ∈ sonrakiler, leheCezaZincir pOlay sonrakiler ≤ p :=
  foldl_min_le_mem pOlay sonrakiler

theorem leheZincir_sifir_yutar (pOlay : Nat) (sonrakiler : List Nat) (hz : 0 ∈ sonrakiler) :
    leheCezaZincir pOlay sonrakiler = 0 := by
  have h := leheZincir_her_elemandan_kucuk_esit pOlay sonrakiler 0 hz
  omega

theorem geciciKanun_olay_tarihi_uygulanir (pOlay pKarar : Nat) :
    uygulanacakCeza true pOlay pKarar = pOlay := by
  rfl

theorem olaganKanun_lehe_uygulanir (pOlay pKarar : Nat) :
    uygulanacakCeza false pOlay pKarar = leheCeza2 pOlay pKarar := by
  rfl

def infazRejimiDegerlendir (geciciMi : Bool) (pOlay pKarar secilen : Nat) (yorumTartismali : Bool) : Hukum :=
  let hedef := uygulanacakCeza geciciMi pOlay pKarar
  if secilen > hedef then
    .ihlal ["TCK m.7: Seçilen ceza lehe kanun (veya m.7/4 geçici kanun) sınırını aşıyor"]
  else if yorumTartismali then
    .belirsiz .acikDoku ["TCK m.7/3 infaz rejimi istisnası yargısal değerlendirmeye bağlı"]
  else
    .saglandi ["TCK m.7 lehe kanun ilkesi sağlandı"]

theorem infaz_agir_ceza_ihlal (g : Bool) (pO pK sec : Nat) (h : uygulanacakCeza g pO pK < sec) (y : Bool) :
    (infazRejimiDegerlendir g pO pK sec y).sinif = .ihlal := by
  simp [infazRejimiDegerlendir, h, Hukum.sinif]

theorem infaz_yorum_acikDoku_korunur (g : Bool) (pO pK sec : Nat) (h : sec ≤ uygulanacakCeza g pO pK) :
    (infazRejimiDegerlendir g pO pK sec true).sinif = .belirsiz := by
  have hnot : ¬ (sec > uygulanacakCeza g pO pK) := Nat.not_lt.2 h
  simp [infazRejimiDegerlendir, hnot, Hukum.sinif]

end TrLaw.Acts.TCK7LeheKanun