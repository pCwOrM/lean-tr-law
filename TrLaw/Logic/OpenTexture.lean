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

end TrLaw.Logic