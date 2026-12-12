/**
 * studio.js — Interactive Simulators, Theorem Explorer, Replay & Audit Viewers
 * Copyright 2026 ITouch Systems (Cukurova University Technopark) — Apache-2.0
 */
(function () {
  "use strict";

  const NORM_NAMES = [
    "Tebliğ (0)", "Yönetmelik (1)", "Olağan CBK (2)",
    "Kanun / OHAL CBK (3)", "AY m.90/5 İnsan Hakları Andlaşması (4)", "Anayasa (5)"
  ];

  let curLang = "tr";
  let metricsData = null;
  let catalogData = null;
  let anchorsData = null;
  let goldenData = null;

  function $(id) { return document.getElementById(id); }

  window.switchTab = function (tabId, btnEl) {
    document.querySelectorAll(".tab-panel").forEach(p => p.classList.remove("active"));
    document.querySelectorAll(".tab-btn").forEach(b => b.classList.remove("active"));
    const panel = $(tabId);
    if (panel) panel.classList.add("active");
    if (btnEl) {
      btnEl.classList.add("active");
    } else {
      const matchBtn = document.querySelector(`.tab-btn[onclick*="'${tabId}'"]`);
      if (matchBtn) matchBtn.classList.add("active");
    }
    if (history.replaceState) {
      history.replaceState(null, "", `#${tabId}`);
    }
  };

  window.setPresetQuery = function (txt) {
    const inp = $("s2Query");
    if (inp) inp.value = txt;
  };

  window.saveS2Keys = function () {
    localStorage.setItem("leantrlaw_gemini_key", ($("s2GeminiKey").value || "").trim());
    localStorage.setItem("leantrlaw_openrouter_key", ($("s2OrKey").value || "").trim());
    localStorage.setItem("leantrlaw_custom_endpoint", ($("s2Endpoint").value || "").trim());
    $("s2KeyStatus").textContent = curLang === "tr"
      ? "Anahtarlar yalnızca tarayıcının localStorage alanında saklandı."
      : "Keys saved strictly in browser localStorage.";
  };

  window.clearS2Keys = function () {
    localStorage.removeItem("leantrlaw_gemini_key");
    localStorage.removeItem("leantrlaw_openrouter_key");
    localStorage.removeItem("leantrlaw_custom_endpoint");
    $("s2GeminiKey").value = "";
    $("s2OrKey").value = "";
    $("s2Endpoint").value = "";
    $("s2KeyStatus").textContent = curLang === "tr" ? "Temizlendi (Sıfır-Anahtar Modu aktif)." : "Cleared (Zero-Key Mode active).";
  };

  window.runS2Query = async function () {
    const query = ($("s2Query").value || "").trim();
    if (!query) return;
    const btn = $("s2RunBtn");
    const oldTxt = btn.textContent;
    btn.disabled = true;
    btn.textContent = curLang === "tr" ? "Sistem-1 + Sistem-2 Çalışıyor..." : "Running System-1 + System-2...";
    try {
      const res = await window.LeanTrLawSystem2.runSystem2Query({
        query,
        lang: curLang,
        geminiKey: $("s2GeminiKey").value,
        openrouterKey: $("s2OrKey").value,
        customEndpoint: $("s2Endpoint").value,
        catalog: catalogData,
        metrics: metricsData
      });
      $("s2SourcePill").textContent = `${res.source} · ${res.model}`;
      $("s2Output").textContent = res.answer;
      $("s2Trace").textContent = res.trace.map(t => `${t.provider}:${t.model} -> ${t.status}${t.ms ? ` (${t.ms}ms)` : ""}`).join("  |  ");
      const gBox = $("s2Grounding");
      if (res.matched && res.matched.length) {
        gBox.innerHTML = res.matched.map(t =>
          `<a class="thm-chip" href="https://github.com/pCwOrM/lean-tr-law/blob/main/${t.file}#L${t.line}" target="_blank">${t.module}.${t.name}</a>`
        ).join(" ");
      } else {
        gBox.textContent = "TrLaw.Logic.OpenTexture.belirsiz_asla_ihlal_degil";
      }
    } finally {
      btn.disabled = false;
      btn.textContent = oldTxt;
    }
  };

  // --- 9 Live Statutory Simulators ---
  function parseNormChoice(val) {
    const [lvlStr, tag] = String(val).split(":");
    const level = parseInt(lvlStr, 10);
    if (level === 3) {
      if (tag === "yibk") return { level: 3, sub: 2, label: "Yargıtay YİBK (3 · 2797 m.45)" };
      if (tag === "hgk") return { level: 3, sub: 1, label: "Yargıtay HGK (3 · TMK m.1 / HMK m.373)" };
      if (tag === "cgk") return { level: 3, sub: 1, label: "Yargıtay CGK (3 · CMK m.307 / TCK m.2)" };
      return { level: 3, sub: 3, label: "Kanun / OHAL CBK (3)" };
    }
    return { level, sub: 0, label: NORM_NAMES[level] || String(val) };
  }

  window.evalHierarchy = function () {
    const a = parseNormChoice($("normA").value);
    const b = parseNormChoice($("normB").value);
    const box = $("outHierarchy");
    if (a.level > b.level) {
      box.textContent = `SONUÇ: Norm A üstündür (${a.label} > ${b.label}).\nTeorem: norm_overrides_trans & yibk_hgk_cgk_kanun_ile_es_basamakta (0 sorry)`;
    } else if (b.level > a.level) {
      box.textContent = `SONUÇ: Norm B üstündür (${b.label} > ${a.label}).\nTeorem: norm_overrides_trans & yibk_hgk_cgk_kanun_ile_es_basamakta (0 sorry)`;
    } else if (a.level === 3 && a.sub !== b.sub) {
      const winner = a.sub > b.sub ? a.label : b.label;
      box.textContent =
        `EŞ BASAMAK (Kademe 3): Açık kanun çatışmasında ${winner} üstündür (acik_kanun_ictihat_catismasinda_ustun).\n` +
        `Kanun boşluğunda (.normBoslugu) ise YİBK/HGK/CGK boşluğu doldurur (hgk_kanun_boslugunu_doldurur).`;
    } else {
      box.textContent = `SONUÇ: Eşit kademe (${a.label}). lex posterior / lex specialis uygulanır.`;
    }
  };

  window.evalAYM = function () {
    const d = parseInt($("aymDay").value, 10);
    const rep = $("aymRep").checked;
    $("aymDayLbl").textContent = d;
    const box = $("outAYM");
    if (d < 270) {
      box.className = "out-box";
      box.textContent = `Gün ${d} < 270 (Erteleme Penceresi): Hüküm YÜRÜRLÜKTE (inForceOn = true).\nTeorem: aym_270_still_active_day_1269`;
    } else if (!rep) {
      box.className = "out-box warn";
      box.textContent = `Gün ${d} >= 270 (Yeni Yasa YOK): Kanıtlı Kanun Boşluğu (Gap)!\nTanık: annulment_effective_creates_gap`;
    } else {
      box.className = "out-box";
      box.textContent = `Gün ${d} >= 270 (TBMM Yeni Düzenleme): Boşluk KAPATILDI (Complete = true).\nTeorem: aym_270_repaired_complete`;
    }
  };

  window.evalTCK = function () {
    const age = Math.max(0, parseInt($("tckAge").value || "0", 10));
    const base = Math.max(1, parseInt($("tckBase").value || "1", 10));
    const kararBase = Math.max(0, parseInt($("tckKarar").value || "0", 10));
    let bracket = "", num = 1, den = 1;
    if (age < 12) { bracket = "[0, 12) · TCK m.31/1: Ceza sorumluluğu yok"; num = 0; den = 1; }
    else if (age < 15) { bracket = "[12, 15) · TCK m.31/2: 1/2 indirim"; num = 1; den = 2; }
    else if (age < 18) { bracket = "[15, 18) · TCK m.31/3: 1/3 indirim -> 2/3 kalan"; num = 2; den = 3; }
    else { bracket = "[18, ∞) · Tam ceza ehliyeti"; num = 1; den = 1; }
    const afterAge = Math.floor((base * num) / den);
    const afterM62 = Math.floor((afterAge * 5) / 6);
    const lehe = Math.min(afterM62, kararBase);
    $("outTCK").textContent =
      `${bracket}\nYaş + m.62 (5/6) sonrası (Olay Kanunu): ${afterM62} ay\nTCK m.7/2 Lehe Kanun min(${afterM62}, ${kararBase}): ${lehe} ay\nTeoremler: tck_m31_complete & lehe_global_optimal (0 sorry)`;
  };

  window.evalLabor = function () {
    const months = Math.max(0, parseInt($("iskMonths").value || "0", 10));
    const age = Math.max(15, parseInt($("iskAge").value || "15", 10));
    const ug = $("iskUnderground").checked;
    const ihbar = months < 6 ? 14 : (months < 18 ? 28 : (months < 36 ? 42 : 56));
    const years = Math.floor(months / 12);
    let izin = 0;
    if (years >= 1) {
      let base = years <= 5 ? 14 : (years < 15 ? 20 : 26);
      if (age <= 18 || age >= 50) base = Math.max(base, 20);
      izin = base + (ug ? 4 : 0);
    }
    $("outLabor").textContent =
      `4857 m.17 İhbar: ${ihbar} gün (${ihbar / 7} hafta)\n4857 m.53 Yıllık İzin (${years} yıl, yaş ${age}): ${izin} gün\nTeoremler: ihbar_monoton & yillikIzin_ust_sinir_30`;
  };

  window.evalMiras = function () {
    const z = $("mirasClass").value;
    const tereke = Math.max(0, parseInt($("mirasEstate").value || "0", 10));
    const disp = Math.max(0, parseInt($("mirasDisp").value || "0", 10));
    const table = {
      birinci: { es: [1, 4], zumre: [3, 4], sakli: [5, 8], tasarruf: [3, 8], label: "1. Zümre (Altsoy)" },
      ikinci:  { es: [1, 2], zumre: [1, 2], sakli: [5, 8], tasarruf: [3, 8], label: "2. Zümre (Anne-Baba)" },
      ucuncu:  { es: [3, 4], zumre: [1, 4], sakli: [9, 16], tasarruf: [7, 16], label: "3. Zümre (Büyükanne/Büyükbaba)" },
      yalniz:  { es: [1, 1], zumre: [0, 1], sakli: [3, 4], tasarruf: [1, 4], label: "Yalnız Sağ Kalan Eş" }
    };
    const r = table[z];
    const esAmt = Math.floor((tereke * r.es[0]) / r.es[1]);
    const zumreAmt = Math.floor((tereke * r.zumre[0]) / r.zumre[1]);
    const sakliAmt = Math.floor((tereke * r.sakli[0]) / r.sakli[1]);
    const tasSinir = Math.floor((tereke * r.tasarruf[0]) / r.tasarruf[1]);
    const tenkis = disp > tasSinir ? disp - tasSinir : 0;
    const barSakli = Math.round((r.sakli[0] / r.sakli[1]) * 100);
    $("mirasBarSakli").style.width = `${barSakli}%`;
    $("mirasBarTasarruf").style.width = `${100 - barSakli}%`;
    const box = $("outMiras");
    box.className = tenkis > 0 ? "out-box warn" : "out-box";
    box.textContent =
      `${r.label} | Eş Payı (${r.es[0]}/${r.es[1]}): ${esAmt.toLocaleString("tr-TR")} TL · Zümre (${r.zumre[0]}/${r.zumre[1]}): ${zumreAmt.toLocaleString("tr-TR")} TL\n` +
      `TMK m.506 Saklı Pay (${r.sakli[0]}/${r.sakli[1]}): ${sakliAmt.toLocaleString("tr-TR")} TL · Tasarruf Nisabı (${r.tasarruf[0]}/${r.tasarruf[1]}): ${tasSinir.toLocaleString("tr-TR")} TL\n` +
      `Tenkis Tutarı: ${tenkis.toLocaleString("tr-TR")} TL | Teoremler: miras_payi_bire_tam_korunum & sakli_pay_ve_tasarruf_bire_esit`;
  };

  window.evalM90 = function () {
    const exh = $("m90Exhaust").value;
    const days = Math.max(0, parseInt($("m90Days").value || "0", 10));
    const openTex = $("m90OpenTex").checked;
    const box = $("outM90");
    if (exh === "none") {
      box.className = "out-box";
      box.textContent = "HÜKÜM: belirsiz (.eksikOlgu) : İhlale çökmez.\nTeorem: m148_eksik_olgu_ihlal_olmaz";
    } else if (exh === "false") {
      box.className = "out-box warn";
      box.textContent = "HÜKÜM: ihlal : AY m.148/3 olağan kanun yolları tüketilmemiş.\nTeorem: m148_ic_hukuk_tukenmezse_ihlal";
    } else if (days > 30) {
      box.className = "out-box warn";
      box.textContent = `HÜKÜM: ihlal : 6216 m.47/5 30 günlük süre aşılmış (${days} > 30).\nTeorem: m148_30_gun_asimi_ihlal`;
    } else if (openTex) {
      box.className = "out-box";
      box.textContent = "HÜKÜM: belirsiz (.acikDoku) : AY m.13 ölçülülük takdiri L4 yargı alanındadır.\nTeorem: m148_acik_doku_asla_ihlal_degil";
    } else {
      box.className = "out-box";
      box.textContent = "HÜKÜM: saglandi : AY m.148/3 şekli kabul edilebilirlik şartları tamam.\nTeorem: m148_suresinde_ve_acik_saglandi";
    }
  };

  window.evalHMK = function () {
    const start = Math.max(1, Math.min(365, parseInt($("hmkStart").value || "1", 10)));
    const term = Math.max(0, parseInt($("hmkTerm").value || "0", 10));
    const recess = $("hmkRecess").checked;
    const holidays = new Set([1, 113, 121, 139, 196, 242, 302]);
    const isOff = g => holidays.has(g) || (g % 7 === 6) || (g % 7 === 0);
    const ilkIsGunu = g => { let cur = g; for (let i = 0; i < 10; i++) { if (isOff(cur)) cur++; else break; } return cur; };
    const ham = start + term;
    const inRecess = recess && ham >= 201 && ham <= 243;
    const res = inRecess ? ilkIsGunu(250) : ilkIsGunu(ham);
    $("outHMK").textContent =
      `Ham Bitiş Günü: ${ham}. gün | Adli Tatil (201..243): ${inRecess ? "EVET (+7 gün -> 250. gün)" : "HAYIR"}\n` +
      `Kesin Son İş Günü (HMK m.93/104): ${res}. gün\nTeoremler: ilkIsGunu_asla_geri_gitmez & hmk_adli_tatil_7_gun_uzar`;
  };

  window.evalParser = function () {
    const txt = $("lawTxt").value;
    const ov = [];
    if (/saklı\s+kalmak\s+kaydıyla/i.test(txt)) ov.push("sakliKalmakKaydiyla");
    if (/bakılmaksızın/i.test(txt)) ov.push("bakilmaksizin");
    if (/aksine\s+hüküm\s+bulunmadıkça/i.test(txt)) ov.push("aksineHukumBulunmadikca");
    let deontic = "may";
    if (/yasaktır|aktarılamaz|işlenemez/i.test(txt)) deontic = "mustNot";
    else if (/uygulanmaz|aranmaz/i.test(txt)) deontic = "mayNot";
    else if (/uygulanır|zorunludur|hükmolunur|bildirilir/i.test(txt)) deontic = "must";
    const refs = [];
    const re = /(\d+)\s*(?:[’']?(?:inci|ıncı|üncü|uncu|nci|ncı|ncü|ncu))?\s+madde(?:sinin|sine|sinde|sinden|si|nin|ne|nde|nden)?(?:\s+(birinci|ikinci|üçüncü|dördüncü|beşinci|\d+)\.?\s*fıkra)?/gi;
    let m;
    while ((m = re.exec(txt)) !== null) refs.push(`m.${m[1]}${m[2] ? "/" + m[2] : ""}`);
    $("outParser").textContent = `Deontik Kip: Norm.${deontic}\nİstisna Operatörleri: [${ov.join(", ") || "yok"}]\nTespit Edilen Atıflar: [${refs.join(", ") || "yok"}]`;
  };

  window.evalTreatyBridge = function () {
    const dt = parseInt($("tbDate").value, 10) || 20261212;
    const days = parseInt($("tbDays").value, 10) || 0;
    const grade = $("tbObsGrade").value;
    const lisPendens = $("tbLisPendens").checked;
    const limit = dt < 20220201 ? 180 : 120;
    const echrStatus = lisPendens
      ? ".ihlal (OP-ICCPR m.5(2)(a) & AİHS m.35(2)(b) derdestlik engeli)"
      : days > limit
        ? `.ihlal (AİHS m.35/1 Protokol 15: ${days} > ${limit} gün)`
        : `.saglandi (${days} <= ${limit} gün)`;
    const obsStatus = grade === "A" ? ".saglandi" : grade === "B" ? ".belirsiz .acikDoku" : ".ihlal";
    $("outTreatyBridge").textContent =
      `AİHS/OP: ${echrStatus}\n` +
      `BM HRC Sonuç Gözlemi Not ${grade}: ${obsStatus} | GC 34 m.19/1 kanaat mutlak (OHAL'de dahi ihlal)\n` +
      `Dayanak: TrLaw.Acts.HumanRightsTreatyBody (inter_regime_lis_pendens_mutex)`;
  };

  window.evalYargitayGap = function () {
    const state = $("ygLawState").value;
    const tur = $("ygType").value;
    const res = $("ygResistance").checked;
    const analogy = $("ygAnalogy").checked;
    const box = $("outYargitayGap");
    const scope = tur === "yibk"
      ? "genelBaglayiciErgaOmnes (2797 s.K. m.45/5)"
      : res
        ? "somutDirenmeBaglayici (HMK m.373/5 / CMK m.307/5)"
        : "yolGostericiIctihat";

    if (state !== "normBoslugu") {
      box.className = "out-box";
      const thm = state === "acikDoku" ? "acik_doku_takdiri_ictihatla_kapatilmaz" : "acik_kanun_ihlal_ictihatla_bozulamaz";
      box.textContent =
        `KANUN KORUNDU (${state}): İçtihat açık kanun hükmünü veya açık doku takdirini bozamaz.\n` +
        `Bağlayıcılık: ${scope} | Teorem: ${thm}`;
      return;
    }

    if (tur === "cgk" && analogy) {
      box.className = "out-box warn";
      box.textContent =
        `REDDEDİLDİ (.ihlal): TCK m.2/3 uyarınca Ceza Genel Kurulu kıyas yoluyla yeni suç veya ceza ihdas edemez!\n` +
        `Teorem: cgk_kiyasla_yeni_suc_ihdas_edemez`;
      return;
    }

    box.className = "out-box";
    box.textContent =
      `BOŞLUK DOLDURULDU (.saglandi): TMK m.1 kapsamında ${tur.toUpperCase()} kararı .normBoslugu boşluğunu kapattı.\n` +
      `Bağlayıcılık: ${scope} | Teorem: ${tur}_kanun_boslugunu_doldurur`;
  };

  // --- Theorem Explorer ---
  window.renderCatalog = function () {
    if (!catalogData || !catalogData.theorems) return;
    const q = ($("thmSearch").value || "").toLowerCase().trim();
    const origFilter = $("thmOrigin").value;
    const filtered = catalogData.theorems.filter(t => {
      if (origFilter !== "all" && t.origin !== origFilter) return false;
      if (!q) return true;
      return `${t.name} ${t.module} ${t.file}`.toLowerCase().includes(q);
    });
    $("thmCountLbl").textContent = `${filtered.length} / ${catalogData.theorems.length}`;
    const rows = filtered.slice(0, 120).map(t =>
      `<tr>
        <td><a href="https://github.com/pCwOrM/lean-tr-law/blob/main/${t.file}#L${t.line}" target="_blank" style="color:var(--teal);text-decoration:none;font-weight:600;">${t.name}</a></td>
        <td><code>${t.module}</code></td>
        <td><span class="badge ${t.origin === "original_trlaw" ? "gold" : "teal"}">${t.origin === "original_trlaw" ? "Özgün TR" : "CC0-1.0"}</span></td>
        <td style="color:var(--muted);">L${t.line}</td>
      </tr>`
    ).join("");
    $("thmTableBody").innerHTML = rows || `<tr><td colspan="4" style="color:var(--muted);">Eşleşme bulunamadı.</td></tr>`;
  };

  // --- Constitution Replay ---
  window.evalReplay = function () {
    const yr = parseInt($("replayYear").value, 10);
    $("replayYearLbl").textContent = yr;
    const ymd = yr * 10000 + 1212;
    const items = [
      { name: "m.1-4 Değiştirilemez Çekirdek", since: 19821109, label: "1982 (2709 s.K.)" },
      { name: "m.90/5 Temel Hak Antlaşması Üstünlüğü", since: 20040522, label: "2004 (5170 s.K.)" },
      { name: "m.148/3 AYM Bireysel Başvuru", since: 20100912, label: "2010 (5982 s.K.)" },
      { name: "m.104/17 CBK Normlar Hiyerarşisi", since: 20170416, label: "2017 (6771 s.K.)" }
    ];
    $("replayGrid").innerHTML = items.map(it => {
      const on = it.since <= ymd;
      return `<div class="member" style="border-left:3px solid ${on ? "var(--teal)" : "var(--crimson)"};">
        <strong>${it.name}</strong><br>
        <span style="font-size:0.82rem;color:${on ? "var(--teal)" : "var(--crimson)"};">${on ? "YÜRÜRLÜKTE (true)" : "HENÜZ YOK (false)"} · ${it.label}</span>
      </div>`;
    }).join("");
  };

  // --- Sync with nav.js global language switcher ---
  window.onPortalLangChange = function (lang) {
    curLang = lang;
  };

  // --- Initial Data Hydrate ---
  async function hydrate() {
    $("s2GeminiKey").value = localStorage.getItem("leantrlaw_gemini_key") || "";
    $("s2OrKey").value = localStorage.getItem("leantrlaw_openrouter_key") || "";
    $("s2Endpoint").value = localStorage.getItem("leantrlaw_custom_endpoint") || "";

    try {
      const mRes = await fetch("verified_metrics.json");
      if (mRes.ok) {
        metricsData = await mRes.json();
        $("kpiThms").textContent = metricsData.total_theorems;
        $("lblThms").textContent = `${metricsData.original_trlaw_theorems} Özgün TR + ${metricsData.adapted_kernel_theorems} CC0 (0 sorry)`;
        $("kpiFiles").textContent = metricsData.files_checked;
        $("kpiAxioms").textContent = `${metricsData.verified_axiom_checks} / ${metricsData.verified_axiom_checks}`;
        $("kpiNC").textContent = `${metricsData.negative_controls_passed}/${metricsData.negative_controls_total} · ${metricsData.golden_vectors_passed}/${metricsData.golden_vectors_total}`;
        $("kpiAnchors").textContent = `${metricsData.source_anchors_verified} / ${metricsData.source_anchors_total}`;
        $("kpiSha").textContent = metricsData.corpus_sha256.slice(0, 8);
      }
    } catch (_) {}

    try {
      const cRes = await fetch("theorem_catalog.json");
      if (cRes.ok) {
        catalogData = await cRes.json();
        renderCatalog();
      }
    } catch (_) {}

    try {
      const aRes = await fetch("source_anchors.json");
      if (aRes.ok) {
        anchorsData = await aRes.json();
        $("anchorsTableBody").innerHTML = (anchorsData.anchors || []).map(a =>
          `<tr><td><code>${a.kanun_no} m.${a.madde}</code></td><td><code>${a.lean_module}</code></td><td><code>${a.sha256.slice(0, 14)}...</code></td></tr>`
        ).join("");
      }
    } catch (_) {}

    try {
      const gRes = await fetch("golden_vectors_report.json");
      if (gRes.ok) {
        goldenData = await gRes.json();
        $("goldenSummaryLbl").textContent = `${goldenData.passed} / ${goldenData.total} Altın Vektör Birebir Eşleşti (all_passed=${goldenData.all_passed})`;
      }
    } catch (_) {}

    evalHierarchy(); evalAYM(); evalTCK(); evalLabor(); evalMiras(); evalM90(); evalHMK(); evalParser(); evalTreatyBridge(); evalYargitayGap(); evalReplay();

    const hashTab = (window.location.hash || "").replace("#", "");
    if (["tabSystem2", "tabSims", "tabCatalog", "tabReplay", "tabAudit", "tabPedigree"].includes(hashTab)) {
      window.switchTab(hashTab, null);
    }
  }

  document.addEventListener("DOMContentLoaded", hydrate);
})();