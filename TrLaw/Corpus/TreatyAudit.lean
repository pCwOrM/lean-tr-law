import TrLaw.Struct.Basic

/-!
# TrLaw.Corpus.TreatyAudit: Machine-Checked Audit of Official UN & ECHR Treaty PDFs

Copyright 2026 ITouch Systems (Cukurova University Technopark).
Licensed under the Apache License, Version 2.0.

Generated deterministically by `tools/build_treaty_corpus.py` from 6 official
primary PDFs (UNTS Vol. 999 ICCPR/OP-ICCPR, UN Docs GC 29/32/34, CoE ECHR EN/TR).
-/

namespace TrLaw.Corpus.TreatyAudit
set_option maxRecDepth 8192

inductive TreatyDoc where
  | iccpr | opIccpr | echrEn | echrTr | gc29 | gc32 | gc34
  deriving DecidableEq, Repr, Inhabited

structure TreatyCrossRef where
  srcDoc  : TreatyDoc
  srcUnit : Nat
  tgtDoc  : TreatyDoc
  tgtArt  : Nat
  deriving DecidableEq, Repr, Inhabited

def iccprArticles : List Nat := [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52, 53]
def opIccprArticles : List Nat := [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14]
def echrEnArticles : List Nat := [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59]
def echrTrArticles : List Nat := [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59]
def gc29ParaCount : Nat := 17
def gc32ParaCount : Nat := 65
def gc34ParaCount : Nat := 52

def iccprInternalRefs : List TreatyCrossRef :=
  [ ⟨.iccpr, 2, .iccpr, 41⟩
  , ⟨.iccpr, 4, .iccpr, 6⟩
  , ⟨.iccpr, 4, .iccpr, 7⟩
  , ⟨.iccpr, 4, .iccpr, 8⟩
  , ⟨.iccpr, 20, .iccpr, 2⟩
  , ⟨.iccpr, 20, .iccpr, 6⟩
  , ⟨.iccpr, 20, .iccpr, 9⟩
  , ⟨.iccpr, 20, .iccpr, 10⟩
  , ⟨.iccpr, 20, .iccpr, 13⟩
  , ⟨.iccpr, 20, .iccpr, 14⟩
  , ⟨.iccpr, 20, .iccpr, 15⟩
  , ⟨.iccpr, 20, .iccpr, 16⟩
  , ⟨.iccpr, 20, .iccpr, 19⟩
  , ⟨.iccpr, 20, .iccpr, 20⟩
  , ⟨.iccpr, 20, .iccpr, 21⟩
  , ⟨.iccpr, 20, .iccpr, 22⟩
  , ⟨.iccpr, 20, .iccpr, 26⟩
  , ⟨.iccpr, 20, .iccpr, 28⟩
  , ⟨.iccpr, 20, .iccpr, 41⟩
  , ⟨.iccpr, 20, .iccpr, 48⟩
  , ⟨.iccpr, 25, .iccpr, 2⟩
  , ⟨.iccpr, 29, .iccpr, 28⟩
  , ⟨.iccpr, 30, .iccpr, 34⟩
  , ⟨.iccpr, 32, .iccpr, 30⟩
  , ⟨.iccpr, 34, .iccpr, 29⟩
  , ⟨.iccpr, 34, .iccpr, 33⟩
  , ⟨.iccpr, 42, .iccpr, 36⟩
  , ⟨.iccpr, 42, .iccpr, 41⟩
  , ⟨.iccpr, 43, .iccpr, 42⟩
  , ⟨.iccpr, 52, .iccpr, 48⟩
  , ⟨.iccpr, 52, .iccpr, 49⟩
  , ⟨.iccpr, 52, .iccpr, 51⟩
  , ⟨.iccpr, 53, .iccpr, 1⟩
  , ⟨.iccpr, 53, .iccpr, 2⟩
  , ⟨.iccpr, 53, .iccpr, 10⟩
  , ⟨.iccpr, 53, .iccpr, 14⟩
  , ⟨.iccpr, 53, .iccpr, 23⟩
  , ⟨.iccpr, 53, .iccpr, 25⟩
  , ⟨.iccpr, 53, .iccpr, 26⟩
  , ⟨.iccpr, 53, .iccpr, 48⟩
  ]

