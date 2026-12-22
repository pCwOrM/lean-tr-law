# lean-tr-law

**Seçilmiş Türk Mevzuatı Kurallarının Saf Core Lean 4 Üzerinde Makine Onaylı Biçimsel Modellemesi**

[![Lisans: Apache-2.0](https://img.shields.io/badge/Lisans-Apache_2.0-blue.svg)](LICENSE)
[![Lean 4.21.0](https://img.shields.io/badge/Lean-v4.21.0_(Sıfır_Mathlib)-purple.svg)](lean-toolchain)
[![Doğrulanmış Teorem: 527](https://img.shields.io/badge/Doğrulanmış_Teorem-527_(452_Özgün_TR_%2B_75_CC0)-brightgreen.svg)](TrLaw/Verify.lean)
[![Kapsam: Lean Neyi Kanıtlar](https://img.shields.io/badge/Kapsam-Lean_Neyi_Kanıtlar-0ea5e9.svg)](WHAT_LEAN_PROVES.md)
[![Negatif Kontrol: 30/30](https://img.shields.io/badge/Negatif_Kontrol-30%2F30_Reddedildi-10b981.svg)](NegativeControls)
[![Canlı Portal](https://img.shields.io/badge/GitHub_Pages-Etkileşimli_Portal-teal.svg)](https://pcworm.github.io/lean-tr-law/)
[![Origin Tech: Listelendi](https://img.shields.io/badge/Origin_Tech-Öne_Çıkan_Araç-f97316.svg)](https://origintech.live/products/lean-tr-law?o=489a746)
[![English README](https://img.shields.io/badge/Lang-English_README-C8933B.svg)](README.md)

`lean-tr-law`, Türk mevzuatını istatistiksel LLM tahminlerine bırakmak yerine doğrudan **Core Lean 4 tip kuramı çekirdeği** (`0 sorry`, `0` özel aksiyom, `0` `native_decide`, sıfır Mathlib) tarafından derlenip kanıtlanan biçimsel bir mantık, O(1) yapı grafı, evrensel çalıştırılabilir kanun hesaplayıcıları ve sınırlı dört değerli açık doku mantığı olarak modeller.

* Resmî Mevzuat Kaynakları (FSEK m.31): `mevzuat.gov.tr` ve `resmigazete.gov.tr` (5846 sayılı FSEK m.31 gereği telif dışı resmî metinler), [data/source_anchors.json](data/source_anchors.json) içinde **42/42 SHA-256 birebir kaynak çıpası** ile mühürlenmiştir.
* Hukuk RAG Uygulaması (`Mütalai v0.3`, **36.996** doğrulanmış madde / 1.013 Kanun-KHK-CBK): [https://mutalai.werr.io/](https://mutalai.werr.io/) ([`pCwOrM/mutalai`](https://github.com/pCwOrM/mutalai))
* Kapsam Sınırı ve Tekrarlanabilirlik: [WHAT_LEAN_PROVES.md](WHAT_LEAN_PROVES.md) | [REPRODUCE.md](REPRODUCE.md)
* Etkileşimli Web Stüdyosu: [https://pcworm.github.io/lean-tr-law/](https://pcworm.github.io/lean-tr-law/)
* Kullanım Kılavuzu: [https://pcworm.github.io/lean-tr-law/kilavuz.html](https://pcworm.github.io/lean-tr-law/kilavuz.html)
* Teknoloji ve Mimari: [https://pcworm.github.io/lean-tr-law/teknoloji.html](https://pcworm.github.io/lean-tr-law/teknoloji.html)
* Halk Diliyle Anlatım: [https://pcworm.github.io/lean-tr-law/halk-dili.html](https://pcworm.github.io/lean-tr-law/halk-dili.html)
* Teknoloji Külliyatı ve Kaynakça: [https://pcworm.github.io/lean-tr-law/ecosystem.html](https://pcworm.github.io/lean-tr-law/ecosystem.html)
* Harici Geliştirici Dizini: [Origin Tech (`origintech.live`)](https://origintech.live/products/lean-tr-law?o=489a746)
* İngilizce Dokümantasyon: [README.md](README.md)

---

## 30 Saniyede Hızlı Başlangıç

```bash
git clone https://github.com/pCwOrM/lean-tr-law.git && cd lean-tr-law
lake build
lake build trlaw_eval
lake env lean TrLaw/Verify.lean
python tools/lean_audit.py
python -m pytest tests -v
```

**Gözlemlenen Çıktı (`tools/lean_audit.py`):**
```text
Files: 41 | Total: 527 (452 original TR + 75 adapted CC0) | Axiom checks: 506 | NegControls: 30/30 | Golden: 387/387 | Anchors: 42/42 | Violations: 0
```

---

## Mimari (Kıta Avrupası Hukuk Çekirdeği + Güneş Dili + WERR)

1. Evrensel Mantık Çekirdeği (`TrLaw/Logic/`): `lexifina/lean-us-law` (`CC0-1.0`, `75` teorem) temelinden uyarlanan 13 sıfır-Mathlib modülü; deontik tutarlılık, 1D Helly sınır uyumu, üç dereceli yorum ve sonlu ızgarada evrensel doğrulama.
2. Özgün Türk Hukuku ve Açık Doku Uzantıları (`TrLaw/Logic/` & `TrLaw/Struct/`):
   - `Hierarchy.lean`: 6 kademeli Kelsen Türk Normlar Hiyerarşisi (`Anayasa > AY m.90/5 > Kanun / OHAL CBK > Olağan CBK > Yönetmelik > Tebliğ`).
   - `AYM.lean`: Anayasa Mahkemesi m.153/3 ertelemeli iptal zaman motoru (`<= 366` gün); açık kanun boşluğu (`Gap`) tanığı ve onarım ispatları.
   - `DeonticTR.lean`: 5 Türkçe kanuni istisna/karine operatörü (`saklı kalmak kaydıyla`, `bakılmaksızın`, `aksine hüküm bulunmadıkça`, `istisna`, `sayılır`) ve sıfır-float kesin rasyonel kesirler (`RatTR`).
   - `OpenTexture.lean`: 4-değerli kanıt-taşıyan hüküm tipi (`saglandi`, `ihlal`, `belirsiz`, `catisma`), sonlu yorum uzayı değerlendiricisi (`yorumUzayiDegerlendir`), Shasta'nın Myhill-Nerode bileşimsizlik teoremi (`yorumUzayi_yalniz_hukumle_birlesmez`) ve parça-parça akış/paralel birleştirme için sabit-depolamalı O(1) 6-bit `YorumOzeti` kafes-monoid homomorfizması.
   - `AlgebraicLaw.lean`: 6-katmanlı Kelsen hiyerarşisinin katı kısmi sıralaması, kesin `RatTR` denklik/sıralama cebiri, formal Galois bağlantısı (`galois_baglantisi`), WERR `Z/9Z` asal ideal kapalılığı ve genel 4-basamaklı kademeli monotonluk.
   - `Struct/Basic.lean`: `idx : Option Nat` pozisyon tanığıyla O(1) atıf doğrulama (`Atif.tum_saglam`).
3. El Yazması Kanun, Antlaşma Organı ve Külliyat Denetimi Modülleri (`TrLaw/Acts/` ve `TrLaw/Corpus/`, Çekirdek Uzantılarla Birlikte `452` Özgün TR Teoremi):
   - `HumanRightsTreatyBody.lean`: BM İnsan Hakları Komitesi Genel Yorumları (`GC No. 29`, `GC No. 32`, `GC No. 34` mutlak m.19/1 kanaat hakkı), Bireysel Başvuru Görüşleri (`OP-ICCPR m.5` + 180 günlük takip + bağlayıcılık ayrımı), Sonuç Gözlemleri (`ICCPR m.40` takip notları `A`–`E`) ve AİHS çok-maddeli köprüleri (`m.35` Protokol 15 ile 180->120 gün daralması, `m.8–11` ile `GC No. 34` izomorfizmi, rejimler arası derdestlik dışlaması ve `m.46` -> `CMK m.311/1-f` / `HMK m.375/1-i` 365 günlük yargılamanın yenilenmesi köprüsü) için seçilmiş kuralların el yazması Lean 4 modelleri.
   - `Anayasa1982.lean`: m.11, m.90/5, m.104/17, m.153/3 hiyerarşi ve 270 günlük AYM erteleme boşluğu/onarım ispatları.
   - `AnayasaM90AIHS.lean`: AY m.90/5 temel hak antlaşmalarının kanunlara üstünlüğü, AY m.15/2 × AİHS m.15/2 × ICCPR m.4/2 dokunulmaz çekirdek haklar örtüşmesi, AY m.148/3 30 günlük bireysel başvuru değerlendiricisi ve 16 hücreli parametrik yorum uzayı.
   - `AnayasaReplay.lean`: 1982–2026 tarihsel Anayasa replay zaman çizelgesi (`1982` -> `2004 m.90/5` -> `2010 m.148/3` -> `2017 m.104/17` -> `2026`).
   - `KVKK6698.lean`: 36 maddelik Kanun yapısı, 2024 (7499 s.K.) `m.9` zaman çizelgesi, O(1) `m.18/1-(a)-(d)` atıfları, 72 saat / 5 iş günü / 30 gün ızgarası ve Helly 1D ceza sınırları.
   - `TCK5237.lean` & `TCK7LeheKanun.lean`: TCK m.31 yaş aralıkları (`[0,12)`, `[12,15)`, `[15,18)`, `[18,∞)`), kesin rasyonel ceza kesirleri ve TCK m.7/2 lehe kanun (`lex mitior`) global optimalliği.
   - `IsKanunu4857.lean`: İhbar süreleri (`m.17`), yıllık izin tabanları ve yeraltı +4 günü (`m.53`), fazla mesai (`m.41`), 1475 s.K. m.14 kıdem tavanı ve m.26 hak düşürücü süre + `haklı neden` açık dokusu.
   - `TBK6098.lean`: Genel/özel zamanaşımı (`m.146`, `m.147`, `m.72`), kesin rasyonel m.344 kira artış tavanı (`min sozlesmeOrani tufe12`), m.28 gabin ve m.162-167 müteselsil rücu korunumu.
   - `TMK4721Miras.lean`: TMK m.506-499 eş ve zümre miras paylarında bire tam korunum ve m.506 saklı pay + tenkis sınırları.
   - `TTK6102.lean`: A.Ş. genel kurul nisapları (`m.418`, `m.421`), 10 yıllık defter saklama (`m.82`) ve 5. Kitap Deniz Ticareti (`m.1186` taşıyan SDR tavanı, `m.1188` 1 yıllık zamanaşımı, `m.1286` çatma açık dokusu).
   - `VUK213KDV3065.lean`: VUK m.114/253 5 yıllık sürelerin TTK m.82 (10 yıl) altında kapsanması, m.344 vergi ziyaı katsayıları ve KDV m.28 kesin rasyonel oranları (`%1`, `%10`, `%20`).
   - `FSEK5846TKHK6502.lean`: FSEK m.27 (70 yıl) ve m.31 resmî mevzuat serbestisi; TKHK m.48 mesafeli sözleşme cayma hakkı (`14` / `365` gün) ve m.10/12 ayıp karinesi.
   - `SurelerHMK6100.lean`: 2429 s.K. ulusal bayramlar ve HMK 6100 m.93/102/104 adli tatil + 7 günlük süre uzaması ispatları.
   - `TrLaw/Corpus/TreatyAudit.lean` (`tools/build_treaty_corpus.py`): SHA-256 ile mühürlü 6 resmî BM/Avrupa Konseyi PDF'ini ayrıştırır (`53/53` ICCPR, `14/14` OP-ICCPR, `59/59` AİHS EN/TR eşliği, GC 29/32/34) ve çıkarılan `205/205` atfın tamamında (`20` ICCPR + `33` AİHS + `152` GC→ICCPR) hem hedef madde varlığını (`refTargetExists`) hem de kaynak madde metninde birebir geçme şartını (`refGroundedInSource`) Lean 4 çekirdeğinde kanıtlar.
   - `TrLaw/Corpus/ResmiGazeteAudit.lean` (`tools/build_rg_corpus_audit.py`): `morfagen/ResmiGazete_Jsonl` 2022–2026 dönemini (`16.388` kayıt, `250` Kanun, `700` norm denetimi AYM kararı, `254` iptal çifti) tarayıp `14/14` müstakil kanun içi atfı ve `13` ayrıştırıcı kaynaklı AYM çakışma adayını (konsolide `mevzuat.gov.tr` metinlerine karşı hukukçu doğrulamasına tabi aday olarak) denetler.
   - `TrLaw/Corpus/MevzuatAtifAudit.lean` (`tools/build_mevzuat_atif_audit.py`): `eonurk/TR-law` (`MIT`) konsolide `mevzuat.gov.tr` atıf grafını (`5.144` mevzuat, `59.783` atıf, `1.174` bozuk atıf, `70` AYM iptali) Kelsen hiyerarşisi ve 4-değerli `OpenTexture` çekirdeğiyle doğrular.
   - `TrLaw/Corpus/TemporalAudit.lean` (`tools/build_lexifina_temporal_audit.py`): `lexifina/turkey-law` (`CC0-1.0`) SHA-256 mühürlü zamansal denetim anlık görüntüsü üzerinde gün-indeksli yürürlük boşluklarını (`gercek_bosluk_gunu_var`, `kanun5307_gecici7_gercek_bosluk`) ve `eonurk/TR-law` ile tam 9 kanunluk çapraz örtüşmeyi kanıtlar.
4. Negatif Kontroller, Çapraz Eşitlik ve Frontier Sistem-2 Yönlendirici:
   - `NegativeControls/NC01..NC30`: Lean 4 çekirdeğinin reddettiği 30 kasıtlı yanlış iddia (`30/30` CI doğrulamalı; `NC26`–`NC27` sahte antlaşma atıflarını, `NC28`–`NC30` zamansal boşluk ve aksiyom/atıf ihlallerini çekirdekten reddeder).
   - `TrLaw/Eval.lean` + `tools/verify_golden.py`: `lake exe trlaw_eval` ikilisi ile Python arasında **387/387** altın vektör eşitliği.
   - `tools/system2_router.py` & `docs/js/system2_router.js`: Lean 4 Sistem-1 dayanaklı, 8-modelli Gemini + OpenRouter otomatik yedeklemeli Frontier Sistem-2 yönlendirici (sıfır-anahtar fallback garantili).
   - `tools/gunes_tr_law_parser.py` & `tools/data_connectors.py`: Deterministik `O(L)` Türkçe ayrıştırıcı + Kanal A (`mevzuat.gov.tr` / `resmigazete.gov.tr` + `TabiBERT`) ve Kanal B (`morfagen` + `boun-tabilab`) bağlayıcıları.

---

## Kapsam ve Sınırlar

- `TrLaw/Acts/` altındaki modüller tam bir mevzuat veya antlaşma metni külliyatını otomatik tarayan denetim (`full-corpus audit`) değil, seçilmiş kanun ve antlaşma kurallarının [data/source_anchors.json](data/source_anchors.json) içindeki `42` SHA-256 resmî alıntıyla mühürlenmiş el yazması biçimsel modelleridir.
- Dürüstlük, haklı neden, ölçülülük ve kusur oranı gibi açık dokulu yargısal takdir alanları `OpenTexture.lean` içinde daima `.belirsiz .acikDoku` olarak ayrılır ve makine kararına konu edilmez ([WHAT_LEAN_PROVES.md](WHAT_LEAN_PROVES.md)).

---

## 3-Katmanlı Open-Core Lisanslama ve Ekip

- Açık Çekirdek ve Pilot Mevzuat (bu depo): `Apache-2.0` ([LICENSE](LICENSE) ve [NOTICE](NOTICE)).
- Kurumsal Çalışma Zamanı & Sektör Paketleri: `ITouch Systems (BSL 1.1)` (Sabit-Depolamalı `O(1) / 24-Bayt` WERR yönlendirme, tam Güneş Dili motoru, canlı Resmî Gazete / AYM API, Werracle uyumluluk katmanı).
- Hak Sahibi ve Tek Kurum: `ITouch Systems (Cukurova University Technopark)`
- İletişim: `ask@answerr.me`

**Proje Ekibi:**
- Volkan Dağlı
- Dr. Zerrin Dağlı
- Dağhan Dağlı
- Bekirhan Dağlı
- Semih Salar
- Av. Murat Emre Özkaya
- Capt. Emrah Yurtseven

---

## Kaynakça ve Teşekkür

Bu çalışmanın veri, dil modeli, kıyaslama ve biçimsel hukuk mantığı temellerine açık bilim ruhuyla katkı sağlayan tüm topluluklara ve araştırmacılara teşekkür ederiz:

- **[morfagen](https://huggingface.co/morfagen):** [`morfagen/ResmiGazete_Jsonl`](https://huggingface.co/datasets/morfagen/ResmiGazete_Jsonl) (2005-2026, 84.507 kayıt), [`morfagen/ResmiGazete`](https://huggingface.co/datasets/morfagen/ResmiGazete), [`morfagen/ResmiGazete_PDF`](https://huggingface.co/datasets/morfagen/ResmiGazete_PDF), [`morfagen/Morfagen_TBMM_Tutanak`](https://huggingface.co/datasets/morfagen/Morfagen_TBMM_Tutanak) (1937-2024, 1,4M sayfa) ve [`morfagen/OngunOCR`](https://huggingface.co/spaces/morfagen/OngunOCR) arşivleri için.
- **[boun-tabilab](https://huggingface.co/boun-tabilab) (Boğaziçi Üniversitesi TABILAB):** [`boun-tabilab/TabiBERT`](https://huggingface.co/boun-tabilab/TabiBERT) (`arXiv:2512.23065`, Apache-2.0), [`boun-tabilab/turkish_parliamentary_data`](https://huggingface.co/datasets/boun-tabilab/turkish_parliamentary_data) (GNACT), [`PosUD-BOUN`](https://huggingface.co/boun-tabilab/PosUD-BOUN), [`PosUD-IMST`](https://huggingface.co/boun-tabilab/PosUD-IMST), [`MultiNLI-TR`](https://huggingface.co/boun-tabilab/MultiNLI-TR), [`SNLI-TR`](https://huggingface.co/boun-tabilab/SNLI-TR) ve [`Scifact-TR`](https://huggingface.co/boun-tabilab/Scifact-TR) kaynakları için.
- **[lexifina/lean-us-law](https://github.com/lexifina/lean-us-law) (`CC0-1.0`):** `TrLaw/Logic/` altındaki 13 dosyalık evrensel soyut hukuk mantığı çekirdeği (`75` uyarlanmış `0 sorry` teorem) için.
- **[richardsondx/lean-canadian-law](https://github.com/richardsondx/lean-canadian-law) (`MIT`):** Kayan noktasız kesin rasyonel kesir (`num/den`) ve birebir resmi metin alıntısı doğrulama desenleri için.
- **[mfurkanakinci/lean-turkish-law](https://github.com/mfurkanakinci/lean-turkish-law) (`MIT`):** Negatif kontroller, kaynak SHA-256 çıpaları ve sınırlı dört değerli açık doku sınırları alanındaki açık bilim kıyaslama pratikleri için.
- **[eonurk/TR-law](https://github.com/eonurk/TR-law) (`MIT`, Copyright (c) 2026 E O Karakaslar, `@eonurkara`):** Konsolide `mevzuat.gov.tr` atıf grafı veri seti (`5.144` mevzuat, `59.783` atıf, `1.174` bozuk atıf, `70` AYM iptali, `92` kanun teklifi taraması; commit `8c3f98f`), `TrLaw/Corpus/MevzuatAtifAudit.lean` modülümüzün kaynak külliyatı.
- **Shasta ([`@promptitative`](https://x.com/promptitative/status/2131593408133112274), [parça birleştirme kanıtı](https://x.com/promptitative/status/2131744352619855907), [PDF metin-katmanı denetimi](https://x.com/promptitative/status/2131759765797920789) ve [13-durumlu / 5-bit OR sıkıştırması](https://x.com/promptitative/status/2131774565479002223)):** (a) tekil okuma `BelirsizlikSebebi` düzeltmesi (`| [r] => eval r`), (b) parça birleştirme bileşimsizlik kanıtı (`YorumOzeti`), (c) `TreatyAudit.lean` UNTS/AİHS sayfa altbilgisi ve 1966 tarama OCR kusuru tespiti (çekirdek hijyen teoremleri ve `known_scanned_pdf_ocr_errata`), ve (d) 13-durumlu Myhill-Nerode bölümü (4-bit özel birleştirme) ile 5-bit bitwise-OR sıkıştırması (`YorumOzeti5`, `MinimalOzet`, `minimal_state_count_lower_bound` ve `bitwise_or_width_lower_bound` alt sınır kanıtları) için.
- **Łukasz Szoszkiewicz ([`@lszoszk`](https://github.com/pCwOrM/lean-tr-law/issues/1), Adam Mickiewicz Üniversitesi):** Issue #1 kapsamında `TrLaw/Corpus/TreatyAudit.lean` içindeki UNTS Vol. 999 çekince sızması ile m.4(2) parantez kesintisini tespit ettiği ve kaynak-madde metin topraklamasını önerdiği (v0.4.1'de çift yönlü çekirdek doğrulaması ve `NC26`–`NC27` ile uygulanan) hakem incelemesi için.
- **[lexifina/turkey-law](https://github.com/lexifina/turkey-law) (`CC0-1.0` + 5846 sayılı FSEK m.31, commit `9c398d4`):** Git-sürümlü Türk mevzuatı külliyatı (`1.013` yürürlükteki kanun/KHK/CBK, `36.954` madde) ve mekanik zamansal denetim bulguları (`8.998` bayrak, `319` incelenmiş, `28` itiraza dayanıklı); `TrLaw/Corpus/TemporalAudit.lean` modülümüzün ve `Mütalai v0.3` tam mevzuat indeksinin üst-akış kaynağı.
- **Dan Hawkley ([`@thinkthoughts`](https://github.com/pCwOrM/lean-tr-law/pull/2)):** PR #2 ile `tools/lean_audit.py` içindeki çok-satırlı `#print axioms` ayrıştırıcısı, `TrLaw/Verify.lean` çapraz mutabakatı ve `18` karşıt test (`tests/test_axiom_report_gate.py`) katkısı için.
