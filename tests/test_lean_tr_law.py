import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT))

from tools.gunes_tr_law_parser import (
    detect_deontic,
    detect_overrides,
    detect_status,
    emit_lean_madde,
    extract_cross_refs,
    parse_statutory_text,
)
from tools.data_connectors import BounTabilabConnector, MorfagenConnector, OfficialMevzuatConnector
from tools.lean_audit import audit_lean_files


def test_parse_kvkk_m18_cross_refs_and_overrides():
    text = (
        "MADDE 18 – (1) Diğer kanunlarda yer alan hükümler saklı kalmak kaydıyla, "
        "10 uncu maddesinde öngörülen aydınlatma yükümlülüğünü ve "
        "9 uncu maddenin beşinci fıkrasında öngörülen bildirim yükümlülüğünü "
        "yerine getirmeyenler hakkında idari para cezası uygulanır."
    )
    clauses = parse_statutory_text(text, kanun_no="6698")
    assert len(clauses) == 1
    c = clauses[0]
    assert c.madde_id == "18"
    assert c.durum == "yururlukte"
    assert c.deontic == "must"
    assert "sakliKalmakKaydiyla" in c.overrides
    targets = [(r.madde_no, r.to_yol()) for r in c.cross_refs]
    assert ("10", "1") in targets
    assert ("9", "5") in targets
    lean_code = emit_lean_madde(c)
    assert "TrLaw.Struct.Madde" in lean_code
    assert 'kanunNo := "6698"' in lean_code


def test_parse_mulga_and_aym_status():
    assert detect_status("MADDE 5 – (Mülga: 12/3/2024-7499/34 md.)") == "mulga"
    assert detect_status("Bu fıkra Anayasa Mahkemesinin 2025/14 sayılı kararıyla iptal edilmiştir.") == "aymIptal"
    assert detect_deontic("Kişisel veriler açık rıza olmaksızın yurt dışına aktarılamaz.") == "mustNot"
    assert detect_deontic("Bu hüküm hakkında zamanaşımı uygulanmaz.") == "mayNot"
    assert "bakilmaksizin" in detect_overrides("Diğer hükümlere bakılmaksızın işlem yapılır.")


def test_morfagen_jsonl_schema_and_filters():
    sample_line = (
        '{"id": "20260102-1.htm", "tarih": "2026-01-02", "sayi": "33125", '
        '"mukerrer": "", "bolum": "YARGI BÖLÜMÜ", "kategori": "ANAYASA MAHKEMESİ KARARI", '
        '"baslik": "Anayasa Mahkemesinin 2025/101 E. 2026/14 K. Sayılı Kararı", '
        '"url": "https://www.resmigazete.gov.tr/eskiler/2026/01/20260102-1.htm", '
        '"markdown": "MADDE 1 – İptal hükmü dokuz ay sonra yürürlüğe girer."}'
    )
    rec = MorfagenConnector.parse_jsonl_line(sample_line)
    assert rec.tarih == "2026-01-02"
    assert rec.source_channel == "channel_b_morfagen_rg"
    aym = MorfagenConnector.filter_aym_decisions([rec])
    assert len(aym) == 1
    assert MorfagenConnector.filter_kanunlar([rec]) == []


def test_channel_a_and_boun_tabilab_catalog():
    rec = OfficialMevzuatConnector.normalize_raw("6698", "KVKK", "MADDE 1 – Amaç")
    assert rec.source_channel == "channel_a_fsek31"
    assert "mevzuat.gov.tr" in rec.url
    cat = BounTabilabConnector.get_catalog()
    assert cat["TabiBERT"]["license"] == "apache-2.0"
    assert "PosUD-BOUN" in cat


