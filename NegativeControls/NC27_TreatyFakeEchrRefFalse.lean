import TrLaw.Corpus.TreatyAudit

-- Negative control (Issue #1): Fabricated ECHR citation (Art. 1 -> Art. 10)
-- does not appear anywhere in ECHR Art. 1's verbatim text and must be rejected.
theorem nc27_treaty_fake_echr_ref_false :
    TrLaw.Corpus.TreatyAudit.sourceUnitContainsQuote .echrEn 1 "Article 10" = true := by
  decide
