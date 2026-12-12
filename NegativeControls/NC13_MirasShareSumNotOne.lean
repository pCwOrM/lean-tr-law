import TrLaw

-- Negative Control 13: Deliberately FALSE claim that spouse + 1st class shares do not sum to 1.
-- The Lean 4 kernel MUST reject this theorem (TMK m.499).
theorem nc13_miras_share_sum_not_one :
    ¬ TrLaw.Logic.AlgebraicLaw.ratEquiv
      (TrLaw.Logic.RatTR.add
        (TrLaw.Acts.TMK4721Miras.esMirasPayi .birinciAltsoy)
        (TrLaw.Acts.TMK4721Miras.zumreMirasPayi .birinciAltsoy))
      TrLaw.Logic.RatTR.one := by
  decide