def test_parse_tck_and_anayasa_double_possessive_refs():
    txt = (
        "5237 sayılı Türk Ceza Kanununun 31 inci maddesinin ikinci fıkrası ile "
        "2709 sayılı Anayasanın 153 üncü maddesinin üçüncü fıkrası uyarınca işlem yapılır."
    )
    refs = extract_cross_refs(txt)
    pairs = [(r.kanun_no, r.madde_no, r.to_yol()) for r in refs]
    assert ("5237", "31", "2") in pairs
    assert ("2709", "153", "3") in pairs


def test_lean_audit_zero_sorry_zero_violations():
    res = audit_lean_files(run_expensive_checks=True)
    assert res["violations"] == []
    assert res["sorry_count"] == 0
    assert res["files_checked"] == 41
    assert res["total_theorems"] == 527
    assert res["original_trlaw_theorems"] == 452
    assert res["adapted_kernel_theorems"] == 75
    assert res["verified_axiom_checks"] == 506
    assert res["negative_controls_total"] == 30
    assert res["negative_controls_passed"] == 30
    assert res["golden_vectors_total"] == 387
    assert res["golden_vectors_passed"] == 387
    assert res["source_anchors_total"] == 42
    assert res["source_anchors_verified"] == 42
    tc = res["corpus_audit"]["treaty_corpus"]
    assert tc["instruments"]["iccpr_articles"] == 53
    assert tc["instruments"]["echr_en_tr_parity"] is True
    assert tc["cross_references"]["total_checked"] == 205
    assert tc["cross_references"]["total_resolved"] == 205
    assert tc["cross_references"]["source_text_grounded"] == 205
    spots = tc["cross_references"]["manual_spot_checks"]
    assert spots["iccpr_art4_non_derogable_refs"] == [6, 7, 8, 11, 15, 16, 18]
    assert spots["iccpr_art20_refs"] == []
    assert spots["iccpr_art53_refs"] == [48]
    assert spots["echr_art1_refs"] == []
    assert spots["echr_art15_non_derogable_refs"] == [2, 3, 4, 7]
    th = tc["text_hygiene"]
    assert th["unts_chrome_hits"] == 0
    assert th["echr_spread_page_num_hits"] == 0
    assert th["un_doc_chrome_hits"] == 0
    assert len(th["known_scanned_pdf_ocr_errata"]) >= 3
    assert res["corpus_audit"]["resmi_gazete_corpus"]["laws_parsed"] == 250
    assert res["corpus_audit"]["resmi_gazete_corpus"]["laws_consecutive_from_1"] == 236
    assert res["corpus_audit"]["resmi_gazete_corpus"]["intra_law_refs_checked"] == 14
    assert res["corpus_audit"]["resmi_gazete_corpus"]["intra_law_refs_dangling_candidates"] == 0
    assert res["corpus_audit"]["resmi_gazete_corpus"]["aym_annulment_pairs"] >= 100
    mev = res["corpus_audit"]["mevzuat_atif_corpus"]
    assert mev["upstream"]["license"] == "MIT"
    assert mev["summary"]["total_instruments"] == 5144
    assert mev["summary"]["total_refs_checked"] == 59783
    assert mev["summary"]["broken_findings_total"] == 1174
    assert mev["summary"]["aym_annulled_total"] == 70
    assert mev["summary"]["core_modeled_origin_total"] == 30
    assert mev["summary"]["core_modeled_target_total"] == 44
    assert mev["bills_audit"]["laws_checked"] == 92
    assert mev["bills_audit"]["laws_flagged"] == 3
    assert mev["bills_audit"]["laws_clean"] == 89
    import json
    from pathlib import Path
    full_mev = json.loads((Path(__file__).resolve().parent.parent / "data" / "mevzuat_atif_audit.json").read_text(encoding="utf-8"))
    assert len(full_mev["all_findings"]) == 1174
    assert len(full_mev["all_topics"]) == 43
    assert len(full_mev["bills_audit"]["laws"]) == 92
    lex = res["corpus_audit"]["lexifina_temporal_corpus"]
    assert "CC0-1.0" in lex["upstream"]["license"]
    assert lex["summary"]["total_categories"] == 9
    assert lex["summary"]["total_flags"] == 8998
    assert lex["summary"]["total_in_law_texts"] == 3567
    assert lex["summary"]["total_model_reviewed"] == 319
    assert lex["summary"]["total_survive_rebuttal"] == 28
    assert lex["summary"]["cross_audit_overlap_statutes"] == 9


