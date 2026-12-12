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

/-! ## Compositional Batch Evaluation: Shasta's Non-Compositionality Theorem & 6-Bit `YorumOzeti` Monoid

Peer-review credit: Shasta (`@promptitative`,
https://x.com/promptitative/status/2131744352619855907) proved that projected 4-valued
verdicts alone cannot compose batches because `[saglandi, eksikOlgu]` and
`[ihlal, eksikOlgu]` collapse to the same verdict while appending `[ihlal]` turns only
the first into `catisma`. Below we formalize that universal impossibility (`¬ ∃ merge`)
and resolve it via a minimal constant-storage O(1) 6-bit commutative idempotent monoid
(`YorumOzeti`) that is an exact monoid homomorphism over list concatenation (`++`) and
agrees with `yorumUzayiDegerlendir` on both `.sinif` and `.sebep` for every reading list. -/

/-- Shasta's Myhill-Nerode non-compositionality theorem (`@promptitative`):
no binary merge over projected 4-valued `Hukum` verdicts can compose arbitrary batches. -/
theorem yorumUzayi_yalniz_hukumle_birlesmez :
    ¬ ∃ (merge : Hukum → Hukum → Hukum),
      ∀ (xs ys : List Hukum),
        (yorumUzayiDegerlendir (xs ++ ys) id).sinif =
        (merge (yorumUzayiDegerlendir xs id) (yorumUzayiDegerlendir ys id)).sinif := by
  intro ⟨merge, hmerge⟩
  let b1 : List Hukum := [.saglandi ["ok"], .belirsiz .eksikOlgu ["m"]]
  let b2 : List Hukum := [.ihlal ["no"], .belirsiz .eksikOlgu ["m"]]
  let tail : List Hukum := [.ihlal ["no2"]]
  have h_eq : yorumUzayiDegerlendir b1 id = yorumUzayiDegerlendir b2 id := by decide
  have h1 := hmerge b1 tail
  have h2 := hmerge b2 tail
  rw [h_eq] at h1
  have h_same : (yorumUzayiDegerlendir (b1 ++ tail) id).sinif =
                (yorumUzayiDegerlendir (b2 ++ tail) id).sinif := h1.trans h2.symm
  have h_diff : (yorumUzayiDegerlendir (b1 ++ tail) id).sinif ≠
                (yorumUzayiDegerlendir (b2 ++ tail) id).sinif := by decide
  exact h_diff h_same

end Hukum

/-- Minimal constant-storage O(1) (6-bit) sufficient-statistic monoid for linear-time
streaming and parallel batch composition of legal reading spaces without information loss. -/
structure YorumOzeti where
  varSaglandi    : Bool := false
  varIhlal       : Bool := false
  varCatisma     : Bool := false
  varAcikDoku    : Bool := false
  varEksikOlgu   : Bool := false
  varNormBoslugu : Bool := false
  deriving DecidableEq, Repr, Inhabited

namespace YorumOzeti

def bos : YorumOzeti := {}

def tek : Hukum → YorumOzeti
  | .saglandi _               => { varSaglandi := true }
  | .ihlal _                  => { varIhlal := true }
  | .catisma _                => { varCatisma := true }
  | .belirsiz .acikDoku _     => { varAcikDoku := true }
  | .belirsiz .eksikOlgu _    => { varEksikOlgu := true }
  | .belirsiz .normBoslugu _  => { varNormBoslugu := true }

def birlestir (a b : YorumOzeti) : YorumOzeti :=
  { varSaglandi    := a.varSaglandi    || b.varSaglandi
  , varIhlal       := a.varIhlal       || b.varIhlal
  , varCatisma     := a.varCatisma     || b.varCatisma
  , varAcikDoku    := a.varAcikDoku    || b.varAcikDoku
  , varEksikOlgu   := a.varEksikOlgu   || b.varEksikOlgu
  , varNormBoslugu := a.varNormBoslugu || b.varNormBoslugu }

def ozetle {R : Type} (yorumlar : List R) (eval : R → Hukum) : YorumOzeti :=
  yorumlar.foldr (fun r acc => (tek (eval r)).birlestir acc) bos

def hukmeDonustur (o : YorumOzeti) : Hukum :=
  if o.varCatisma || (o.varSaglandi && o.varIhlal) then
    .catisma ["Yorumlar arasında doğrudan hüküm çatışması"]
  else if o.varAcikDoku then
    .belirsiz .acikDoku ["En az bir kabul edilebilir yorum açık dokuya bağlı"]
  else if o.varEksikOlgu then
    .belirsiz .eksikOlgu ["En az bir kabul edilebilir yorumda eksik olgu var"]
  else if o.varNormBoslugu then
    .belirsiz .normBoslugu ["En az bir kabul edilebilir yorumda norm boşluğu var"]
  else if o.varIhlal then
    .ihlal ["Tüm kabul edilebilir yorumlarda ihlal"]
  else if o.varSaglandi then
    .saglandi ["Tüm kabul edilebilir yorumlarda sağlandı"]
  else
    .belirsiz .normBoslugu ["Yorum uzayı boş"]

theorem birlestir_bos_sol (a : YorumOzeti) : bos.birlestir a = a := by
  cases a; simp [bos, birlestir]

theorem birlestir_bos_sag (a : YorumOzeti) : a.birlestir bos = a := by
  cases a; simp [bos, birlestir]

theorem birlestir_assoc (a b c : YorumOzeti) :
    (a.birlestir b).birlestir c = a.birlestir (b.birlestir c) := by
  cases a; cases b; cases c
  simp [birlestir, Bool.or_assoc]

theorem birlestir_comm (a b : YorumOzeti) :
    a.birlestir b = b.birlestir a := by
  cases a; cases b
  simp [birlestir, Bool.or_comm]

theorem birlestir_idem (a : YorumOzeti) :
    a.birlestir a = a := by
  cases a
  simp [birlestir]

/-- Exact monoid homomorphism: streaming/parallel batch merging preserves the full summary. -/
theorem ozetle_append {R : Type} (xs ys : List R) (eval : R → Hukum) :
    ozetle (xs ++ ys) eval = (ozetle xs eval).birlestir (ozetle ys eval) := by
  induction xs with
  | nil => simp [ozetle, birlestir_bos_sol]
  | cons x xs ih =>
    simp only [List.cons_append, ozetle, List.foldr_cons] at ih ⊢
    rw [ih, birlestir_assoc]

private theorem ozetle_varSaglandi {R : Type} (xs : List R) (eval : R → Hukum) :
    (ozetle xs eval).varSaglandi = (xs.map eval).any (fun v => v.sinif == .saglandi) := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    simp only [ozetle, List.foldr_cons, birlestir, List.map_cons, List.any_cons] at ih ⊢
    rw [ih]
    cases eval x with
    | belirsiz s _ => cases s <;> simp [tek, Hukum.sinif]
    | _ => simp [tek, Hukum.sinif]

private theorem ozetle_varIhlal {R : Type} (xs : List R) (eval : R → Hukum) :
    (ozetle xs eval).varIhlal = (xs.map eval).any (fun v => v.sinif == .ihlal) := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    simp only [ozetle, List.foldr_cons, birlestir, List.map_cons, List.any_cons] at ih ⊢
    rw [ih]
    cases eval x with
    | belirsiz s _ => cases s <;> simp [tek, Hukum.sinif]
    | _ => simp [tek, Hukum.sinif]

private theorem ozetle_varCatisma {R : Type} (xs : List R) (eval : R → Hukum) :
    (ozetle xs eval).varCatisma = (xs.map eval).any (fun v => v.sinif == .catisma) := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    simp only [ozetle, List.foldr_cons, birlestir, List.map_cons, List.any_cons] at ih ⊢
    rw [ih]
    cases eval x with
    | belirsiz s _ => cases s <;> simp [tek, Hukum.sinif]
    | _ => simp [tek, Hukum.sinif]

private theorem ozetle_varAcikDoku {R : Type} (xs : List R) (eval : R → Hukum) :
    (ozetle xs eval).varAcikDoku =
      (xs.map eval).any (fun v => match v with | .belirsiz .acikDoku _ => true | _ => false) := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    simp only [ozetle, List.foldr_cons, birlestir, List.map_cons, List.any_cons] at ih ⊢
    rw [ih]
    cases eval x with
    | belirsiz s _ => cases s <;> simp [tek]
    | _ => simp [tek]

private theorem ozetle_varEksikOlgu {R : Type} (xs : List R) (eval : R → Hukum) :
    (ozetle xs eval).varEksikOlgu =
      (xs.map eval).any (fun v => match v with | .belirsiz .eksikOlgu _ => true | _ => false) := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    simp only [ozetle, List.foldr_cons, birlestir, List.map_cons, List.any_cons] at ih ⊢
    rw [ih]
    cases eval x with
    | belirsiz s _ => cases s <;> simp [tek]
    | _ => simp [tek]

private theorem ozetle_varBelirsiz_iff {R : Type} (xs : List R) (eval : R → Hukum) :
    ((ozetle xs eval).varAcikDoku || (ozetle xs eval).varEksikOlgu || (ozetle xs eval).varNormBoslugu) =
      (xs.map eval).any (fun v => v.sinif == .belirsiz) := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    simp only [ozetle, List.foldr_cons, birlestir, List.map_cons, List.any_cons] at ih ⊢
    rw [← ih]
    cases eval x with
    | belirsiz s _ =>
      cases s <;> simp [tek, Hukum.sinif, Bool.or_assoc, Bool.or_left_comm]
    | _ =>
      simp [tek, Hukum.sinif]

private theorem ozetle_nonempty_flag {R : Type} (r : R) (rs : List R) (eval : R → Hukum) :
    ((ozetle (r :: rs) eval).varSaglandi || (ozetle (r :: rs) eval).varIhlal ||
     (ozetle (r :: rs) eval).varCatisma || (ozetle (r :: rs) eval).varAcikDoku ||
     (ozetle (r :: rs) eval).varEksikOlgu || (ozetle (r :: rs) eval).varNormBoslugu) = true := by
  simp only [ozetle, List.foldr_cons, birlestir]
  cases eval r with
  | belirsiz s _ => cases s <;> simp [tek]
  | _ => simp [tek]

private theorem hukmeDonustur_eq_multi_branch (s i c a e n : Bool)
    (hne : (s || i || c || a || e || n) = true) :
    hukmeDonustur ⟨s, i, c, a, e, n⟩ =
    (if c || (s && i) then
       Hukum.catisma ["Yorumlar arasında doğrudan hüküm çatışması"]
     else if (a || e || n) then
       if a then
         .belirsiz .acikDoku ["En az bir kabul edilebilir yorum açık dokuya bağlı"]
       else if e then
         .belirsiz .eksikOlgu ["En az bir kabul edilebilir yorumda eksik olgu var"]
       else
         .belirsiz .normBoslugu ["En az bir kabul edilebilir yorumda norm boşluğu var"]
     else if i then
       .ihlal ["Tüm kabul edilebilir yorumlarda ihlal"]
     else
       .saglandi ["Tüm kabul edilebilir yorumlarda sağlandı"]) := by
  cases s <;> cases i <;> cases c <;> cases a <;> cases e <;> cases n <;> first | rfl | contradiction

/-- Exact equality between 6-bit `YorumOzeti` and `yorumUzayiDegerlendir` for all multi-reading lists. -/
theorem ozetle_hukmeDonustur_coklu_esit {R : Type} (r1 r2 : R) (rest : List R) (eval : R → Hukum) :
    (ozetle (r1 :: r2 :: rest) eval).hukmeDonustur =
    Hukum.yorumUzayiDegerlendir (r1 :: r2 :: rest) eval := by
  have hne := ozetle_nonempty_flag r1 (r2 :: rest) eval
  have hs := ozetle_varSaglandi (r1 :: r2 :: rest) eval
  have hi := ozetle_varIhlal (r1 :: r2 :: rest) eval
  have hc := ozetle_varCatisma (r1 :: r2 :: rest) eval
  have ha := ozetle_varAcikDoku (r1 :: r2 :: rest) eval
  have he := ozetle_varEksikOlgu (r1 :: r2 :: rest) eval
  have hb := ozetle_varBelirsiz_iff (r1 :: r2 :: rest) eval
  change hukmeDonustur (ozetle (r1 :: r2 :: rest) eval) = _
  rw [Hukum.yorumUzayiDegerlendir, ← hs, ← hi, ← hc, ← ha, ← he, ← hb]
  exact hukmeDonustur_eq_multi_branch _ _ _ _ _ _ hne

/-- Exact 4-valued `.sinif` equivalence between 6-bit `YorumOzeti` and `yorumUzayiDegerlendir`
for EVERY reading list `yorumlar : List R`. -/
theorem ozetle_hukmeDonustur_sinif_denk {R : Type} (yorumlar : List R) (eval : R → Hukum) :
    (ozetle yorumlar eval).hukmeDonustur.sinif = (Hukum.yorumUzayiDegerlendir yorumlar eval).sinif := by
  cases yorumlar with
  | nil => rfl
  | cons r rs =>
    cases rs with
    | nil =>
      simp only [ozetle, List.foldr_cons, List.foldr_nil, birlestir_bos_sag, Hukum.yorumUzayiDegerlendir]
      cases eval r with
      | belirsiz s _ => cases s <;> rfl
      | _ => rfl
    | cons r2 rest =>
      rw [ozetle_hukmeDonustur_coklu_esit]

/-- Exact `BelirsizlikSebebi` equivalence between 6-bit `YorumOzeti` and `yorumUzayiDegerlendir`
for EVERY reading list `yorumlar : List R`. -/
theorem ozetle_hukmeDonustur_sebep_denk {R : Type} (yorumlar : List R) (eval : R → Hukum) :
    (ozetle yorumlar eval).hukmeDonustur.sebep = (Hukum.yorumUzayiDegerlendir yorumlar eval).sebep := by
  cases yorumlar with
  | nil => rfl
  | cons r rs =>
    cases rs with
    | nil =>
      simp only [ozetle, List.foldr_cons, List.foldr_nil, birlestir_bos_sag, Hukum.yorumUzayiDegerlendir]
      cases eval r with
      | belirsiz s _ => cases s <;> rfl
      | _ => rfl
    | cons r2 rest =>
      rw [ozetle_hukmeDonustur_coklu_esit]

/-- Direct constructive resolution of Shasta's two-batch example using `YorumOzeti.birlestir`. -/
theorem shasta_batch_ornek_cozumu :
    let b1 : List Hukum := [.saglandi ["ok"], .belirsiz .eksikOlgu ["m"]]
    let b2 : List Hukum := [.ihlal ["no"], .belirsiz .eksikOlgu ["m"]]
    let tail : List Hukum := [.ihlal ["no2"]]
    ((ozetle b1 id).birlestir (ozetle tail id)).hukmeDonustur.sinif = .catisma ∧
    ((ozetle b2 id).birlestir (ozetle tail id)).hukmeDonustur.sinif = .belirsiz ∧
    ((ozetle b2 id).birlestir (ozetle tail id)).hukmeDonustur.sebep = some .eksikOlgu := by
  decide

end YorumOzeti

/-! ## Tight Information-Theoretic Classification (5-Bit Bitwise-OR & 13-State / 4-Bit Minimal Monoid)

Peer-review credit: Shasta (`@promptitative`,
https://x.com/promptitative/status/2131774565479002223) checked all `64 × 64` merges of
6-bit `YorumOzeti` in Lean and showed two sharper upper bounds for `(.sinif, .sebep)`:
1. **5 bits with pure bitwise OR (`YorumOzeti5`):** setting both `varSaglandi` and `varIhlal`
   for an explicit `.catisma` removes the 6th `varCatisma` bit while preserving bitwise-OR merge.
2. **13 distinguishable Myhill-Nerode states (`MinimalOzet`, 4 bits with a custom merge):**
   `1` absorbing conflict state plus `3` non-conflict polarities `× 4` uncertainty levels.

Below we formalize both constructions AND prove matching information-theoretic lower bounds
with zero Mathlib dependencies:
- **General monoid (custom merge):** `n < 13` states is impossible (`3` bits impossible; `4` bits tight).
- **Pure bitwise-OR monoid (`BitVec w`, `|||`)**: width `w < 5` is impossible (`4` bits impossible; `5` bits tight). -/

/-- 5-bit pure bitwise-OR sufficient-statistic monoid (`YorumOzeti5`): encodes `.catisma`
by setting both `varSaglandi := true` and `varIhlal := true`, eliminating the 6th bit. -/
structure YorumOzeti5 where
  varSaglandi    : Bool := false
  varIhlal       : Bool := false
  varAcikDoku    : Bool := false
  varEksikOlgu   : Bool := false
  varNormBoslugu : Bool := false
  deriving DecidableEq, Repr, Inhabited

namespace YorumOzeti5

def bos : YorumOzeti5 := {}

def tek : Hukum → YorumOzeti5
  | .saglandi _               => { varSaglandi := true }
  | .ihlal _                  => { varIhlal := true }
  | .catisma _                => { varSaglandi := true, varIhlal := true }
  | .belirsiz .acikDoku _     => { varAcikDoku := true }
  | .belirsiz .eksikOlgu _    => { varEksikOlgu := true }
  | .belirsiz .normBoslugu _  => { varNormBoslugu := true }

def birlestir (a b : YorumOzeti5) : YorumOzeti5 :=
  { varSaglandi    := a.varSaglandi    || b.varSaglandi
  , varIhlal       := a.varIhlal       || b.varIhlal
  , varAcikDoku    := a.varAcikDoku    || b.varAcikDoku
  , varEksikOlgu   := a.varEksikOlgu   || b.varEksikOlgu
  , varNormBoslugu := a.varNormBoslugu || b.varNormBoslugu }

def ozetle {R : Type} (yorumlar : List R) (eval : R → Hukum) : YorumOzeti5 :=
  yorumlar.foldr (fun r acc => (tek (eval r)).birlestir acc) bos

def hukmeDonustur (o : YorumOzeti5) : Hukum :=
  if o.varSaglandi && o.varIhlal then
    .catisma ["Yorumlar arasında doğrudan hüküm çatışması"]
  else if o.varAcikDoku then
    .belirsiz .acikDoku ["En az bir kabul edilebilir yorum açık dokuya bağlı"]
  else if o.varEksikOlgu then
    .belirsiz .eksikOlgu ["En az bir kabul edilebilir yorumda eksik olgu var"]
  else if o.varNormBoslugu then
    .belirsiz .normBoslugu ["En az bir kabul edilebilir yorumda norm boşluğu var"]
  else if o.varIhlal then
    .ihlal ["Tüm kabul edilebilir yorumlarda ihlal"]
  else if o.varSaglandi then
    .saglandi ["Tüm kabul edilebilir yorumlarda sağlandı"]
  else
    .belirsiz .normBoslugu ["Yorum uzayı boş"]

def from6 (o : YorumOzeti) : YorumOzeti5 :=
  { varSaglandi    := o.varSaglandi || o.varCatisma
  , varIhlal       := o.varIhlal    || o.varCatisma
  , varAcikDoku    := o.varAcikDoku
  , varEksikOlgu   := o.varEksikOlgu
  , varNormBoslugu := o.varNormBoslugu }

theorem birlestir_bos_sol (a : YorumOzeti5) : bos.birlestir a = a := by
  cases a; simp [bos, birlestir]

theorem birlestir_bos_sag (a : YorumOzeti5) : a.birlestir bos = a := by
  cases a; simp [bos, birlestir]

theorem birlestir_assoc (a b c : YorumOzeti5) :
    (a.birlestir b).birlestir c = a.birlestir (b.birlestir c) := by
  cases a; cases b; cases c
  simp [birlestir, Bool.or_assoc]

theorem birlestir_comm (a b : YorumOzeti5) :
    a.birlestir b = b.birlestir a := by
  cases a; cases b
  simp [birlestir, Bool.or_comm]

theorem birlestir_idem (a : YorumOzeti5) :
    a.birlestir a = a := by
  cases a; simp [birlestir]

theorem ozetle_append {R : Type} (xs ys : List R) (eval : R → Hukum) :
    ozetle (xs ++ ys) eval = (ozetle xs eval).birlestir (ozetle ys eval) := by
  induction xs with
  | nil => simp [ozetle, birlestir_bos_sol]
  | cons x xs ih =>
    simp only [List.cons_append, ozetle, List.foldr_cons] at ih ⊢
    rw [ih, birlestir_assoc]

theorem from6_birlestir (a b : YorumOzeti) :
    from6 (a.birlestir b) = (from6 a).birlestir (from6 b) := by
  rcases a with ⟨s1, i1, c1, a1, e1, n1⟩
  rcases b with ⟨s2, i2, c2, a2, e2, n2⟩
  cases s1 <;> cases i1 <;> cases c1 <;> cases s2 <;> cases i2 <;> cases c2 <;>
    simp [from6, YorumOzeti.birlestir, birlestir]

theorem from6_ozetle {R : Type} (xs : List R) (eval : R → Hukum) :
    from6 (YorumOzeti.ozetle xs eval) = ozetle xs eval := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    simp only [YorumOzeti.ozetle, ozetle, List.foldr_cons] at ih ⊢
    rw [from6_birlestir, ih]
    cases eval x with
    | belirsiz s _ => cases s <;> rfl
    | _ => rfl

theorem hukmeDonustur_from6 (o : YorumOzeti) :
    (from6 o).hukmeDonustur = o.hukmeDonustur := by
  rcases o with ⟨s, i, c, a, e, n⟩
  cases s <;> cases i <;> cases c <;> cases a <;> cases e <;> cases n <;> rfl

theorem ozetle_hukmeDonustur_sinif_denk {R : Type} (yorumlar : List R) (eval : R → Hukum) :
    (ozetle yorumlar eval).hukmeDonustur.sinif = (Hukum.yorumUzayiDegerlendir yorumlar eval).sinif := by
  rw [← from6_ozetle, hukmeDonustur_from6]
  exact YorumOzeti.ozetle_hukmeDonustur_sinif_denk yorumlar eval

theorem ozetle_hukmeDonustur_sebep_denk {R : Type} (yorumlar : List R) (eval : R → Hukum) :
    (ozetle yorumlar eval).hukmeDonustur.sebep = (Hukum.yorumUzayiDegerlendir yorumlar eval).sebep := by
  rw [← from6_ozetle, hukmeDonustur_from6]
  exact YorumOzeti.ozetle_hukmeDonustur_sebep_denk yorumlar eval

end YorumOzeti5

/-- Exact 13-state Myhill-Nerode minimal quotient monoid (`4` bits: `2^3 < 13 <= 2^4`)
for compositional `(.sinif, .sebep)` batch evaluation. -/
inductive MinimalOzet where
  | bos
  | normBoslugu
  | eksikOlgu
  | acikDoku
  | saglandi
  | saglandiNorm
  | saglandiEksik
  | saglandiAcik
  | ihlal
  | ihlalNorm
  | ihlalEksik
  | ihlalAcik
  | catisma
  deriving DecidableEq, Repr, Inhabited

namespace MinimalOzet

def all13 : List MinimalOzet :=
  [ .bos, .normBoslugu, .eksikOlgu, .acikDoku
  , .saglandi, .saglandiNorm, .saglandiEksik, .saglandiAcik
  , .ihlal, .ihlalNorm, .ihlalEksik, .ihlalAcik
  , .catisma ]

def from5 (o : YorumOzeti5) : MinimalOzet :=
  if o.varSaglandi && o.varIhlal then .catisma
  else if o.varSaglandi then
    if o.varAcikDoku then .saglandiAcik
    else if o.varEksikOlgu then .saglandiEksik
    else if o.varNormBoslugu then .saglandiNorm
    else .saglandi
  else if o.varIhlal then
    if o.varAcikDoku then .ihlalAcik
    else if o.varEksikOlgu then .ihlalEksik
    else if o.varNormBoslugu then .ihlalNorm
    else .ihlal
  else
    if o.varAcikDoku then .acikDoku
    else if o.varEksikOlgu then .eksikOlgu
    else if o.varNormBoslugu then .normBoslugu
    else .bos

def to5 : MinimalOzet → YorumOzeti5
  | .bos           => {}
  | .normBoslugu   => { varNormBoslugu := true }
  | .eksikOlgu     => { varEksikOlgu := true }
  | .acikDoku      => { varAcikDoku := true }
  | .saglandi      => { varSaglandi := true }
  | .saglandiNorm  => { varSaglandi := true, varNormBoslugu := true }
  | .saglandiEksik => { varSaglandi := true, varEksikOlgu := true }
  | .saglandiAcik  => { varSaglandi := true, varAcikDoku := true }
  | .ihlal         => { varIhlal := true }
  | .ihlalNorm     => { varIhlal := true, varNormBoslugu := true }
  | .ihlalEksik    => { varIhlal := true, varEksikOlgu := true }
  | .ihlalAcik     => { varIhlal := true, varAcikDoku := true }
  | .catisma       => { varSaglandi := true, varIhlal := true }

def birlestir (a b : MinimalOzet) : MinimalOzet :=
  from5 ((to5 a).birlestir (to5 b))

def tek (h : Hukum) : MinimalOzet :=
  from5 (YorumOzeti5.tek h)

def ozetle {R : Type} (yorumlar : List R) (eval : R → Hukum) : MinimalOzet :=
  yorumlar.foldr (fun r acc => (tek (eval r)).birlestir acc) .bos

def hukmeDonustur (m : MinimalOzet) : Hukum :=
  (to5 m).hukmeDonustur

theorem from5_to5 (m : MinimalOzet) : from5 (to5 m) = m := by
  cases m <;> rfl

private theorem from5_to5_birlestir_eq (a b : YorumOzeti5) :
    from5 (a.birlestir b) = from5 ((to5 (from5 a)).birlestir (to5 (from5 b))) := by
  rcases a with ⟨s1, i1, a1, e1, n1⟩
  rcases b with ⟨s2, i2, a2, e2, n2⟩
  cases s1 <;> cases i1 <;> cases a1 <;> cases e1 <;> cases n1 <;>
    cases s2 <;> cases i2 <;> cases a2 <;> cases e2 <;> cases n2 <;> rfl

theorem from5_birlestir (a b : YorumOzeti5) :
    from5 (a.birlestir b) = (from5 a).birlestir (from5 b) :=
  from5_to5_birlestir_eq a b

theorem hukmeDonustur_from5 (o : YorumOzeti5) :
    (from5 o).hukmeDonustur = o.hukmeDonustur := by
  rcases o with ⟨s, i, a, e, n⟩
  cases s <;> cases i <;> cases a <;> cases e <;> cases n <;> rfl

theorem birlestir_bos_sol (a : MinimalOzet) : birlestir .bos a = a := by
  cases a <;> rfl

theorem birlestir_bos_sag (a : MinimalOzet) : birlestir a .bos = a := by
  cases a <;> rfl

theorem birlestir_comm (a b : MinimalOzet) : birlestir a b = birlestir b a := by
  simp [birlestir, YorumOzeti5.birlestir_comm]

theorem birlestir_idem (a : MinimalOzet) : birlestir a a = a := by
  simp [birlestir, YorumOzeti5.birlestir_idem, from5_to5]

theorem birlestir_assoc (a b c : MinimalOzet) :
    birlestir (birlestir a b) c = birlestir a (birlestir b c) := by
  change from5 ((to5 (from5 ((to5 a).birlestir (to5 b)))).birlestir (to5 c)) =
         from5 ((to5 a).birlestir (to5 (from5 ((to5 b).birlestir (to5 c)))))
  have h1 := (from5_birlestir ((to5 a).birlestir (to5 b)) (to5 c)).symm
  have h2 := (from5_birlestir (to5 a) ((to5 b).birlestir (to5 c))).symm
  simp only [birlestir, from5_to5] at h1 h2
  rw [h1, YorumOzeti5.birlestir_assoc, ← h2]

theorem from5_ozetle {R : Type} (xs : List R) (eval : R → Hukum) :
    from5 (YorumOzeti5.ozetle xs eval) = ozetle xs eval := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    simp only [YorumOzeti5.ozetle, ozetle, List.foldr_cons] at ih ⊢
    rw [from5_birlestir, ih]
    rfl

theorem ozetle_append {R : Type} (xs ys : List R) (eval : R → Hukum) :
    ozetle (xs ++ ys) eval = (ozetle xs eval).birlestir (ozetle ys eval) := by
  rw [← from5_ozetle, YorumOzeti5.ozetle_append, from5_birlestir, from5_ozetle, from5_ozetle]

theorem ozetle_hukmeDonustur_sinif_denk {R : Type} (yorumlar : List R) (eval : R → Hukum) :
    (ozetle yorumlar eval).hukmeDonustur.sinif = (Hukum.yorumUzayiDegerlendir yorumlar eval).sinif := by
  rw [← from5_ozetle, hukmeDonustur_from5]
  exact YorumOzeti5.ozetle_hukmeDonustur_sinif_denk yorumlar eval

theorem ozetle_hukmeDonustur_sebep_denk {R : Type} (yorumlar : List R) (eval : R → Hukum) :
    (ozetle yorumlar eval).hukmeDonustur.sebep = (Hukum.yorumUzayiDegerlendir yorumlar eval).sebep := by
  rw [← from5_ozetle, hukmeDonustur_from5]
  exact YorumOzeti5.ozetle_hukmeDonustur_sebep_denk yorumlar eval

/-- Concrete reading batch realizing each of the 13 canonical Myhill-Nerode states. -/
def witnessBatch : MinimalOzet → List Hukum
  | .bos           => []
  | .normBoslugu   => [.belirsiz .normBoslugu []]
  | .eksikOlgu     => [.belirsiz .eksikOlgu []]
  | .acikDoku      => [.belirsiz .acikDoku []]
  | .saglandi      => [.saglandi []]
  | .saglandiNorm  => [.saglandi [], .belirsiz .normBoslugu []]
  | .saglandiEksik => [.saglandi [], .belirsiz .eksikOlgu []]
  | .saglandiAcik  => [.saglandi [], .belirsiz .acikDoku []]
  | .ihlal         => [.ihlal []]
  | .ihlalNorm     => [.ihlal [], .belirsiz .normBoslugu []]
  | .ihlalEksik    => [.ihlal [], .belirsiz .eksikOlgu []]
  | .ihlalAcik     => [.ihlal [], .belirsiz .acikDoku []]
  | .catisma       => [.catisma []]

private theorem ozetle_witnessBatch (m : MinimalOzet) :
    ozetle (witnessBatch m) id = m := by
  cases m <;> rfl

/-- Observable output `(sinif, sebep)` of a canonical state. -/
def gozlem (m : MinimalOzet) : HukumSinifi × Option BelirsizlikSebebi :=
  (m.hukmeDonustur.sinif, m.hukmeDonustur.sebep)

private def isSeparating (m1 m2 : MinimalOzet) : Bool :=
  all13.any (fun s => gozlem (m1.birlestir s) != gozlem (m2.birlestir s))

private theorem all13_pairwise_separable_bool :
    all13.all (fun m1 => all13.all (fun m2 => (m1 == m2) || isSeparating m1 m2)) = true := by
  decide

private theorem mem_all13 (m : MinimalOzet) : m ∈ all13 := by
  cases m <;> decide

/-- Exact Myhill-Nerode minimality: every two distinct states among the 13 are separated
on `(.sinif, .sebep)` by some suffix batch (so no two of the 13 states can be merged). -/
theorem myhill_nerode_13_states_distinct (m1 m2 : MinimalOzet) (hne : m1 ≠ m2) :
    ∃ s : MinimalOzet, gozlem (m1.birlestir s) ≠ gozlem (m2.birlestir s) := by
  have hall := List.all_eq_true.mp all13_pairwise_separable_bool m1 (mem_all13 m1)
  have hpair := List.all_eq_true.mp hall m2 (mem_all13 m2)
  have hneq_b : (m1 == m2) = false := beq_false_of_ne hne
  rw [hneq_b, Bool.false_or] at hpair
  obtain ⟨s, _, hsep⟩ := List.any_eq_true.mp hpair
  exact ⟨s, fun heq => by simp [heq] at hsep⟩

/-- Constructive zero-Mathlib pigeonhole principle on `Fin n`. -/
private theorem filter_ne_length_succ {α : Type} [DecidableEq α] (a : α) :
    ∀ (xs : List α), xs.Pairwise (· ≠ ·) → xs.length ≤ (xs.filter (fun x => decide (x ≠ a))).length + 1
  | [], _ => Nat.zero_le _
  | x :: rest, hpair => by
    have hcons := List.pairwise_cons.mp hpair
    by_cases hxa : x = a
    · subst hxa
      have hrest : rest.filter (fun y => decide (y ≠ x)) = rest := by
        apply List.filter_eq_self.mpr
        intro y hy
        exact decide_eq_true (Ne.symm (hcons.1 y hy))
      have hdx : decide (x ≠ x) = false := decide_eq_false (fun h => h rfl)
      simp only [List.filter_cons, hdx, Bool.false_eq_true, ↓reduceIte, hrest, List.length_cons]
      exact Nat.le_refl _
    · have ih := filter_ne_length_succ a rest hcons.2
      have hdx : decide (x ≠ a) = true := decide_eq_true hxa
      simp only [List.filter_cons, hdx, ↓reduceIte, List.length_cons]
      omega

private theorem map_fin_drop_last {n : Nat} :
    ∀ (xs : List (Fin (n + 1))), xs.Pairwise (· ≠ ·) →
      (∀ x ∈ xs, x ≠ Fin.last n) →
      ∃ ys : List (Fin n), ys.Pairwise (· ≠ ·) ∧ ys.length = xs.length
  | [], _, _ => ⟨[], List.Pairwise.nil, rfl⟩
  | x :: rest, hpair, hne => by
    have hcons := List.pairwise_cons.mp hpair
    have hxlt : x.val < n := by
      have h1 : x.val < n + 1 := x.isLt
      have h2 : x.val ≠ n := fun hv => hne x (by simp) (Fin.ext hv)
      omega
    obtain ⟨ys, hysp, hysl⟩ := map_fin_drop_last rest hcons.2 (fun y hy => hne y (by simp [hy]))
    let x' : Fin n := ⟨x.val, hxlt⟩
    have hmaps : ∀ (zs : List (Fin (n + 1))), zs.Pairwise (· ≠ ·) → (∀ z ∈ zs, z ≠ Fin.last n) →
        ∃ ws : List (Fin n), ws.Pairwise (· ≠ ·) ∧ ws.length = zs.length ∧
        (∀ w ∈ ws, ∃ z ∈ zs, z.val = w.val) := by
      intro zs
      induction zs with
      | nil => intro _ _; exact ⟨[], List.Pairwise.nil, rfl, by simp⟩
      | cons z zs' ihz =>
        intro hzp hzne
        have hzc := List.pairwise_cons.mp hzp
        have hzlt : z.val < n := by
          have h1 := z.isLt
          have h2 : z.val ≠ n := fun hv => hzne z (by simp) (Fin.ext hv)
          omega
        obtain ⟨ws', hwsp, hwsl, hwsm⟩ := ihz hzc.2 (fun u hu => hzne u (by simp [hu]))
        refine ⟨⟨z.val, hzlt⟩ :: ws', List.pairwise_cons.mpr ⟨?_, hwsp⟩, by simp [hwsl], ?_⟩
        · intro w hw heqw
          obtain ⟨u, hu, huv⟩ := hwsm w hw
          have hzu : z = u := Fin.ext (by
            have hval := congrArg Fin.val heqw
            exact hval.trans huv.symm)
          exact hzc.1 u hu hzu
        · intro w hw
          rcases List.mem_cons.mp hw with rfl | hmem
          · exact ⟨z, by simp, rfl⟩
          · obtain ⟨u, hu, huv⟩ := hwsm w hmem
            exact ⟨u, by simp [hu], huv⟩
    obtain ⟨ws, hwsp, hwsl, _⟩ := hmaps (x :: rest) hpair hne
    exact ⟨ws, hwsp, hwsl⟩

private theorem fin_pairwise_length_le :
    ∀ {n : Nat} (xs : List (Fin n)), xs.Pairwise (· ≠ ·) → xs.length ≤ n
  | 0, [], _ => Nat.zero_le 0
  | 0, x :: _, _ => Fin.elim0 x
  | n + 1, xs, hpair => by
    let filtered := xs.filter (fun x => decide (x ≠ Fin.last n))
    have hfp : filtered.Pairwise (· ≠ ·) := hpair.filter _
    have hfne : ∀ x ∈ filtered, x ≠ Fin.last n := by
      intro x hx
      have hmem := (List.mem_filter.mp hx).2
      exact of_decide_eq_true hmem
    obtain ⟨ys, hysp, hysl⟩ := map_fin_drop_last filtered hfp hfne
    have hyle : ys.length ≤ n := fin_pairwise_length_le ys hysp
    have hle1 := filter_ne_length_succ (Fin.last n) xs hpair
    have hflen : filtered.length = (xs.filter (fun x => decide (x ≠ Fin.last n))).length := rfl
    omega

private theorem not_pairwise_exists_eq {α β : Type} [DecidableEq α] [DecidableEq β] (f : α → β) :
    ∀ (xs : List α), xs.Pairwise (· ≠ ·) → ¬ (xs.map f).Pairwise (· ≠ ·) →
      ∃ a ∈ xs, ∃ b ∈ xs, a ≠ b ∧ f a = f b
  | [], _, hnot => False.elim (hnot List.Pairwise.nil)
  | x :: rest, hpair, hnot => by
    have hcons := List.pairwise_cons.mp hpair
    by_cases hhit : ∃ y ∈ rest, f x = f y
    · obtain ⟨y, hy, hfeq⟩ := hhit
      exact ⟨x, by simp, y, by simp [hy], hcons.1 y hy, hfeq⟩
    · have hrest_not : ¬ (rest.map f).Pairwise (· ≠ ·) := by
        intro hrp
        apply hnot
        rw [List.map_cons, List.pairwise_cons]
        refine ⟨?_, hrp⟩
        intro b hb heq
        obtain ⟨y, hy, rfl⟩ := List.mem_map.mp hb
        exact hhit ⟨y, hy, heq⟩
      obtain ⟨a, ha, b, hb, hab, hfeq⟩ := not_pairwise_exists_eq f rest hcons.2 hrest_not
      exact ⟨a, by simp [ha], b, by simp [hb], hab, hfeq⟩

private theorem all13_pairwise_ne : all13.Pairwise (· ≠ ·) := by decide

/-- Tight general lower bound: NO compositional summary with fewer than `13` states (`n < 13`)
can recover `(.sinif, .sebep)` for arbitrary batch concatenations. -/
theorem minimal_state_count_lower_bound (n : Nat) (hn : n < 13) :
    ¬ ∃ (enc : List Hukum → Fin n) (merge : Fin n → Fin n → Fin n)
        (out : Fin n → HukumSinifi × Option BelirsizlikSebebi),
      (∀ xs ys, enc (xs ++ ys) = merge (enc xs) (enc ys)) ∧
      (∀ xs, out (enc xs) = ((Hukum.yorumUzayiDegerlendir xs id).sinif,
                             (Hukum.yorumUzayiDegerlendir xs id).sebep)) := by
  intro ⟨enc, merge, out, hmerge, hout⟩
  let f : MinimalOzet → Fin n := fun m => enc (witnessBatch m)
  have hnot_pw : ¬ (all13.map f).Pairwise (· ≠ ·) := by
    intro hpw
    have hle := fin_pairwise_length_le (all13.map f) hpw
    simp [all13] at hle
    omega
  obtain ⟨m1, _, m2, _, hne, hfeq⟩ := not_pairwise_exists_eq f all13 all13_pairwise_ne hnot_pw
  obtain ⟨s, hsep⟩ := myhill_nerode_13_states_distinct m1 m2 hne
  have h1 := hout (witnessBatch m1 ++ witnessBatch s)
  have h2 := hout (witnessBatch m2 ++ witnessBatch s)
  rw [hmerge, show enc (witnessBatch m1) = enc (witnessBatch m2) from hfeq, ← hmerge] at h1
  have hobs_eq : ((Hukum.yorumUzayiDegerlendir (witnessBatch m1 ++ witnessBatch s) id).sinif,
                  (Hukum.yorumUzayiDegerlendir (witnessBatch m1 ++ witnessBatch s) id).sebep) =
                 ((Hukum.yorumUzayiDegerlendir (witnessBatch m2 ++ witnessBatch s) id).sinif,
                  (Hukum.yorumUzayiDegerlendir (witnessBatch m2 ++ witnessBatch s) id).sebep) :=
    h1.symm.trans h2
  have hg1 : gozlem (m1.birlestir s) =
      ((Hukum.yorumUzayiDegerlendir (witnessBatch m1 ++ witnessBatch s) id).sinif,
       (Hukum.yorumUzayiDegerlendir (witnessBatch m1 ++ witnessBatch s) id).sebep) := by
    simp only [gozlem]
    rw [← ozetle_hukmeDonustur_sinif_denk, ← ozetle_hukmeDonustur_sebep_denk,
        ozetle_append, ozetle_witnessBatch, ozetle_witnessBatch]
  have hg2 : gozlem (m2.birlestir s) =
      ((Hukum.yorumUzayiDegerlendir (witnessBatch m2 ++ witnessBatch s) id).sinif,
       (Hukum.yorumUzayiDegerlendir (witnessBatch m2 ++ witnessBatch s) id).sebep) := by
    simp only [gozlem]
    rw [← ozetle_hukmeDonustur_sinif_denk, ← ozetle_hukmeDonustur_sebep_denk,
        ozetle_append, ozetle_witnessBatch, ozetle_witnessBatch]
  exact hsep (hg1.trans (hobs_eq.trans hg2.symm))

/-- Explicit 3-bit (`Fin 8`) impossibility corollary: `4` bits is strictly optimal for custom merge. -/
theorem three_bit_custom_merge_impossible :
    ¬ ∃ (enc : List Hukum → Fin 8) (merge : Fin 8 → Fin 8 → Fin 8)
        (out : Fin 8 → HukumSinifi × Option BelirsizlikSebebi),
      (∀ xs ys, enc (xs ++ ys) = merge (enc xs) (enc ys)) ∧
      (∀ xs, out (enc xs) = ((Hukum.yorumUzayiDegerlendir xs id).sinif,
                             (Hukum.yorumUzayiDegerlendir xs id).sebep)) :=
  minimal_state_count_lower_bound 8 (by decide)

private theorem bitvec_exists_diff_bit {w : Nat} (a b : BitVec w) (hne : a ≠ b) :
    ∃ k : Fin w, a.getLsbD k.val ≠ b.getLsbD k.val := by
  by_cases hex : ∃ k : Fin w, a.getLsbD k.val ≠ b.getLsbD k.val
  · exact hex
  · exfalso
    apply hne
    apply BitVec.eq_of_getLsbD_eq
    intro i hi
    by_cases hEq : a.getLsbD i = b.getLsbD i
    · exact hEq
    · exact False.elim (hex ⟨⟨i, hi⟩, hEq⟩)

private theorem bitvec_or_strict_bit {w : Nat} (a x : BitVec w) (hne : a ≠ a ||| x) :
    ∃ k : Fin w, a.getLsbD k.val = false ∧ x.getLsbD k.val = true := by
  obtain ⟨k, hk⟩ := bitvec_exists_diff_bit a (a ||| x) hne
  rw [BitVec.getLsbD_or] at hk
  match ha : a.getLsbD k.val, hx : x.getLsbD k.val with
  | false, true => exact ⟨k, ha, hx⟩
  | false, false => rw [ha, hx] at hk; exact False.elim (hk rfl)
  | true, false => rw [ha, hx] at hk; exact False.elim (hk rfl)
  | true, true => rw [ha, hx] at hk; exact False.elim (hk rfl)

/-- Tight bitwise-OR lower bound: NO pure bitwise-OR encoding (`BitVec w`, `|||`) of width `w < 5`
can recover `(.sinif, .sebep)` for arbitrary reading lists (`5` bits is strictly optimal for bitwise OR). -/
theorem bitwise_or_width_lower_bound (w : Nat) (hw : w < 5) :
    ¬ ∃ (enc : Hukum → BitVec w) (out : BitVec w → HukumSinifi × Option BelirsizlikSebebi),
      ∀ xs : List Hukum,
        out (xs.foldr (fun h acc => enc h ||| acc) (0#w)) =
          ((Hukum.yorumUzayiDegerlendir xs id).sinif,
           (Hukum.yorumUzayiDegerlendir xs id).sebep) := by
  intro ⟨enc, out, hout⟩
  let mS := enc (.saglandi [])
  let mI := enc (.ihlal [])
  let mN := enc (.belirsiz .normBoslugu [])
  let mE := enc (.belirsiz .eksikOlgu [])
  let mA := enc (.belirsiz .acikDoku [])
  let u0 : BitVec w := 0#w
  let u1 : BitVec w := mN
  let u2 : BitVec w := u1 ||| mE
  let u3 : BitVec w := u2 ||| mA
  have h01 : u0 ≠ u0 ||| mN := by
    intro heq
    have hs0 := hout [.saglandi []]
    have hs1 := hout [.saglandi [], .belirsiz .normBoslugu []]
    simp only [List.foldr_cons, List.foldr_nil, Hukum.yorumUzayiDegerlendir, Hukum.sinif, Hukum.sebep] at hs0 hs1
    have hfold : mS ||| u0 = mS ||| (mN ||| u0) := by
      have hcomm : mN ||| u0 = u0 ||| mN := by
        apply BitVec.eq_of_getLsbD_eq; intro i _; simp [BitVec.getLsbD_or, Bool.or_comm]
      rw [hcomm, ← heq]
    have hcontra : (HukumSinifi.saglandi, (none : Option BelirsizlikSebebi)) =
                   (.belirsiz, some .normBoslugu) := by
      calc (HukumSinifi.saglandi, none)
          = out (mS ||| u0) := hs0.symm
        _ = out (mS ||| (mN ||| u0)) := congrArg out hfold
        _ = (.belirsiz, some .normBoslugu) := hs1
    exact absurd hcontra (by decide)
  have h12 : u1 ≠ u1 ||| mE := by
    intro heq
    have h1 := hout [.belirsiz .normBoslugu []]
    have h2 := hout [.belirsiz .normBoslugu [], .belirsiz .eksikOlgu []]
    simp only [List.foldr_cons, List.foldr_nil, Hukum.yorumUzayiDegerlendir, Hukum.sinif, Hukum.sebep] at h1 h2
    have hfold : mN ||| u0 = mN ||| (mE ||| u0) := by
      have ha : mN ||| u0 = u1 := by
        apply BitVec.eq_of_getLsbD_eq; intro i _; simp [u0, u1, BitVec.getLsbD_or, BitVec.getLsbD_zero]
      have hb : mN ||| (mE ||| u0) = u1 ||| mE := by
        apply BitVec.eq_of_getLsbD_eq; intro i _; simp [u0, u1, BitVec.getLsbD_or, BitVec.getLsbD_zero]
      rw [ha, hb]; exact heq
    have hcontra : (HukumSinifi.belirsiz, some BelirsizlikSebebi.normBoslugu) =
                   (.belirsiz, some .eksikOlgu) := by
      calc (HukumSinifi.belirsiz, some BelirsizlikSebebi.normBoslugu)
          = out (mN ||| u0) := h1.symm
        _ = out (mN ||| (mE ||| u0)) := congrArg out hfold
        _ = (.belirsiz, some .eksikOlgu) := h2
    exact absurd hcontra (by decide)
  have h23 : u2 ≠ u2 ||| mA := by
    intro heq
    have h1 := hout [.belirsiz .normBoslugu [], .belirsiz .eksikOlgu []]
    have h2 := hout [.belirsiz .normBoslugu [], .belirsiz .eksikOlgu [], .belirsiz .acikDoku []]
    simp only [List.foldr_cons, List.foldr_nil, Hukum.yorumUzayiDegerlendir, Hukum.sinif, Hukum.sebep] at h1 h2
    have hfold : mN ||| (mE ||| u0) = mN ||| (mE ||| (mA ||| u0)) := by
      have ha : mN ||| (mE ||| u0) = u2 := by
        apply BitVec.eq_of_getLsbD_eq; intro i _; simp [u0, u1, u2, BitVec.getLsbD_or, BitVec.getLsbD_zero]
      have hb : mN ||| (mE ||| (mA ||| u0)) = u2 ||| mA := by
        apply BitVec.eq_of_getLsbD_eq; intro i _; simp [u0, u1, u2, BitVec.getLsbD_or, BitVec.getLsbD_zero, Bool.or_assoc]
      rw [ha, hb]; exact heq
    have hcontra : (HukumSinifi.belirsiz, some BelirsizlikSebebi.eksikOlgu) =
                   (.belirsiz, some .acikDoku) := by
      calc (HukumSinifi.belirsiz, some BelirsizlikSebebi.eksikOlgu)
          = out (mN ||| (mE ||| u0)) := h1.symm
        _ = out (mN ||| (mE ||| (mA ||| u0))) := congrArg out hfold
        _ = (.belirsiz, some .acikDoku) := h2
    exact absurd hcontra (by decide)
  have hSI_I : (u3 ||| mS) ≠ (u3 ||| mS) ||| mI := by
    intro heq
    have h1 := hout [.belirsiz .normBoslugu [], .belirsiz .eksikOlgu [], .belirsiz .acikDoku [], .saglandi []]
    have h2 := hout [.belirsiz .normBoslugu [], .belirsiz .eksikOlgu [], .belirsiz .acikDoku [], .saglandi [], .ihlal []]
    simp only [List.foldr_cons, List.foldr_nil, Hukum.yorumUzayiDegerlendir, Hukum.sinif, Hukum.sebep] at h1 h2
    have hfold : mN ||| (mE ||| (mA ||| (mS ||| u0))) = mN ||| (mE ||| (mA ||| (mS ||| (mI ||| u0)))) := by
      have ha : mN ||| (mE ||| (mA ||| (mS ||| u0))) = u3 ||| mS := by
        apply BitVec.eq_of_getLsbD_eq; intro i _; simp [u0, u1, u2, u3, BitVec.getLsbD_or, BitVec.getLsbD_zero, Bool.or_assoc]
      have hb : mN ||| (mE ||| (mA ||| (mS ||| (mI ||| u0)))) = (u3 ||| mS) ||| mI := by
        apply BitVec.eq_of_getLsbD_eq; intro i _; simp [u0, u1, u2, u3, BitVec.getLsbD_or, BitVec.getLsbD_zero, Bool.or_assoc]
      rw [ha, hb]; exact heq
    have hcontra : (HukumSinifi.belirsiz, some BelirsizlikSebebi.acikDoku) = (.catisma, none) := by
      calc (HukumSinifi.belirsiz, some BelirsizlikSebebi.acikDoku)
          = out (mN ||| (mE ||| (mA ||| (mS ||| u0)))) := h1.symm
        _ = out (mN ||| (mE ||| (mA ||| (mS ||| (mI ||| u0))))) := congrArg out hfold
        _ = (.catisma, none) := h2
    exact absurd hcontra (by decide)
  have hSI_S : (u3 ||| mI) ≠ (u3 ||| mI) ||| mS := by
    intro heq
    have h1 := hout [.belirsiz .normBoslugu [], .belirsiz .eksikOlgu [], .belirsiz .acikDoku [], .ihlal []]
    have h2 := hout [.belirsiz .normBoslugu [], .belirsiz .eksikOlgu [], .belirsiz .acikDoku [], .ihlal [], .saglandi []]
    simp only [List.foldr_cons, List.foldr_nil, Hukum.yorumUzayiDegerlendir, Hukum.sinif, Hukum.sebep] at h1 h2
    have hfold : mN ||| (mE ||| (mA ||| (mI ||| u0))) = mN ||| (mE ||| (mA ||| (mI ||| (mS ||| u0)))) := by
      have ha : mN ||| (mE ||| (mA ||| (mI ||| u0))) = u3 ||| mI := by
        apply BitVec.eq_of_getLsbD_eq; intro i _; simp [u0, u1, u2, u3, BitVec.getLsbD_or, BitVec.getLsbD_zero, Bool.or_assoc]
      have hb : mN ||| (mE ||| (mA ||| (mI ||| (mS ||| u0)))) = (u3 ||| mI) ||| mS := by
        apply BitVec.eq_of_getLsbD_eq; intro i _; simp [u0, u1, u2, u3, BitVec.getLsbD_or, BitVec.getLsbD_zero, Bool.or_assoc]
      rw [ha, hb]; exact heq
    have hcontra : (HukumSinifi.belirsiz, some BelirsizlikSebebi.acikDoku) = (.catisma, none) := by
      calc (HukumSinifi.belirsiz, some BelirsizlikSebebi.acikDoku)
          = out (mN ||| (mE ||| (mA ||| (mI ||| u0)))) := h1.symm
        _ = out (mN ||| (mE ||| (mA ||| (mI ||| (mS ||| u0))))) := congrArg out hfold
        _ = (.catisma, none) := h2
    exact absurd hcontra (by decide)
  obtain ⟨k1, _, hk1_n⟩ := bitvec_or_strict_bit u0 mN h01
  obtain ⟨k2, hk2_u1, hk2_e⟩ := bitvec_or_strict_bit u1 mE h12
  obtain ⟨k3, hk3_u2, hk3_a⟩ := bitvec_or_strict_bit u2 mA h23
  obtain ⟨pI, hpI_u3s, hpI_i⟩ := bitvec_or_strict_bit (u3 ||| mS) mI hSI_I
  obtain ⟨pS, hpS_u3i, hpS_s⟩ := bitvec_or_strict_bit (u3 ||| mI) mS hSI_S
  have hk2_u2 : u2.getLsbD k2.val = true := by simp [u2, BitVec.getLsbD_or, hk2_e]
  have hk3_u1 : u1.getLsbD k3.val = false := by
    simp only [u2, BitVec.getLsbD_or, Bool.or_eq_false_iff] at hk3_u2; exact hk3_u2.1
  have hk3_u3 : u3.getLsbD k3.val = true := by simp [u3, BitVec.getLsbD_or, hk3_a]
  have hpI_split : u3.getLsbD pI.val = false ∧ mS.getLsbD pI.val = false := by
    simpa [BitVec.getLsbD_or, Bool.or_eq_false_iff] using hpI_u3s
  have hpS_split : u3.getLsbD pS.val = false ∧ mI.getLsbD pS.val = false := by
    simpa [BitVec.getLsbD_or, Bool.or_eq_false_iff] using hpS_u3i
  have hpI_u2 : u2.getLsbD pI.val = false := by
    have h := hpI_split.1; simp only [u3, BitVec.getLsbD_or, Bool.or_eq_false_iff] at h; exact h.1
  have hpI_u1 : u1.getLsbD pI.val = false := by
    simp only [u2, BitVec.getLsbD_or, Bool.or_eq_false_iff] at hpI_u2; exact hpI_u2.1
  have hpS_u2 : u2.getLsbD pS.val = false := by
    have h := hpS_split.1; simp only [u3, BitVec.getLsbD_or, Bool.or_eq_false_iff] at h; exact h.1
  have hpS_u1 : u1.getLsbD pS.val = false := by
    simp only [u2, BitVec.getLsbD_or, Bool.or_eq_false_iff] at hpS_u2; exact hpS_u2.1
  have hpw5 : ([k1, k2, k3, pS, pI] : List (Fin w)).Pairwise (· ≠ ·) := by
    refine List.pairwise_cons.mpr ⟨?_, List.pairwise_cons.mpr ⟨?_, List.pairwise_cons.mpr ⟨?_, List.pairwise_cons.mpr ⟨?_, List.pairwise_singleton _ _⟩⟩⟩⟩
    · intro x hx heq; subst heq
      rcases List.mem_cons.mp hx with rfl | hx
      · exact Bool.noConfusion (hk1_n.symm.trans hk2_u1)
      · rcases List.mem_cons.mp hx with rfl | hx
        · exact Bool.noConfusion (hk1_n.symm.trans hk3_u1)
        · rcases List.mem_cons.mp hx with rfl | hx
          · exact Bool.noConfusion (hk1_n.symm.trans hpS_u1)
          · rcases List.mem_singleton.mp hx with rfl
            exact Bool.noConfusion (hk1_n.symm.trans hpI_u1)
    · intro x hx heq; subst heq
      rcases List.mem_cons.mp hx with rfl | hx
      · exact Bool.noConfusion (hk2_u2.symm.trans hk3_u2)
      · rcases List.mem_cons.mp hx with rfl | hx
        · exact Bool.noConfusion (hk2_u2.symm.trans hpS_u2)
        · rcases List.mem_singleton.mp hx with rfl
          exact Bool.noConfusion (hk2_u2.symm.trans hpI_u2)
    · intro x hx heq; subst heq
      rcases List.mem_cons.mp hx with rfl | hx
      · exact Bool.noConfusion (hk3_u3.symm.trans hpS_split.1)
      · rcases List.mem_singleton.mp hx with rfl
        exact Bool.noConfusion (hk3_u3.symm.trans hpI_split.1)
    · intro x hx heq; subst heq
      rcases List.mem_singleton.mp hx with rfl
      exact Bool.noConfusion (hpS_s.symm.trans hpI_split.2)
  have h5le : ([k1, k2, k3, pS, pI] : List (Fin w)).length ≤ w := fin_pairwise_length_le _ hpw5
  simp at h5le
  omega

/-- Explicit 4-bit (`BitVec 4`) bitwise-OR impossibility corollary: `5` bits is strictly optimal for bitwise OR. -/
theorem four_bit_bitwise_or_impossible :
    ¬ ∃ (enc : Hukum → BitVec 4) (out : BitVec 4 → HukumSinifi × Option BelirsizlikSebebi),
      ∀ xs : List Hukum,
        out (xs.foldr (fun h acc => enc h ||| acc) (0#4)) =
          ((Hukum.yorumUzayiDegerlendir xs id).sinif,
           (Hukum.yorumUzayiDegerlendir xs id).sebep) :=
  bitwise_or_width_lower_bound 4 (by decide)

end MinimalOzet

end TrLaw.Logic