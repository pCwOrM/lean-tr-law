import TrLaw.Corpus.TreatyAudit

-- Negative control (Issue #1): Fabricated ICCPR citation (Art. 20 -> Art. 41)
-- does not appear anywhere in ICCPR Art. 20's verbatim text and must be rejected.
theorem nc26_treaty_fake_iccpr_ref_false :
    TrLaw.Corpus.TreatyAudit.sourceUnitContainsQuote .iccpr 20 "article 41" = true := by
  decide
