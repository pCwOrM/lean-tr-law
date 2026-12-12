import TrLaw.Acts.TTK6102Deniz

/-!
Negative Control NC28 (MUST FAIL TO COMPILE):
Under Law No. 815 (Turkish Cabotage Act) Art. 1, a foreign-flagged vessel conducting
domestic Turkish port-to-port carriage CANNOT be ruled `.saglandi`.
-/
theorem nc28_foreign_flag_cabotage_must_fail :
    (TrLaw.Acts.TTK6102Deniz.kabotajUygunluk true false).sinif = .saglandi := by
  decide
