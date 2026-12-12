import TrLaw.Logic.Norm

/-!
# TrLaw.Logic.OpenTexture: Four-Valued Proof-Carrying Legal Verdict & Open-Texture Boundary

Copyright 2026 ITouch Systems (Cukurova University Technopark).
Licensed under the Apache License, Version 2.0.

Implements a bounded four-valued legal-reasoning layer that keeps open-textured judicial
discretion (`acikDoku`), missing factual premises (`eksikOlgu`), and statutory
normative gaps (`normBoslugu`) strictly distinct from legal violations (`ihlal`)
and compliance (`saglandi`).

Also provides `yorumUzayiDegerlendir` to evaluate a provision across a finite space
of admissible legal readings, detecting unanimous validity, open-texture sensitivity,
or direct doctrinal conflict (`catisma`).
-/

namespace TrLaw.Logic

/-- Reason why a legal evaluation is undetermined (`belirsiz`). -/
inductive BelirsizlikSebebi where
  | acikDoku    -- Open-textured judicial standard (e.g. haklı neden, dürüstlük, ölçülülük)
  | eksikOlgu   -- Missing factual input (e.g. unverified exhaustion of remedies)
  | normBoslugu -- Normative / statutory gap (empty reading space)
  deriving DecidableEq, Repr, Inhabited

/-- Commutative lattice join on `BelirsizlikSebebi`: `.acikDoku > .eksikOlgu > .normBoslugu`. -/
def BelirsizlikSebebi.birlestir : BelirsizlikSebebi → BelirsizlikSebebi → BelirsizlikSebebi
  | .acikDoku, _ => .acikDoku
  | _, .acikDoku => .acikDoku
  | .eksikOlgu, _ => .eksikOlgu
  | _, .eksikOlgu => .eksikOlgu
  | .normBoslugu, .normBoslugu => .normBoslugu

/-- Four-valued proof-carrying legal verdict with preserved rationale strings. -/
inductive Hukum where
  | saglandi (gerekce : List String)
  | ihlal    (gerekce : List String)
  | belirsiz (sebep : BelirsizlikSebebi) (gerekce : List String)
  | catisma  (gerekce : List String)
  deriving DecidableEq, Repr, Inhabited

/-- Coarse four-way classification of `Hukum` ignoring rationale payload. -/
inductive HukumSinifi where
  | saglandi
  | ihlal
  | belirsiz
  | catisma
  deriving DecidableEq, Repr, Inhabited

namespace Hukum

def sinif : Hukum → HukumSinifi
  | .saglandi _ => .saglandi
  | .ihlal _ => .ihlal
  | .belirsiz _ _ => .belirsiz
  | .catisma _ => .catisma

def gerekceler : Hukum → List String
  | .saglandi gs => gs
  | .ihlal gs => gs
  | .belirsiz _ gs => gs
  | .catisma gs => gs

def sebep : Hukum → Option BelirsizlikSebebi
  | .belirsiz s _ => some s
  | _ => none

/-- Conjunction (`ve`):
- `catisma` dominates all other verdicts.
- `ihlal` dominates `saglandi` and `belirsiz` (a definite violation fails the conjunctive requirement).
- `belirsiz` dominates `saglandi` so open texture or missing facts never collapse into `saglandi` or `ihlal`. -/
def ve (a b : Hukum) : Hukum :=
  match a, b with
  | .catisma g1, b => .catisma (g1 ++ b.gerekceler)
  | a, .catisma g2 => .catisma (a.gerekceler ++ g2)
  | .ihlal g1, .ihlal g2 => .ihlal (g1 ++ g2)
  | .ihlal g1, b => .ihlal (g1 ++ b.gerekceler)
  | a, .ihlal g2 => .ihlal (a.gerekceler ++ g2)
  | .belirsiz s1 g1, .belirsiz s2 g2 => .belirsiz (s1.birlestir s2) (g1 ++ g2)
  | .belirsiz s1 g1, .saglandi g2 => .belirsiz s1 (g1 ++ g2)
  | .saglandi g1, .belirsiz s2 g2 => .belirsiz s2 (g1 ++ g2)
  | .saglandi g1, .saglandi g2 => .saglandi (g1 ++ g2)

/-- Disjunction (`veya`):
- `catisma` dominates.
- `saglandi` dominates `belirsiz` and `ihlal`.
- `belirsiz` dominates `ihlal`. -/
def veya (a b : Hukum) : Hukum :=
  match a, b with
  | .catisma g1, b => .catisma (g1 ++ b.gerekceler)
  | a, .catisma g2 => .catisma (a.gerekceler ++ g2)
  | .saglandi g1, b => .saglandi (g1 ++ b.gerekceler)
  | a, .saglandi g2 => .saglandi (a.gerekceler ++ g2)
  | .belirsiz s1 g1, .belirsiz s2 g2 => .belirsiz (s1.birlestir s2) (g1 ++ g2)
  | .belirsiz s1 g1, .ihlal g2 => .belirsiz s1 (g1 ++ g2)
  | .ihlal g1, .belirsiz s2 g2 => .belirsiz s2 (g1 ++ g2)
  | .ihlal g1, .ihlal g2 => .ihlal (g1 ++ g2)