def test_rg_delta_pipeline_deterministic_selftest():
    from tools.rg_delta_pipeline import run_selftest
    res = run_selftest()
    assert res["selftest_ok"] is True
    assert len(res["clauses"]) == 2
    assert len(res["events"]) == 3
    aym_ev = [e for e in res["events"] if e["event_kind"] == "aym_annul"][0]
    assert aym_ev["grace_months"] == 9
    assert aym_ev["aym_ek"] == "E.2025/12, K.2026/45"


def test_data_connectors_aym_turkish_casing_and_full_catalog():
    from tools.data_connectors import GazetteRecord, MorfagenConnector, get_full_dataset_catalog

    rec_lower = GazetteRecord(
        record_id="aym-tr-case",
        tarih="2026-01-01",
        sayi="33000",
        mukerrer="",
        bolum="ANAYASA MAHKEMESİ",
        kategori="Anayasa Mahkemesi Kararı",
        baslik="Anayasa Mahkemesi E.2025/1, K.2026/1",
        url="https://www.resmigazete.gov.tr/eskiler/2026/01/20260101-1.pdf",
        markdown="HÜKÜM",
        source_channel="channel_b_morfagen_rg",
    )
    assert len(MorfagenConnector.filter_aym_decisions([rec_lower])) == 1

    catalog = get_full_dataset_catalog()
    assert set(catalog.keys()) == {
        "channel_a1_official_tr",
        "channel_a2_official_treaties",
        "channel_b1_morfagen",
        "channel_b2_boun_tabilab",
        "channel_b3_eonurk_tr_law",
        "channel_b4_lexifina_turkey_law",
    }
    assert catalog["channel_b3_eonurk_tr_law"]["mevzuat_citation_graph"]["license"] == "MIT"
    assert "CC0-1.0" in catalog["channel_b4_lexifina_turkey_law"]["turkey_law_temporal_audit"]["license"]
    assert len(catalog["channel_a2_official_treaties"]) == 6
    assert "ResmiGazete_Jsonl" in catalog["channel_b1_morfagen"]
    assert "TabiBERT" in catalog["channel_b2_boun_tabilab"]
    assert "Scifact-TR" in catalog["channel_b2_boun_tabilab"]


def test_system2_router_auto_fallback_and_zero_key():
    from tools.system2_router import clear_cooldowns, run_frontier_cascade
    import json

    clear_cooldowns()
    # 1) Zero-key deterministic Lean 4 fallback
    res0 = run_frontier_cascade("TMK sakli pay orani nedir?", gemini_keys=[], openrouter_key="")
    assert res0["ok"] is True
    assert res0["source"] == "lean4_deterministic_fallback"
    assert len(res0["grounding"]["matched_theorems"]) >= 1

    # 2) Mocked 429 -> 503 -> 200 auto-switch across Gemini cascade
    calls = []

    def fake_post(url, headers, body):
        calls.append(url)
        if len(calls) == 1:
            return 429, '{"error":"quota"}'
        if len(calls) == 2:
            return 503, '{"error":"unavailable"}'
        return 200, json.dumps({"candidates": [{"content": {"parts": [{"text": "Lean 4 grounded OK"}]}}]})

    res1 = run_frontier_cascade("AY m.90/5 AIHS", gemini_keys=["AIzaFakeKey123456"], openrouter_key="", http_post=fake_post)
    assert res1["ok"] is True
    assert res1["source"] == "gemini_cascade"
    assert len(calls) == 3
    assert [t["status"] for t in res1["trace"]] == [429, 503, 200]