def echrInternalRefs : List TreatyCrossRef :=
  [ ⟨.echrEn, 1, .echrEn, 10⟩
  , ⟨.echrEn, 2, .echrEn, 1⟩
  , ⟨.echrEn, 2, .echrEn, 15⟩
  , ⟨.echrEn, 2, .echrEn, 34⟩
  , ⟨.echrEn, 2, .echrEn, 56⟩
  , ⟨.echrEn, 3, .echrEn, 1⟩
  , ⟨.echrEn, 3, .echrEn, 15⟩
  , ⟨.echrEn, 3, .echrEn, 57⟩
  , ⟨.echrEn, 4, .echrEn, 5⟩
  , ⟨.echrEn, 4, .echrEn, 15⟩
  , ⟨.echrEn, 4, .echrEn, 56⟩
  , ⟨.echrEn, 4, .echrEn, 57⟩
  , ⟨.echrEn, 5, .echrEn, 1⟩
  , ⟨.echrEn, 5, .echrEn, 2⟩
  , ⟨.echrEn, 5, .echrEn, 3⟩
  , ⟨.echrEn, 5, .echrEn, 4⟩
  , ⟨.echrEn, 5, .echrEn, 34⟩
  , ⟨.echrEn, 5, .echrEn, 56⟩
  , ⟨.echrEn, 6, .echrEn, 1⟩
  , ⟨.echrEn, 6, .echrEn, 2⟩
  , ⟨.echrEn, 6, .echrEn, 5⟩
  , ⟨.echrEn, 6, .echrEn, 34⟩
  , ⟨.echrEn, 6, .echrEn, 56⟩
  , ⟨.echrEn, 7, .echrEn, 1⟩
  , ⟨.echrEn, 7, .echrEn, 6⟩
  , ⟨.echrEn, 8, .echrEn, 4⟩
  , ⟨.echrEn, 8, .echrEn, 7⟩
  , ⟨.echrEn, 8, .echrEn, 19⟩
  , ⟨.echrEn, 9, .echrEn, 5⟩
  , ⟨.echrEn, 9, .echrEn, 8⟩
  , ⟨.echrEn, 9, .echrEn, 57⟩
  , ⟨.echrEn, 10, .echrEn, 1⟩
  , ⟨.echrEn, 10, .echrEn, 6⟩
  , ⟨.echrEn, 10, .echrEn, 9⟩
  , ⟨.echrEn, 11, .echrEn, 8⟩
  , ⟨.echrEn, 11, .echrEn, 10⟩
  , ⟨.echrEn, 15, .echrEn, 2⟩
  , ⟨.echrEn, 15, .echrEn, 3⟩
  , ⟨.echrEn, 15, .echrEn, 4⟩
  , ⟨.echrEn, 16, .echrEn, 10⟩
  , ⟨.echrEn, 16, .echrEn, 11⟩
  , ⟨.echrEn, 16, .echrEn, 14⟩
  , ⟨.echrEn, 21, .echrEn, 22⟩
  , ⟨.echrEn, 25, .echrEn, 26⟩
  , ⟨.echrEn, 26, .echrEn, 43⟩
  , ⟨.echrEn, 27, .echrEn, 34⟩
  , ⟨.echrEn, 28, .echrEn, 34⟩
  , ⟨.echrEn, 29, .echrEn, 27⟩
  , ⟨.echrEn, 29, .echrEn, 28⟩
  , ⟨.echrEn, 29, .echrEn, 33⟩
  , ⟨.echrEn, 29, .echrEn, 34⟩
  , ⟨.echrEn, 31, .echrEn, 30⟩
  , ⟨.echrEn, 31, .echrEn, 33⟩
  , ⟨.echrEn, 31, .echrEn, 34⟩
  , ⟨.echrEn, 31, .echrEn, 43⟩
  , ⟨.echrEn, 31, .echrEn, 46⟩
  , ⟨.echrEn, 31, .echrEn, 47⟩
  , ⟨.echrEn, 32, .echrEn, 33⟩
  , ⟨.echrEn, 32, .echrEn, 34⟩
  , ⟨.echrEn, 32, .echrEn, 46⟩
  , ⟨.echrEn, 32, .echrEn, 47⟩
  , ⟨.echrEn, 35, .echrEn, 34⟩
  , ⟨.echrEn, 42, .echrEn, 44⟩
  , ⟨.echrEn, 44, .echrEn, 43⟩
  , ⟨.echrEn, 48, .echrEn, 47⟩
  , ⟨.echrEn, 51, .echrEn, 40⟩
  , ⟨.echrEn, 56, .echrEn, 34⟩
  , ⟨.echrEn, 58, .echrEn, 56⟩
  ]