/-- Negation (`degil`): flips `saglandi <-> ihlal`, preserves `belirsiz` and `catisma`. -/
def degil : Hukum → Hukum
  | .saglandi gs => .ihlal gs
  | .ihlal gs => .saglandi gs
  | .belirsiz s gs => .belirsiz s gs
  | .catisma gs => .catisma gs

/-- Evaluate a list of admissible legal readings into a single verdict.
Singleton readings (`[r]`) return `eval r` directly, preserving both `BelirsizlikSebebi`
and rationale strings (fix credited to Shasta / `@promptitative`,
https://x.com/promptitative/status/2131593408133112274). Multi-reading spaces preserve
the sharpest `BelirsizlikSebebi` instead of collapsing `.eksikOlgu` or `.normBoslugu`
into `.acikDoku`. -/
def yorumUzayiDegerlendir {R : Type} (yorumlar : List R) (eval : R → Hukum) : Hukum :=
  match yorumlar with
  | [] => .belirsiz .normBoslugu ["Yorum uzayı boş"]
  | [r] => eval r
  | r :: r2 :: rs =>
    let verdicts := (r :: r2 :: rs).map eval
    let hasCatisma := verdicts.any (fun v => v.sinif == .catisma)
    let hasSaglandi := verdicts.any (fun v => v.sinif == .saglandi)
    let hasIhlal := verdicts.any (fun v => v.sinif == .ihlal)
    let hasBelirsiz := verdicts.any (fun v => v.sinif == .belirsiz)
    let hasAcikDoku := verdicts.any (fun v => match v with | .belirsiz .acikDoku _ => true | _ => false)
    let hasEksikOlgu := verdicts.any (fun v => match v with | .belirsiz .eksikOlgu _ => true | _ => false)
    if hasCatisma || (hasSaglandi && hasIhlal) then
      .catisma ["Yorumlar arasında doğrudan hüküm çatışması"]
    else if hasBelirsiz then
      if hasAcikDoku then
        .belirsiz .acikDoku ["En az bir kabul edilebilir yorum açık dokuya bağlı"]
      else if hasEksikOlgu then
        .belirsiz .eksikOlgu ["En az bir kabul edilebilir yorumda eksik olgu var"]
      else
        .belirsiz .normBoslugu ["En az bir kabul edilebilir yorumda norm boşluğu var"]
    else if hasIhlal then
      .ihlal ["Tüm kabul edilebilir yorumlarda ihlal"]
    else
      .saglandi ["Tüm kabul edilebilir yorumlarda sağlandı"]

/-! ## Core Theorems on Non-Collapse & Four-Valued Soundness -/

theorem belirsiz_asla_ihlal_degil (s : BelirsizlikSebebi) (gs : List String) :
    (Hukum.belirsiz s gs).sinif ≠ .ihlal := by
  simp [sinif]

theorem belirsiz_asla_saglandi_degil (s : BelirsizlikSebebi) (gs : List String) :
    (Hukum.belirsiz s gs).sinif ≠ .saglandi := by
  simp [sinif]

theorem catisma_asla_saglandi_degil (gs : List String) :
    (Hukum.catisma gs).sinif ≠ .saglandi := by
  simp [sinif]

theorem catisma_asla_ihlal_degil (gs : List String) :
    (Hukum.catisma gs).sinif ≠ .ihlal := by
  simp [sinif]

theorem acikDoku_eksikOlgu_ayri (g1 g2 : List String) :
    Hukum.belirsiz .acikDoku g1 ≠ Hukum.belirsiz .eksikOlgu g2 := by
  simp

theorem degil_belirsiz_sinif_korur (s : BelirsizlikSebebi) (gs : List String) :
    (Hukum.degil (.belirsiz s gs)).sinif = .belirsiz := by
  simp [degil, sinif]

theorem degil_catisma_sinif_korur (gs : List String) :
    (Hukum.degil (.catisma gs)).sinif = .catisma := by
  simp [degil, sinif]

theorem degil_saglandi_ihlal (gs : List String) :
    (Hukum.degil (.saglandi gs)).sinif = .ihlal := by
  simp [degil, sinif]

theorem degil_ihlal_saglandi (gs : List String) :
    (Hukum.degil (.ihlal gs)).sinif = .saglandi := by
  simp [degil, sinif]

theorem degil_degil_sinif (h : Hukum) :
    (Hukum.degil (Hukum.degil h)).sinif = h.sinif := by
  cases h <;> simp [degil, sinif]

theorem ve_catisma_sol (g : List String) (b : Hukum) :
    (Hukum.ve (.catisma g) b).sinif = .catisma := by
  cases b <;> simp [ve, sinif]

theorem ve_catisma_sag (a : Hukum) (g : List String) :
    (Hukum.ve a (.catisma g)).sinif = .catisma := by
  cases a <;> simp [ve, sinif]

theorem ve_saglandi_belirsiz_korur (g1 g2 : List String) (s : BelirsizlikSebebi) :
    (Hukum.ve (.saglandi g1) (.belirsiz s g2)).sinif = .belirsiz := by
  simp [ve, sinif]

theorem ve_belirsiz_saglandi_korur (s : BelirsizlikSebebi) (g1 g2 : List String) :
    (Hukum.ve (.belirsiz s g1) (.saglandi g2)).sinif = .belirsiz := by
  simp [ve, sinif]

theorem ve_ihlal_saglandi_ihlal (g1 g2 : List String) :
    (Hukum.ve (.ihlal g1) (.saglandi g2)).sinif = .ihlal := by
  simp [ve, sinif]

theorem ve_saglandi_saglandi (g1 g2 : List String) :
    (Hukum.ve (.saglandi g1) (.saglandi g2)).sinif = .saglandi := by
  simp [ve, sinif]

theorem veya_catisma_sol (g : List String) (b : Hukum) :
    (Hukum.veya (.catisma g) b).sinif = .catisma := by
  cases b <;> simp [veya, sinif]

theorem veya_saglandi_belirsiz_saglandi (g1 g2 : List String) (s : BelirsizlikSebebi) :
    (Hukum.veya (.saglandi g1) (.belirsiz s g2)).sinif = .saglandi := by
  simp [veya, sinif]

theorem veya_belirsiz_ihlal_belirsiz (s : BelirsizlikSebebi) (g1 g2 : List String) :
    (Hukum.veya (.belirsiz s g1) (.ihlal g2)).sinif = .belirsiz := by
  simp [veya, sinif]

theorem veya_ihlal_ihlal (g1 g2 : List String) :
    (Hukum.veya (.ihlal g1) (.ihlal g2)).sinif = .ihlal := by
  simp [veya, sinif]

theorem yorumUzayi_bos_normBoslugu {R : Type} (eval : R → Hukum) :
    yorumUzayiDegerlendir ([] : List R) eval = .belirsiz .normBoslugu ["Yorum uzayı boş"] := by
  rfl

theorem yorumUzayi_tek_korur {R : Type} (r : R) (eval : R → Hukum) :
    (yorumUzayiDegerlendir [r] eval).sinif = (eval r).sinif := by
  simp [yorumUzayiDegerlendir]

theorem yorumUzayi_tek_aynen_korur {R : Type} (r : R) (eval : R → Hukum) :
    yorumUzayiDegerlendir [r] eval = eval r := rfl

theorem yorumUzayi_tek_eksikOlgu_korunur {R : Type} (r : R) (eval : R → Hukum) (gs : List String)
    (h : eval r = .belirsiz .eksikOlgu gs) :
    yorumUzayiDegerlendir [r] eval = .belirsiz .eksikOlgu gs := by
  simpa [yorumUzayiDegerlendir] using h

theorem yorumUzayi_coklu_eksikOlgu_acikDoku_olmaz {R : Type} (r1 r2 : R) (eval : R → Hukum) (g1 g2 : List String)
    (h1 : eval r1 = .belirsiz .eksikOlgu g1) (h2 : eval r2 = .belirsiz .eksikOlgu g2) :
    yorumUzayiDegerlendir [r1, r2] eval = .belirsiz .eksikOlgu ["En az bir kabul edilebilir yorumda eksik olgu var"] := by
  simp [yorumUzayiDegerlendir, h1, h2, sinif]

theorem birlestir_comm (a b : BelirsizlikSebebi) :
    a.birlestir b = b.birlestir a := by
  cases a <;> cases b <;> rfl

theorem birlestir_idem (a : BelirsizlikSebebi) :
    a.birlestir a = a := by
  cases a <;> rfl

theorem ve_belirsiz_sebep_comm (s1 s2 : BelirsizlikSebebi) (g1 g2 g3 g4 : List String) :
    (Hukum.ve (.belirsiz s1 g1) (.belirsiz s2 g2)).sebep =
    (Hukum.ve (.belirsiz s2 g3) (.belirsiz s1 g4)).sebep := by
  cases s1 <;> cases s2 <;> rfl

theorem veya_belirsiz_sebep_comm (s1 s2 : BelirsizlikSebebi) (g1 g2 g3 g4 : List String) :
    (Hukum.veya (.belirsiz s1 g1) (.belirsiz s2 g2)).sebep =
    (Hukum.veya (.belirsiz s2 g3) (.belirsiz s1 g4)).sebep := by
  cases s1 <;> cases s2 <;> rfl

end Hukum

end TrLaw.Logic