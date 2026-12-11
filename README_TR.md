# lean-tr-law

**Türk Mevzuatının Saf Core Lean 4 Üzerinde Makine Onaylı Biçimsel Doğrulaması**

[![Lisans: Apache-2.0](https://img.shields.io/badge/Lisans-Apache_2.0-blue.svg)](LICENSE)
[![Lean 4.21.0](https://img.shields.io/badge/Lean-v4.21.0_(Sıfır_Mathlib)-purple.svg)](lean-toolchain)
[![Doğrulanmış Teorem: 116](https://img.shields.io/badge/Doğrulanmış_Teorem-116_(41_Özgün_TR_%2B_75_CC0)-brightgreen.svg)](TrLaw/Verify.lean)
[![Canlı Portal](https://img.shields.io/badge/GitHub_Pages-Etkileşimli_Portal-teal.svg)](https://pcworm.github.io/lean-tr-law/)
[![English README](https://img.shields.io/badge/Lang-English_README-C8933B.svg)](README.md)

`lean-tr-law`, Türk mevzuatını istatistiksel LLM tahminlerine bırakmak yerine doğrudan **Core Lean 4 tip kuramı çekirdeği** (`0 sorry`, `0` özel aksiyom, sıfır Mathlib) tarafından derlenip kanıtlanan biçimsel bir mantık ve O(1) yapı grafı olarak modeller.

> **Etkileşimli Web Portalı:** [https://pcworm.github.io/lean-tr-law/](https://pcworm.github.io/lean-tr-law/)  
> **Teknoloji Külliyatı ve Kaynakça:** [https://pcworm.github.io/lean-tr-law/ecosystem.html](https://pcworm.github.io/lean-tr-law/ecosystem.html)  
> **İngilizce Dokümantasyon:** [README.md](README.md)

---

## 30 Saniyede Hızlı Başlangıç

```bash
git clone https://github.com/pCwOrM/lean-tr-law.git && cd lean-tr-law
lake build
lake env lean TrLaw/Verify.lean
python tools/lean_audit.py
python -m pytest tests -v
python tools/data_connectors.py --sample-morfagen 2026 --limit 3
```

**Gözlemlenen Çıktı (`tools/lean_audit.py`):**
```text
Files: 21 | Total: 116 (41 original TR + 75 adapted CC0) | Axiom checks: 16 | Violations: 0
```

---

## Mimari Bileşenler

1. **Evrensel Mantık Çekirdeği (`TrLaw/Logic/`):** `lexifina/lean-us-law` (`CC0-1.0`) temelinden uyarlanan 13 sıfır-Mathlib modülü; deontik tutarlılık, 1D Helly sınır uyumu, üç dereceli yorum (`Sound` / `Drafting` / `Genuine`) ve sonlu ızgarada evrensel doğrulama (`GLaw`).
2. **Özgün Türk Hukuku Uzantıları (`TrLaw/Logic/`):**
   - `Hierarchy.lean`: 6 kademeli Kelsen Türk Normlar Hiyerarşisi (`Anayasa > AY m.90/5 > Kanun / OHAL CBK > Olağan CBK > Yönetmelik > Tebliğ`).
   - `AYM.lean`: Anayasa Mahkemesi m.153/3 ertelemeli iptal zaman motoru (`≤ 366` gün); yeni düzenleme yapılmazsa yürürlük gününde doğacak açık kanun boşluğu (`Gap`) tanığını otomatik üretir.
   - `DeonticTR.lean`: 5 Türkçe kanuni istisna/karine operatörü (`saklı kalmak kaydıyla`, `bakılmaksızın`, `aksine hüküm bulunmadıkça`, `istisna`, `sayılır`) ve sıfır-float kesin rasyonel kesirler (`RatTR`).
3. **O(1) Yapısal Mevzuat Grafı (`TrLaw/Struct/Basic.lean`):** `idx : Option Nat` pozisyon tanığıyla `Kanun → Madde → Fıkra → Bent` atıflarını sabit zamanda doğrular (`Atif.tum_saglam`).
4. **3 Faz 1 Pilot Kanunu (`TrLaw/Acts/`):**
   - `Anayasa1982.lean`: m.11, m.90/5, m.104/17, m.153/3 hiyerarşi ve 270 günlük AYM erteleme boşluğu/onarım ispatları.
   - `KVKK6698.lean`: 6698 sayılı Kanunun 33 ana + 3 geçici maddesi, 2024 (7499 s.K.) `m.9` zaman çizelgesi, O(1) `m.18/1-(a)-(d)` atıfları, `72 saat / 5 iş günü / 30 gün` süre ızgarası ve Helly 1D ceza sınırları.
   - `TCK5237.lean`: TCK m.31 yaş aralıklarının (`[0,12)`, `[12,15)`, `[15,18)`, `[18,∞)`) tüm doğal sayılar için boşluksuz/çelişkisiz olduğunun `by decide` ispatı, hatalı `< 12` / `>= 13` taslağında `[12]` boşluğunun otomatik keşfi ve kesin rasyonel ceza kesirleri (`1/6`, `1/3`, `1/2`).
5. **Güneş Dili Ayrıştırıcısı & Çift Kanallı Veri Bağlayıcıları (`tools/`):**
   - `gunes_tr_law_parser.py`: Deterministik `O(L)` Türkçe morfo-semantik ayrıştırıcı ve Lean 4 kod üreticisi.
   - `data_connectors.py`: **Kanal A** (`resmigazete.gov.tr` / `mevzuat.gov.tr` FSEK m.31 + `TabiBERT` Apache-2.0) ve **Kanal B** (doğrudan `morfagen/ResmiGazete_Jsonl`, `morfagen/Morfagen_TBMM_Tutanak`, `boun-tabilab/turkish_parliamentary_data`, `PosUD-BOUN`, `PosUD-IMST`, `MultiNLI-TR` bağlayıcıları).

---

## 3-Katmanlı Open-Core Lisanslama ve Ekip

- **Açık Çekirdek ve Pilot Mevzuat (bu depo):** `Apache-2.0` ([LICENSE](LICENSE) ve [NOTICE](NOTICE)).
- **Kurumsal Çalışma Zamanı & Sektör Paketleri:** `ITouch Systems` Ticari / `BSL 1.1` (Sabit-Depolamalı `O(1) / 24-Bayt` WERR yönlendirme, tam Güneş Dili motoru, canlı Resmî Gazete / AYM API, Werracle kurumsal uyum).
- **Hak Sahibi ve Tek Kurum:** `ITouch Systems (Çukurova Üniversitesi Teknokent)`
- **İletişim:** `ask@answerr.me`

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

Bu çalışmanın veri, dil modeli ve biçimsel hukuk mantığı temellerine açık bilim ruhuyla katkı sağlayan tüm topluluklara ve araştırmacılara gönülden teşekkür ederiz:

- **[morfagen](https://huggingface.co/morfagen):** 2005-2026 dönemini kapsayan 84.507 maddelik [`morfagen/ResmiGazete_Jsonl`](https://huggingface.co/datasets/morfagen/ResmiGazete_Jsonl), [`morfagen/ResmiGazete`](https://huggingface.co/datasets/morfagen/ResmiGazete), [`morfagen/ResmiGazete_PDF`](https://huggingface.co/datasets/morfagen/ResmiGazete_PDF), 1,4 milyon sayfalık [`morfagen/Morfagen_TBMM_Tutanak`](https://huggingface.co/datasets/morfagen/Morfagen_TBMM_Tutanak) (1937-2024) ve [`morfagen/OngunOCR`](https://huggingface.co/spaces/morfagen/OngunOCR) arşivlerini titizlikle derleyip açık bilime sundukları için teşekkür ederiz.
- **[boun-tabilab](https://huggingface.co/boun-tabilab) (Boğaziçi Üniversitesi TABILAB):** Türkçe uzun-bağlam temel modeli [`boun-tabilab/TabiBERT`](https://huggingface.co/boun-tabilab/TabiBERT) (`arXiv:2512.23065`, Apache-2.0), [`boun-tabilab/turkish_parliamentary_data`](https://huggingface.co/datasets/boun-tabilab/turkish_parliamentary_data) (GNACT), [`PosUD-BOUN`](https://huggingface.co/datasets/boun-tabilab/PosUD-BOUN), [`PosUD-IMST`](https://huggingface.co/datasets/boun-tabilab/PosUD-IMST), [`MultiNLI-TR`](https://huggingface.co/datasets/boun-tabilab/MultiNLI-TR), [`SNLI-TR`](https://huggingface.co/datasets/boun-tabilab/SNLI-TR) ve [`Scifact-TR`](https://huggingface.co/datasets/boun-tabilab/Scifact-TR) kaynakları için teşekkür ederiz.
- **[lexifina/lean-us-law](https://github.com/lexifina/lean-us-law) (`CC0-1.0`):** `TrLaw/Logic/` altındaki 13 dosyalık evrensel soyut hukuk mantığı çekirdeği (`75` uyarlanmış `0 sorry` teorem) için teşekkür ederiz.
- **[richardsondx/lean-canadian-law](https://github.com/richardsondx/lean-canadian-law) (`MIT`):** Kayan noktasız kesin rasyonel kesir (`num/den`) ve birebir resmi metin alıntısı doğrulama desenleri için teşekkür ederiz.
