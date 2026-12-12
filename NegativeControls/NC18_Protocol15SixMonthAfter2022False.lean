import TrLaw.Acts.HumanRightsTreatyBody

-- Negative control: Under ECHR Protocol No. 15 (from 2022-02-01), 150 days exceeds the 120-day limit.
theorem nc18_protocol15_six_month_after_2022_false :
    (TrLaw.Acts.HumanRightsTreatyBody.aihsM35KabulEdilebilirlik (some true) 150 20220201 false).sinif = .saglandi := by
  decide