def gcToIccprRefs : List TreatyCrossRef :=
  [ ⟨.gc29, 1, .iccpr, 4⟩
  , ⟨.gc29, 2, .iccpr, 4⟩
  , ⟨.gc29, 2, .iccpr, 40⟩
  , ⟨.gc29, 3, .iccpr, 4⟩
  , ⟨.gc29, 3, .iccpr, 5⟩
  , ⟨.gc29, 4, .iccpr, 4⟩
  , ⟨.gc29, 5, .iccpr, 4⟩
  , ⟨.gc29, 5, .iccpr, 12⟩
  , ⟨.gc29, 5, .iccpr, 21⟩
  , ⟨.gc29, 6, .iccpr, 4⟩
  , ⟨.gc29, 7, .iccpr, 4⟩
  , ⟨.gc29, 7, .iccpr, 6⟩
  , ⟨.gc29, 7, .iccpr, 7⟩
  , ⟨.gc29, 7, .iccpr, 8⟩
  , ⟨.gc29, 7, .iccpr, 11⟩
  , ⟨.gc29, 7, .iccpr, 15⟩
  , ⟨.gc29, 7, .iccpr, 16⟩
  , ⟨.gc29, 7, .iccpr, 18⟩
  , ⟨.gc29, 8, .iccpr, 2⟩
  , ⟨.gc29, 8, .iccpr, 3⟩
  , ⟨.gc29, 8, .iccpr, 4⟩
  , ⟨.gc29, 8, .iccpr, 14⟩
  , ⟨.gc29, 8, .iccpr, 26⟩
  , ⟨.gc29, 9, .iccpr, 4⟩
  , ⟨.gc29, 9, .iccpr, 5⟩
  , ⟨.gc29, 10, .iccpr, 4⟩
  , ⟨.gc29, 10, .iccpr, 40⟩
  , ⟨.gc29, 11, .iccpr, 4⟩
  , ⟨.gc29, 11, .iccpr, 6⟩
  , ⟨.gc29, 11, .iccpr, 7⟩
  , ⟨.gc29, 11, .iccpr, 11⟩
  , ⟨.gc29, 11, .iccpr, 18⟩
  , ⟨.gc29, 12, .iccpr, 4⟩
  , ⟨.gc29, 13, .iccpr, 4⟩
  , ⟨.gc29, 13, .iccpr, 7⟩
  , ⟨.gc29, 13, .iccpr, 10⟩
  , ⟨.gc29, 13, .iccpr, 12⟩
  , ⟨.gc29, 13, .iccpr, 18⟩
  , ⟨.gc29, 13, .iccpr, 20⟩
  , ⟨.gc29, 14, .iccpr, 2⟩
  , ⟨.gc29, 14, .iccpr, 4⟩
  , ⟨.gc29, 15, .iccpr, 4⟩
  , ⟨.gc29, 15, .iccpr, 6⟩
  , ⟨.gc29, 15, .iccpr, 14⟩
  , ⟨.gc29, 15, .iccpr, 15⟩
  , ⟨.gc29, 16, .iccpr, 4⟩
  , ⟨.gc29, 17, .iccpr, 2⟩
  , ⟨.gc29, 17, .iccpr, 4⟩
  , ⟨.gc29, 17, .iccpr, 6⟩
  , ⟨.gc29, 17, .iccpr, 7⟩
  , ⟨.gc29, 17, .iccpr, 9⟩
  , ⟨.gc29, 17, .iccpr, 12⟩
  , ⟨.gc29, 17, .iccpr, 16⟩
  , ⟨.gc29, 17, .iccpr, 19⟩
  , ⟨.gc29, 17, .iccpr, 26⟩
  , ⟨.gc29, 17, .iccpr, 27⟩
  , ⟨.gc29, 17, .iccpr, 38⟩
  , ⟨.gc32, 1, .iccpr, 14⟩
  , ⟨.gc32, 3, .iccpr, 14⟩
  , ⟨.gc32, 4, .iccpr, 14⟩
  , ⟨.gc32, 5, .iccpr, 14⟩
  , ⟨.gc32, 6, .iccpr, 4⟩
  , ⟨.gc32, 6, .iccpr, 6⟩
  , ⟨.gc32, 6, .iccpr, 7⟩
  , ⟨.gc32, 6, .iccpr, 14⟩
  , ⟨.gc32, 7, .iccpr, 14⟩
  , ⟨.gc32, 8, .iccpr, 14⟩
  , ⟨.gc32, 9, .iccpr, 4⟩
  , ⟨.gc32, 9, .iccpr, 14⟩
  , ⟨.gc32, 9, .iccpr, 15⟩
  , ⟨.gc32, 9, .iccpr, 41⟩
  , ⟨.gc32, 10, .iccpr, 2⟩
  , ⟨.gc32, 10, .iccpr, 14⟩
  , ⟨.gc32, 11, .iccpr, 14⟩
  , ⟨.gc32, 12, .iccpr, 14⟩
  , ⟨.gc32, 15, .iccpr, 7⟩
  , ⟨.gc32, 15, .iccpr, 14⟩
  , ⟨.gc32, 15, .iccpr, 24⟩
  , ⟨.gc32, 16, .iccpr, 53⟩
  , ⟨.gc32, 17, .iccpr, 14⟩
  , ⟨.gc32, 18, .iccpr, 14⟩
  , ⟨.gc32, 19, .iccpr, 14⟩
  , ⟨.gc32, 22, .iccpr, 14⟩
  , ⟨.gc32, 24, .iccpr, 14⟩
  , ⟨.gc32, 26, .iccpr, 14⟩
  , ⟨.gc32, 27, .iccpr, 14⟩
  , ⟨.gc32, 29, .iccpr, 14⟩
  , ⟨.gc32, 30, .iccpr, 14⟩
  , ⟨.gc32, 31, .iccpr, 9⟩
  , ⟨.gc32, 31, .iccpr, 14⟩
  , ⟨.gc32, 33, .iccpr, 7⟩
  , ⟨.gc32, 35, .iccpr, 14⟩
  , ⟨.gc32, 36, .iccpr, 14⟩
  , ⟨.gc32, 37, .iccpr, 14⟩
  , ⟨.gc32, 38, .iccpr, 14⟩
  , ⟨.gc32, 39, .iccpr, 7⟩
  , ⟨.gc32, 39, .iccpr, 14⟩
  , ⟨.gc32, 40, .iccpr, 14⟩
  , ⟨.gc32, 41, .iccpr, 7⟩
  , ⟨.gc32, 41, .iccpr, 14⟩
  , ⟨.gc32, 42, .iccpr, 14⟩
  , ⟨.gc32, 45, .iccpr, 14⟩
  , ⟨.gc32, 46, .iccpr, 14⟩
  , ⟨.gc32, 47, .iccpr, 14⟩
  , ⟨.gc32, 48, .iccpr, 14⟩
  , ⟨.gc32, 49, .iccpr, 14⟩
  , ⟨.gc32, 50, .iccpr, 14⟩
  , ⟨.gc32, 51, .iccpr, 14⟩
  , ⟨.gc32, 52, .iccpr, 14⟩
  , ⟨.gc32, 54, .iccpr, 14⟩
  , ⟨.gc32, 56, .iccpr, 14⟩
  , ⟨.gc32, 57, .iccpr, 14⟩
  , ⟨.gc32, 58, .iccpr, 2⟩
  , ⟨.gc32, 58, .iccpr, 14⟩
  , ⟨.gc32, 59, .iccpr, 6⟩
  , ⟨.gc32, 59, .iccpr, 14⟩
  , ⟨.gc32, 60, .iccpr, 7⟩
  , ⟨.gc32, 60, .iccpr, 14⟩
  , ⟨.gc32, 61, .iccpr, 7⟩
  , ⟨.gc32, 61, .iccpr, 9⟩
  , ⟨.gc32, 61, .iccpr, 20⟩
  , ⟨.gc32, 62, .iccpr, 13⟩
  , ⟨.gc32, 62, .iccpr, 14⟩
  , ⟨.gc32, 63, .iccpr, 12⟩
  , ⟨.gc32, 63, .iccpr, 14⟩
  , ⟨.gc32, 63, .iccpr, 19⟩
  , ⟨.gc32, 64, .iccpr, 14⟩
  , ⟨.gc32, 64, .iccpr, 25⟩
  , ⟨.gc32, 65, .iccpr, 2⟩
  , ⟨.gc32, 65, .iccpr, 3⟩
  , ⟨.gc32, 65, .iccpr, 14⟩
  , ⟨.gc32, 65, .iccpr, 26⟩
  , ⟨.gc34, 1, .iccpr, 19⟩
  , ⟨.gc34, 4, .iccpr, 17⟩
  , ⟨.gc34, 4, .iccpr, 18⟩
  , ⟨.gc34, 4, .iccpr, 25⟩
  , ⟨.gc34, 4, .iccpr, 27⟩
  , ⟨.gc34, 5, .iccpr, 4⟩
  , ⟨.gc34, 5, .iccpr, 18⟩
  , ⟨.gc34, 5, .iccpr, 19⟩
  , ⟨.gc34, 5, .iccpr, 41⟩
  , ⟨.gc34, 6, .iccpr, 19⟩
  , ⟨.gc34, 8, .iccpr, 19⟩
  , ⟨.gc34, 8, .iccpr, 40⟩
  , ⟨.gc34, 9, .iccpr, 19⟩
  , ⟨.gc34, 11, .iccpr, 19⟩
  , ⟨.gc34, 11, .iccpr, 20⟩
  , ⟨.gc34, 18, .iccpr, 2⟩
  , ⟨.gc34, 18, .iccpr, 10⟩
  , ⟨.gc34, 18, .iccpr, 14⟩
  , ⟨.gc34, 18, .iccpr, 17⟩
  , ⟨.gc34, 18, .iccpr, 19⟩
  , ⟨.gc34, 18, .iccpr, 25⟩
  , ⟨.gc34, 18, .iccpr, 27⟩
  , ⟨.gc34, 20, .iccpr, 19⟩
  , ⟨.gc34, 21, .iccpr, 5⟩
  , ⟨.gc34, 21, .iccpr, 12⟩
  , ⟨.gc34, 21, .iccpr, 25⟩
  , ⟨.gc34, 23, .iccpr, 19⟩
  , ⟨.gc34, 26, .iccpr, 19⟩
  , ⟨.gc34, 28, .iccpr, 25⟩
  , ⟨.gc34, 39, .iccpr, 19⟩
  , ⟨.gc34, 44, .iccpr, 19⟩
  , ⟨.gc34, 48, .iccpr, 19⟩
  , ⟨.gc34, 48, .iccpr, 20⟩
  , ⟨.gc34, 49, .iccpr, 19⟩
  , ⟨.gc34, 49, .iccpr, 20⟩
  , ⟨.gc34, 50, .iccpr, 19⟩
  , ⟨.gc34, 50, .iccpr, 20⟩
  , ⟨.gc34, 51, .iccpr, 19⟩
  , ⟨.gc34, 51, .iccpr, 20⟩
  , ⟨.gc34, 52, .iccpr, 19⟩
  , ⟨.gc34, 52, .iccpr, 20⟩
  ]

