import TrLaw.Acts.HumanRightsTreatyBody

-- Negative control: GC No. 34 Art. 19(1) opinion interference can NEVER be `.saglandi`.
theorem nc17_opinion_derogation_false :
    (TrLaw.Acts.HumanRightsTreatyBody.gc34FikirOzgurlugu true true).sinif = .saglandi := by
  decide
