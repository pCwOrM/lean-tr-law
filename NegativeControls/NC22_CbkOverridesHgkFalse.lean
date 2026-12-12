import TrLaw.Logic.Hierarchy

-- Negative control: Ordinary Presidential Decree (`olaganCBK`) can NEVER override Yargıtay HGK (`level = 3`).
theorem nc22_cbk_overrides_hgk_false :
    TrLaw.Logic.NormRank.overrides .olaganCBK .yargitayHGK := by
  decide
