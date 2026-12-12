import TrLaw.Logic.Hierarchy

-- Negative control: Yargıtay HGK can NEVER override the Constitution (`anayasa`).
theorem nc21_hgk_overrides_anayasa_false :
    TrLaw.Logic.NormRank.overrides .yargitayHGK .anayasa := by
  decide
