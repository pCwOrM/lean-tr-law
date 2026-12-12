import TrLaw

-- Negative Control 11: Deliberately FALSE claim that 20% VAT is strictly less than 10% VAT on 1000 TL.
-- The Lean 4 kernel MUST reject this theorem.
theorem nc11_kdv_20_less_than_10 :
    TrLaw.Acts.VUK213KDV3065.kdvHesapla 1000 TrLaw.Acts.VUK213KDV3065.kdvGenel20 <
    TrLaw.Acts.VUK213KDV3065.kdvHesapla 1000 TrLaw.Acts.VUK213KDV3065.kdvIndirimli10 := by
  decide