def refResolves (r : TreatyCrossRef) : Bool :=
  match r.tgtDoc with
  | .iccpr => r.tgtArt ∈ iccprArticles
  | .echrEn => r.tgtArt ∈ echrEnArticles
  | .echrTr => r.tgtArt ∈ echrTrArticles
  | .opIccpr => r.tgtArt ∈ opIccprArticles
  | _ => false

theorem iccpr_53_articles_parsed :
    iccprArticles = List.range' 1 53 := by decide

theorem op_iccpr_14_articles_parsed :
    opIccprArticles = List.range' 1 14 := by decide

theorem echr_en_tr_59_articles_parity :
    echrEnArticles = echrTrArticles ∧ echrEnArticles = List.range' 1 59 := by decide

theorem iccpr_internal_refs_audit : (iccprInternalRefs.filter (fun r => !refResolves r)).length = 0 := by decide

theorem echr_internal_refs_audit : (echrInternalRefs.filter (fun r => !refResolves r)).length = 0 := by decide

theorem gc_to_iccpr_refs_audit : (gcToIccprRefs.filter (fun r => !refResolves r)).length = 0 := by decide

theorem treaty_corpus_refs_nonempty :
    0 < iccprInternalRefs.length + echrInternalRefs.length + gcToIccprRefs.length := by decide

end TrLaw.Corpus.TreatyAudit
