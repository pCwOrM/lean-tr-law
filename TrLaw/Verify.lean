import TrLaw

/-!
# TrLaw.Verify: Axiomatic Audit Rollup (`#print axioms`)

Copyright 2026 ITouch Systems (Cukurova University Technopark).
Licensed under the Apache License, Version 2.0.

Verifies that representative theorems across the universal kernel, Turkish Civil-Law
extensions, O(1) statutory graph, and all three pilot Acts depend exclusively on
standard Lean 4 foundations (`propext`, `Classical.choice`, `Quot.sound`) or zero axioms.
-/

#print axioms TrLaw.Logic.Body.sound_iff_no_fault
#print axioms TrLaw.Logic.Limit.consistent_iff_compliable
#print axioms TrLaw.Logic.GLaw.consistent_iff
#print axioms TrLaw.Logic.hierarchy_prevailing_consistent
#print axioms TrLaw.Logic.replacement_closes_annulment_gap
#print axioms TrLaw.Logic.RatTR.penalty_reduction_lt_base
#print axioms TrLaw.Struct.Atif.tum_saglam
#print axioms TrLaw.Acts.Anayasa1982.core_refs_sound
#print axioms TrLaw.Acts.Anayasa1982.cbk_vs_kanun_resolved_consistent
#print axioms TrLaw.Acts.Anayasa1982.aym_270_repaired_complete
#print axioms TrLaw.Acts.KVKK6698.kvkk_refs_all_sound
#print axioms TrLaw.Acts.KVKK6698.kvkk_m9_post_2024_consistent
#print axioms TrLaw.Acts.KVKK6698.kvkk_m18_limits_compliable
#print axioms TrLaw.Acts.TCK5237.tck_m31_consistent
#print axioms TrLaw.Acts.TCK5237.tck_m31_complete
#print axioms TrLaw.Acts.TCK5237.tck_m62_strictly_reduces
#print axioms TrLaw.Logic.Hukum.belirsiz_asla_ihlal_degil
#print axioms TrLaw.Logic.Hukum.ve_saglandi_belirsiz_korur
#print axioms TrLaw.Logic.Hukum.yorumUzayi_tek_korur
#print axioms TrLaw.Acts.AnayasaM90AIHS.m90_aihs_refs_sound
#print axioms TrLaw.Acts.AnayasaM90AIHS.ortak_cekirdek_ay_ve_aihs_korur
#print axioms TrLaw.Acts.AnayasaM90AIHS.ay90_5_catisma_tutarli
#print axioms TrLaw.Acts.AnayasaM90AIHS.m148_acik_doku_asla_ihlal_degil
#print axioms TrLaw.Acts.AnayasaM90AIHS.m148_sure_grid_consistent
#print axioms TrLaw.Acts.AnayasaM90AIHS.m90_okuma_uzayi_catisma_uretir
#print axioms TrLaw.Acts.IsKanunu4857.isKanunu_refs_sound
#print axioms TrLaw.Acts.IsKanunu4857.ihbar_monoton
#print axioms TrLaw.Acts.IsKanunu4857.ihbar_grid_complete
#print axioms TrLaw.Acts.IsKanunu4857.yillikIzin_yas_50_ustu_taban_20
#print axioms TrLaw.Acts.IsKanunu4857.kidem_tavan_asmaz
#print axioms TrLaw.Acts.IsKanunu4857.hakliFesih_acikDoku_ihlal_degil
#print axioms TrLaw.Acts.TBK6098.tbk_refs_sound
#print axioms TrLaw.Acts.TBK6098.tbk_m146_complete
#print axioms TrLaw.Acts.TBK6098.kiraArtisi_tufeyi_asmaz
#print axioms TrLaw.Acts.TBK6098.gabin_acik_oransizlik_belirsiz
#print axioms TrLaw.Acts.TBK6098.muteselsil_rucu_korunum
#print axioms TrLaw.Acts.TTK6102.ttk_refs_sound
#print axioms TrLaw.Acts.TTK6102.nisap_monoton_katilim
#print axioms TrLaw.Acts.TTK6102.tasiyici_sorumluluk_tavan_asmaz
#print axioms TrLaw.Acts.TTK6102.catma_kusur_orani_acik_doku
#print axioms TrLaw.Acts.VUK213KDV3065.vergi_refs_sound
#print axioms TrLaw.Acts.VUK213KDV3065.ttk_saklama_vuk_saklamayi_kapsar
#print axioms TrLaw.Acts.VUK213KDV3065.kacakcilik_standart_uc_kati
#print axioms TrLaw.Acts.VUK213KDV3065.kdv_monoton_matrah
#print axioms TrLaw.Acts.FSEK5846TKHK6502.fsek_tkhk_refs_sound
#print axioms TrLaw.Acts.FSEK5846TKHK6502.fsek_m31_resmi_mevzuat_daima_serbest
#print axioms TrLaw.Acts.FSEK5846TKHK6502.cayma_suresi_bilgilendirmesiz_uzar
#print axioms TrLaw.Logic.AlgebraicLaw.norm_overrides_trans
#print axioms TrLaw.Logic.AlgebraicLaw.rat_equiv_trans
#print axioms TrLaw.Logic.AlgebraicLaw.rat_le_trans
#print axioms TrLaw.Logic.AlgebraicLaw.galois_baglantisi
#print axioms TrLaw.Logic.AlgebraicLaw.zmod9_ideal_add_closed
#print axioms TrLaw.Logic.AlgebraicLaw.zmod9_ideal_mul_closed
#print axioms TrLaw.Logic.AlgebraicLaw.kademeli_monoton
#print axioms TrLaw.Acts.TMK4721Miras.tmk_miras_refs_sound
#print axioms TrLaw.Acts.TMK4721Miras.miras_payi_bire_tam_korunum
#print axioms TrLaw.Acts.TMK4721Miras.sakli_pay_ve_tasarruf_bire_esit
#print axioms TrLaw.Acts.TMK4721Miras.tenkis_sonrasi_sinir_icinde
#print axioms TrLaw.Acts.TCK7LeheKanun.tck7_refs_sound
#print axioms TrLaw.Acts.TCK7LeheKanun.lehe_global_optimal
#print axioms TrLaw.Acts.TCK7LeheKanun.leheZincir_her_elemandan_kucuk_esit
#print axioms TrLaw.Acts.TCK7LeheKanun.infaz_yorum_acikDoku_korunur
#print axioms TrLaw.Acts.AnayasaReplay.anayasa_replay_monoton
#print axioms TrLaw.Acts.AnayasaReplay.anayasa_2026_tum_kurumlar_aktif
#print axioms TrLaw.Acts.SurelerHMK6100.hmk_sure_refs_sound
#print axioms TrLaw.Acts.SurelerHMK6100.ilkIsGunu_asla_geri_gitmez
#print axioms TrLaw.Acts.SurelerHMK6100.hmk_adli_tatil_7_gun_uzar
#print axioms TrLaw.Acts.SurelerHMK6100.hmk_29_ekim_30_ekime_sarkar
#print axioms TrLaw.Acts.HumanRightsTreatyBody.treaty_body_refs_sound
#print axioms TrLaw.Acts.HumanRightsTreatyBody.aihs_subset_iccpr_subset_gc29
#print axioms TrLaw.Acts.HumanRightsTreatyBody.gc29_mutlak_hak_asla_askiya_alinamaz
#print axioms TrLaw.Acts.HumanRightsTreatyBody.gc32_bagimsiz_olmayan_mahkeme_ihlal
#print axioms TrLaw.Acts.HumanRightsTreatyBody.hrc_gc34_opinion_is_absolute
#print axioms TrLaw.Acts.HumanRightsTreatyBody.op_makul_olmayan_uzama_istisnasi
#print axioms TrLaw.Acts.HumanRightsTreatyBody.sonuc_gozlemi_A_saglandi
#print axioms TrLaw.Acts.HumanRightsTreatyBody.inter_regime_lis_pendens_mutex
#print axioms TrLaw.Acts.HumanRightsTreatyBody.aihs_m8_11_ve_gc34_izomorf
#print axioms TrLaw.Acts.HumanRightsTreatyBody.aihs_m46_365_gun_icinde_yenileme_saglandi
#print axioms TrLaw.Logic.NormRank.yibk_hgk_cgk_kanun_ile_es_basamakta
#print axioms TrLaw.Logic.NormRank.hgk_overrides_cbk
#print axioms TrLaw.Logic.NormRank.acik_kanun_ictihat_catismasinda_ustun
#print axioms TrLaw.Acts.YargitayIctihatTMK1.yargitay_ictihat_refs_sound
#print axioms TrLaw.Acts.YargitayIctihatTMK1.acik_kanun_ihlal_ictihatla_bozulamaz
#print axioms TrLaw.Acts.YargitayIctihatTMK1.hgk_kanun_boslugunu_doldurur
#print axioms TrLaw.Acts.YargitayIctihatTMK1.cgk_kiyasla_yeni_suc_ihdas_edemez
#print axioms TrLaw.Acts.YargitayIctihatTMK1.direnme_uyma_zorunlu_uymama_ihlal
