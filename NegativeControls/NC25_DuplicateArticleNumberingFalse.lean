import TrLaw.Struct.Basic

-- Negative control: Duplicate article number `[1, 2, 2, 3]` must fail `siraliMaddeNoDuzenli`.
theorem nc25_duplicate_article_numbering_false :
    TrLaw.Struct.siraliMaddeNoDuzenli [1, 2, 2, 3] = true := by
  decide
