/**
 * studio.js — Interactive Simulators, Theorem Explorer, Replay & Audit Viewers
 * Copyright 2026 ITouch Systems (Cukurova University Technopark) — Apache-2.0
 */
(function () {
  "use strict";

  const NORM_NAMES_TR = [
    "Tebliğ (0)", "Yönetmelik (1)", "Olağan CBK (2)",
    "Kanun / OHAL CBK (3)", "AY m.90/5 İnsan Hakları Andlaşması (4)", "Anayasa (5)"
  ];
  const NORM_NAMES_EN = [
    "Communique (0)", "Regulation (1)", "Ordinary Presidential Decree (2)",
    "Statute / Emergency Decree (3)", "Constitution Art. 90/5 HR Treaty (4)", "Constitution (5)"
  ];

  let curLang = localStorage.getItem("leantrlaw_lang") || "tr";
  let metricsData = null;
  let catalogData = null;
  let anchorsData = null;
  let goldenData = null;
  let rgAuditData = null;
  let treatyAuditData = null;
  let mevAtifData = null;
  let lexTemporalData = null;

  function $(id) { return document.getElementById(id); }

  function escapeHtml(v) {
    return String(v == null ? "" : v)
      .replace(/&/g, "&amp;")
      .replace(/</g, "&lt;")
      .replace(/>/g, "&gt;")
      .replace(/"/g, "&quot;")
      .replace(/'/g, "&#39;");
  }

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
    if (query.length > 2000) {
      $("s2SourcePill").textContent = "security_guard · max_length";
      $("s2Output").textContent = curLang === "tr"
        ? "Sorgu en fazla 2000 karakter olabilir."
        : "Query must be at most 2000 characters.";
      return;
    }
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
          `<a class="thm-chip" href="https://github.com/pCwOrM/lean-tr-law/blob/main/${encodeURI(String(t.file))}#L${parseInt(t.line, 10) || 1}" target="_blank" rel="noopener noreferrer">${escapeHtml(t.module)}.${escapeHtml(t.name)}</a>`
        ).join(" ");
      } else {
        gBox.textContent = "TrLaw.Logic.OpenTexture.belirsiz_asla_ihlal_degil";
      }
    } finally {
      btn.disabled = false;
      btn.textContent = oldTxt;
    }
  };

  // --- 10 Live Statutory Simulators ---
  function parseNormChoice(val) {
    const [lvlStr, tag] = String(val).split(":");
    const level = parseInt(lvlStr, 10);
    const isEn = curLang === "en";
    if (level === 3) {
      if (tag === "yibk") return { level: 3, sub: 2, label: isEn ? "Yargıtay Grand Assembly YIBK (3 · Art. 45)" : "Yargıtay YİBK (3 · 2797 m.45)" };
      if (tag === "hgk") return { level: 3, sub: 1, label: isEn ? "Yargıtay Civil Assembly HGK (3 · TMK Art. 1)" : "Yargıtay HGK (3 · TMK m.1 / HMK m.373)" };
      if (tag === "cgk") return { level: 3, sub: 1, label: isEn ? "Yargıtay Criminal Assembly CGK (3 · TCK Art. 2)" : "Yargıtay CGK (3 · CMK m.307 / TCK m.2)" };
      return { level: 3, sub: 3, label: isEn ? "Statute / Emergency Decree (3)" : "Kanun / OHAL CBK (3)" };
    }
    const names = isEn ? NORM_NAMES_EN : NORM_NAMES_TR;
    return { level, sub: 0, label: names[level] || String(val) };
  }

  window.evalHierarchy = function () {
    const a = parseNormChoice($("normA").value);
    const b = parseNormChoice($("normB").value);
    const box = $("outHierarchy");
    const isEn = curLang === "en";
    if (a.level > b.level) {
      box.textContent = isEn
        ? `RESULT: Norm A prevails (${a.label} > ${b.label}).\nTheorem: norm_overrides_trans & yibk_hgk_cgk_kanun_ile_es_basamakta (0 sorry)`
        : `SONUÇ: Norm A üstündür (${a.label} > ${b.label}).\nTeorem: norm_overrides_trans & yibk_hgk_cgk_kanun_ile_es_basamakta (0 sorry)`;
    } else if (b.level > a.level) {
      box.textContent = isEn
        ? `RESULT: Norm B prevails (${b.label} > ${a.label}).\nTheorem: norm_overrides_trans & yibk_hgk_cgk_kanun_ile_es_basamakta (0 sorry)`
        : `SONUÇ: Norm B üstündür (${b.label} > ${a.label}).\nTeorem: norm_overrides_trans & yibk_hgk_cgk_kanun_ile_es_basamakta (0 sorry)`;
    } else if (a.level === 3 && a.sub !== b.sub) {
      const winner = a.sub > b.sub ? a.label : b.label;
      box.textContent = isEn
        ? `EQUAL TIER (Level 3): In direct conflict ${winner} prevails (acik_kanun_ictihat_catismasinda_ustun).\nOn statutory gap (.normBoslugu), Yargıtay YIBK/HGK/CGK fills the gap (hgk_kanun_boslugunu_doldurur).`
        : `EŞ BASAMAK (Kademe 3): Açık kanun çatışmasında ${winner} üstündür (acik_kanun_ictihat_catismasinda_ustun).\nKanun boşluğunda (.normBoslugu) ise YİBK/HGK/CGK boşluğu doldurur (hgk_kanun_boslugunu_doldurur).`;
    } else {
      box.textContent = isEn
        ? `RESULT: Equal tier (${a.label}). lex posterior / lex specialis applies.`
        : `SONUÇ: Eşit kademe (${a.label}). lex posterior / lex specialis uygulanır.`;
    }
  };

  window.evalAYM = function () {
    const d = parseInt($("aymDay").value, 10);
    const rep = $("aymRep").checked;
    $("aymDayLbl").textContent = d;
    const box = $("outAYM");
    const isEn = curLang === "en";
    if (d < 270) {
      box.className = "out-box";
      box.textContent = isEn
        ? `Day ${d} < 270 (Deferral Window): Provision IN FORCE (inForceOn = true).\nTheorem: aym_270_still_active_day_1269`
        : `Gün ${d} < 270 (Erteleme Penceresi): Hüküm YÜRÜRLÜKTE (inForceOn = true).\nTeorem: aym_270_still_active_day_1269`;
    } else if (!rep) {
      box.className = "out-box warn";
      box.textContent = isEn
        ? `Day ${d} >= 270 (No Replacement Act): Proved Statutory Gap!\nWitness: annulment_effective_creates_gap`
        : `Gün ${d} >= 270 (Yeni Yasa YOK): Kanıtlı Kanun Boşluğu (Gap)!\nTanık: annulment_effective_creates_gap`;
    } else {
      box.className = "out-box";
      box.textContent = isEn
        ? `Day ${d} >= 270 (Replacement Enacted): Gap CLOSED (Complete = true).\nTheorem: aym_270_repaired_complete`
        : `Gün ${d} >= 270 (TBMM Yeni Düzenleme): Boşluk KAPATILDI (Complete = true).\nTeorem: aym_270_repaired_complete`;
    }
  };

  window.evalTCK = function () {
    const age = Math.max(0, parseInt($("tckAge").value || "0", 10));
    const base = Math.max(1, parseInt($("tckBase").value || "1", 10));
    const kararBase = Math.max(0, parseInt($("tckKarar").value || "0", 10));
    const isEn = curLang === "en";
    let bracket = "", num = 1, den = 1;
    if (age < 12) { bracket = isEn ? "[0, 12) · TCK Art. 31/1: No criminal liability" : "[0, 12) · TCK m.31/1: Ceza sorumluluğu yok"; num = 0; den = 1; }
    else if (age < 15) { bracket = isEn ? "[12, 15) · TCK Art. 31/2: 1/2 reduction" : "[12, 15) · TCK m.31/2: 1/2 indirim"; num = 1; den = 2; }
    else if (age < 18) { bracket = isEn ? "[15, 18) · TCK Art. 31/3: 1/3 reduction -> 2/3 left" : "[15, 18) · TCK m.31/3: 1/3 indirim -> 2/3 kalan"; num = 2; den = 3; }
    else { bracket = isEn ? "[18, inf) · Full criminal liability" : "[18, ∞) · Tam ceza ehliyeti"; num = 1; den = 1; }
    const afterAge = Math.floor((base * num) / den);
    const afterM62 = Math.floor((afterAge * 5) / 6);
    const lehe = Math.min(afterM62, kararBase);
    $("outTCK").textContent = isEn
      ? `${bracket}\nAfter age + Art. 62 (5/6) (Offense Act): ${afterM62} months\nTCK Art. 7/2 Lex Mitior min(${afterM62}, ${kararBase}): ${lehe} months\nTheorems: tck_m31_complete & lehe_global_optimal (0 sorry)`
      : `${bracket}\nYaş + m.62 (5/6) sonrası (Olay Kanunu): ${afterM62} ay\nTCK m.7/2 Lehe Kanun min(${afterM62}, ${kararBase}): ${lehe} ay\nTeoremler: tck_m31_complete & lehe_global_optimal (0 sorry)`;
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
    $("outLabor").textContent = curLang === "en"
      ? `Law 4857 Art. 17 Notice: ${ihbar} days (${ihbar / 7} weeks)\nLaw 4857 Art. 53 Annual Leave (${years} yrs, age ${age}): ${izin} days\nTheorems: ihbar_monoton & yillikIzin_ust_sinir_30`
      : `4857 m.17 İhbar: ${ihbar} gün (${ihbar / 7} hafta)\n4857 m.53 Yıllık İzin (${years} yıl, yaş ${age}): ${izin} gün\nTeoremler: ihbar_monoton & yillikIzin_ust_sinir_30`;
  };

  window.evalMiras = function () {
    const z = $("mirasClass").value;
    const tereke = Math.max(0, parseInt($("mirasEstate").value || "0", 10));
    const disp = Math.max(0, parseInt($("mirasDisp").value || "0", 10));
    const isEn = curLang === "en";
    const table = {
      birinci: { es: [1, 4], zumre: [3, 4], sakli: [5, 8], tasarruf: [3, 8], tr: "1. Zümre (Altsoy)", en: "1st Class (Descendants)" },
      ikinci:  { es: [1, 2], zumre: [1, 2], sakli: [5, 8], tasarruf: [3, 8], tr: "2. Zümre (Anne-Baba)", en: "2nd Class (Parents)" },
      ucuncu:  { es: [3, 4], zumre: [1, 4], sakli: [9, 16], tasarruf: [7, 16], tr: "3. Zümre (Büyükanne/Büyükbaba)", en: "3rd Class (Grandparents)" },
      yalniz:  { es: [1, 1], zumre: [0, 1], sakli: [3, 4], tasarruf: [1, 4], tr: "Yalnız Sağ Kalan Eş", en: "Surviving Spouse Alone" }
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
    box.textContent = isEn
      ? `${r.en} | Spouse (${r.es[0]}/${r.es[1]}): ${esAmt.toLocaleString("en-US")} TL · Class (${r.zumre[0]}/${r.zumre[1]}): ${zumreAmt.toLocaleString("en-US")} TL\n` +
        `TMK Art. 506 Reserved (${r.sakli[0]}/${r.sakli[1]}): ${sakliAmt.toLocaleString("en-US")} TL · Disposable (${r.tasarruf[0]}/${r.tasarruf[1]}): ${tasSinir.toLocaleString("en-US")} TL\n` +
        `Clawback (Tenkis): ${tenkis.toLocaleString("en-US")} TL | Theorems: miras_payi_bire_tam_korunum & sakli_pay_ve_tasarruf_bire_esit`
      : `${r.tr} | Eş Payı (${r.es[0]}/${r.es[1]}): ${esAmt.toLocaleString("tr-TR")} TL · Zümre (${r.zumre[0]}/${r.zumre[1]}): ${zumreAmt.toLocaleString("tr-TR")} TL\n` +
        `TMK m.506 Saklı Pay (${r.sakli[0]}/${r.sakli[1]}): ${sakliAmt.toLocaleString("tr-TR")} TL · Tasarruf Nisabı (${r.tasarruf[0]}/${r.tasarruf[1]}): ${tasSinir.toLocaleString("tr-TR")} TL\n` +
        `Tenkis Tutarı: ${tenkis.toLocaleString("tr-TR")} TL | Teoremler: miras_payi_bire_tam_korunum & sakli_pay_ve_tasarruf_bire_esit`;
  };

  window.evalM90 = function () {
    const exh = $("m90Exhaust").value;
    const days = Math.max(0, parseInt($("m90Days").value || "0", 10));
    const openTex = $("m90OpenTex").checked;
    const box = $("outM90");
    const isEn = curLang === "en";
    if (exh === "none") {
      box.className = "out-box";
      box.textContent = isEn
        ? "VERDICT: belirsiz (.eksikOlgu) : Never collapses into violation.\nTheorem: m148_eksik_olgu_ihlal_olmaz"
        : "HÜKÜM: belirsiz (.eksikOlgu) : İhlale çökmez.\nTeorem: m148_eksik_olgu_ihlal_olmaz";
    } else if (exh === "false") {
      box.className = "out-box warn";
      box.textContent = isEn
        ? "VERDICT: ihlal : Constitution Art. 148/3 domestic remedies not exhausted.\nTheorem: m148_ic_hukuk_tukenmezse_ihlal"
        : "HÜKÜM: ihlal : AY m.148/3 olağan kanun yolları tüketilmemiş.\nTeorem: m148_ic_hukuk_tukenmezse_ihlal";
    } else if (days > 30) {
      box.className = "out-box warn";
      box.textContent = isEn
        ? `VERDICT: ihlal : Law 6216 Art. 47/5 30-day limit exceeded (${days} > 30).\nTheorem: m148_30_gun_asimi_ihlal`
        : `HÜKÜM: ihlal : 6216 m.47/5 30 günlük süre aşılmış (${days} > 30).\nTeorem: m148_30_gun_asimi_ihlal`;
    } else if (openTex) {
      box.className = "out-box";
      box.textContent = isEn
        ? "VERDICT: belirsiz (.acikDoku) : Art. 13 proportionality lies in L4 judicial discretion.\nTheorem: m148_acik_doku_asla_ihlal_degil"
        : "HÜKÜM: belirsiz (.acikDoku) : AY m.13 ölçülülük takdiri L4 yargı alanındadır.\nTeorem: m148_acik_doku_asla_ihlal_degil";
    } else {
      box.className = "out-box";
      box.textContent = isEn
        ? "VERDICT: saglandi : Constitution Art. 148/3 formal admissibility met.\nTheorem: m148_suresinde_ve_acik_saglandi"
        : "HÜKÜM: saglandi : AY m.148/3 şekli kabul edilebilirlik şartları tamam.\nTeorem: m148_suresinde_ve_acik_saglandi";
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
    $("outHMK").textContent = curLang === "en"
      ? `Raw End Day: Day ${ham} | Judicial Recess (201..243): ${inRecess ? "YES (+7d -> Day 250)" : "NO"}\n` +
        `Final Business Day (HMK Art. 93/104): Day ${res}\nTheorems: ilkIsGunu_asla_geri_gitmez & hmk_adli_tatil_7_gun_uzar`
      : `Ham Bitiş Günü: ${ham}. gün | Adli Tatil (201..243): ${inRecess ? "EVET (+7 gün -> 250. gün)" : "HAYIR"}\n` +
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
    $("outParser").textContent = curLang === "en"
      ? `Deontic Modality: Norm.${deontic}\nException Operators: [${ov.join(", ") || "none"}]\nDetected Cross-Refs: [${refs.join(", ") || "none"}]`
      : `Deontik Kip: Norm.${deontic}\nİstisna Operatörleri: [${ov.join(", ") || "yok"}]\nTespit Edilen Atıflar: [${refs.join(", ") || "yok"}]`;
  };

  window.evalTreatyBridge = function () {
    const dt = parseInt($("tbDate").value, 10) || 20261212;
    const days = parseInt($("tbDays").value, 10) || 0;
    const grade = $("tbObsGrade").value;
    const lisPendens = $("tbLisPendens").checked;
    const limit = dt < 20220201 ? 180 : 120;
    const isEn = curLang === "en";
    const echrStatus = lisPendens
      ? (isEn ? ".ihlal (OP-ICCPR Art. 5(2)(a) & ECHR Art. 35(2)(b) lis pendens bar)" : ".ihlal (OP-ICCPR m.5(2)(a) & AİHS m.35(2)(b) derdestlik engeli)")
      : days > limit
        ? (isEn ? `.ihlal (ECHR Art. 35/1 Protocol 15: ${days} > ${limit} days)` : `.ihlal (AİHS m.35/1 Protokol 15: ${days} > ${limit} gün)`)
        : (isEn ? `.saglandi (${days} <= ${limit} days)` : `.saglandi (${days} <= ${limit} gün)`);
    const obsStatus = grade === "A" ? ".saglandi" : grade === "B" ? ".belirsiz .acikDoku" : ".ihlal";
    $("outTreatyBridge").textContent = isEn
      ? `ECHR/OP: ${echrStatus}\n` +
        `UN HRC Concluding Obs Grade ${grade}: ${obsStatus} | GC 34 Art. 19(1) opinion absolute (even in emergency)\n` +
        `Authority: TrLaw.Acts.HumanRightsTreatyBody (inter_regime_lis_pendens_mutex)`
      : `AİHS/OP: ${echrStatus}\n` +
        `BM HRC Sonuç Gözlemi Not ${grade}: ${obsStatus} | GC 34 m.19/1 kanaat mutlak (OHAL'de dahi ihlal)\n` +
        `Dayanak: TrLaw.Acts.HumanRightsTreatyBody (inter_regime_lis_pendens_mutex)`;
  };

  window.evalYargitayGap = function () {
    const state = $("ygLawState").value;
    const tur = $("ygType").value;
    const res = $("ygResistance").checked;
    const analogy = $("ygAnalogy").checked;
    const box = $("outYargitayGap");
    const isEn = curLang === "en";
    const scope = tur === "yibk"
      ? (isEn ? "genelBaglayiciErgaOmnes (Law 2797 Art. 45/5)" : "genelBaglayiciErgaOmnes (2797 s.K. m.45/5)")
      : res
        ? (isEn ? "somutDirenmeBaglayici (HMK Art. 373/5 / CMK Art. 307/5)" : "somutDirenmeBaglayici (HMK m.373/5 / CMK m.307/5)")
        : "yolGostericiIctihat";

    if (state !== "normBoslugu") {
      box.className = "out-box";
      const thm = state === "acikDoku" ? "acik_doku_takdiri_ictihatla_kapatilmaz" : "acik_kanun_ihlal_ictihatla_bozulamaz";
      box.textContent = isEn
        ? `STATUTE PRESERVED (${state}): Precedent cannot override explicit statutory text or open-texture discretion.\n` +
          `Bindingness: ${scope} | Theorem: ${thm}`
        : `KANUN KORUNDU (${state}): İçtihat açık kanun hükmünü veya açık doku takdirini bozamaz.\n` +
          `Bağlayıcılık: ${scope} | Teorem: ${thm}`;
      return;
    }

    if (analogy) {
      box.className = "out-box warn";
      box.textContent = isEn
        ? `REJECTED (.ihlal): Under Anayasa Art. 38 & TCK Art. 2/3, no Yargitay assembly (${tur.toUpperCase()}) can create new crimes or penalties by analogy!\n` +
          `Theorem: tum_ictihat_turleri_tck_m2_kiyas_yasagina_tabi`
        : `REDDEDİLDİ (.ihlal): Anayasa m.38 ve TCK m.2/3 uyarınca hiçbir Yargıtay genel kurulu (${tur.toUpperCase()}) kıyas yoluyla yeni suç veya ceza ihdas edemez!\n` +
          `Teorem: tum_ictihat_turleri_tck_m2_kiyas_yasagina_tabi`;
      return;
    }

    box.className = "out-box";
    box.textContent = isEn
      ? `GAP FILLED (.saglandi): Under TMK Art. 1, ${tur.toUpperCase()} precedent filled .normBoslugu.\n` +
        `Bindingness: ${scope} | Theorem: ${tur}_kanun_boslugunu_doldurur`
      : `BOŞLUK DOLDURULDU (.saglandi): TMK m.1 kapsamında ${tur.toUpperCase()} kararı .normBoslugu boşluğunu kapattı.\n` +
        `Bağlayıcılık: ${scope} | Teorem: ${tur}_kanun_boslugunu_doldurur`;
  };

  window.evalDeniz = function () {
    const gtEl = $("denizGt");
    if (!gtEl) return;
    const gt = Math.max(0, parseInt(gtEl.value, 10) || 0);
    const flag = $("denizFlag").value;
    const rip = $("denizRiparian").value;
    const isEn = curLang === "en";
    let prop = 1000000;
    if (gt <= 2000) prop = 1000000;
    else if (gt <= 30000) prop = 1000000 + (gt - 2000) * 400;
    else if (gt <= 70000) prop = 1000000 + 28000 * 400 + (gt - 30000) * 300;
    else prop = 1000000 + 28000 * 400 + 40000 * 300 + (gt - 70000) * 200;
    const life = 2 * prop;
    const cab = flag === "foreign_domestic"
      ? (isEn ? ".ihlal (Law 815 Art. 1 foreign-flag cabotage barred · NC28)" : ".ihlal (815 s.K. m.1 yabancı bayraklı kabotaj yasak · NC28)")
      : (isEn ? ".saglandi (Permitted under Law 815)" : ".saglandi (815 s.K. uyarınca izinli)");
    const montreux = rip === "riparian"
      ? (isEn ? "Montreux Art. 13: 8-day diplomatic notice" : "Montrö m.13: En az 8 gün diplomatik bildirim")
      : (isEn ? "Montreux Art. 13/18: 15-day notice · 21d stay / 30,000t Black Sea cap" : "Montrö m.13/18: 15 gün bildirim · 21 gün / 30.000 ton Karadeniz tavanı");
    const box = $("outDeniz");
    box.className = flag === "foreign_domestic" ? "out-box warn" : "out-box";
    box.textContent = isEn
      ? `LLMC 1996 (TTK Art. 1328 · ${gt.toLocaleString("en-US")} GT):\n` +
        `Property Cap: ${prop.toLocaleString("en-US")} SDR | Injury/Life Cap: ${life.toLocaleString("en-US")} SDR (exact 2x)\n` +
        `Cabotage: ${cab} | ${montreux}`
      : `LLMC 1996 (TTK m.1328 · ${gt.toLocaleString("tr-TR")} GT):\n` +
        `Malvarlığı Tavanı: ${prop.toLocaleString("tr-TR")} SDR | Can/Yaralanma Tavanı: ${life.toLocaleString("tr-TR")} SDR (tam 2x)\n` +
        `Kabotaj: ${cab} | ${montreux}`;
  };

  window.evalOpenTextureBits = function () {
    const aEl = $("otBatchA");
    if (!aEl) return;
    const bitsOf = (v) => {
      if (v === "saglandi") return 0b10000;
      if (v === "ihlal") return 0b01000;
      if (v === "acikDoku") return 0b00100;
      if (v === "eksikOlgu") return 0b00010;
      if (v === "normBoslugu") return 0b00001;
      return 0b11000;
    };
    const mA = bitsOf(aEl.value);
    const mB = bitsOf($("otBatchB").value);
    const merged = mA | mB;
    const s = (merged & 0b10000) !== 0;
    const i = (merged & 0b01000) !== 0;
    const a = (merged & 0b00100) !== 0;
    const e = (merged & 0b00010) !== 0;
    const n = (merged & 0b00001) !== 0;
    let verdict = ".belirsiz .normBoslugu";
    let minState = "m_yok_normBoslugu";
    if (s && i) {
      verdict = ".catisma";
      minState = "MinimalOzet.catisma (state 1/13 · absorbing)";
    } else {
      const pol = i ? "ihlal" : (s ? "saglandi" : "yok");
      const unc = a ? "acikDoku" : (e ? "eksikOlgu" : (n ? "normBoslugu" : "yok"));
      minState = `MinimalOzet.durum .${pol} .${unc} (13-state 4-bit quotient)`;
      if (a) verdict = ".belirsiz .acikDoku";
      else if (e) verdict = ".belirsiz .eksikOlgu";
      else if (n) verdict = ".belirsiz .normBoslugu";
      else if (i) verdict = ".ihlal";
      else if (s) verdict = ".saglandi";
    }
    const bin5 = "0b" + merged.toString(2).padStart(5, "0");
    const isEn = curLang === "en";
    const box = $("outOpenTextureBits");
    box.className = verdict === ".catisma" || verdict === ".ihlal" ? "out-box warn" : "out-box";
    box.textContent = isEn
      ? `YorumOzeti5 (BitVec 5 OR): 0b${mA.toString(2).padStart(5, "0")} | 0b${mB.toString(2).padStart(5, "0")} = ${bin5}\n` +
        `Verdict: ${verdict} | ${minState}\n` +
        `Tight Lower Bounds: n < 13 impossible (4-bit) & w < 5 impossible (5-bit OR)`
      : `YorumOzeti5 (BitVec 5 OR): 0b${mA.toString(2).padStart(5, "0")} | 0b${mB.toString(2).padStart(5, "0")} = ${bin5}\n` +
        `Hüküm: ${verdict} | ${minState}\n` +
        `Sıkı Alt Sınırlar: n < 13 imkânsız (4-bit) ve w < 5 imkânsız (5-bit OR)`;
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
        <td><a href="https://github.com/pCwOrM/lean-tr-law/blob/main/${encodeURI(String(t.file))}#L${parseInt(t.line, 10) || 1}" target="_blank" rel="noopener noreferrer" style="color:var(--teal);text-decoration:none;font-weight:600;">${escapeHtml(t.name)}</a></td>
        <td><code>${escapeHtml(t.module)}</code></td>
        <td><span class="badge ${t.origin === "original_trlaw" ? "gold" : "teal"}">${t.origin === "original_trlaw" ? "Özgün TR" : "CC0-1.0"}</span></td>
        <td style="color:var(--muted);">L${parseInt(t.line, 10) || 1}</td>
      </tr>`
    ).join("");
    $("thmTableBody").innerHTML = rows || `<tr><td colspan="4" style="color:var(--muted);">Eşleşme bulunamadı.</td></tr>`;
  };

  // --- Constitution Replay ---
  window.evalReplay = function () {
    const yr = parseInt($("replayYear").value, 10);
    $("replayYearLbl").textContent = yr;
    const ymd = yr * 10000 + 1212;
    const isEn = curLang === "en";
    const items = [
      { name: isEn ? "Art. 1-4 Unamendable Core" : "m.1-4 Değiştirilemez Çekirdek", since: 19821109, label: isEn ? "1982 (Law 2709)" : "1982 (2709 s.K.)" },
      { name: isEn ? "Art. 90/5 HR Treaty Supremacy" : "m.90/5 Temel Hak Antlaşması Üstünlüğü", since: 20040522, label: isEn ? "2004 (Law 5170)" : "2004 (5170 s.K.)" },
      { name: isEn ? "Art. 148/3 Individual Application" : "m.148/3 AYM Bireysel Başvuru", since: 20100912, label: isEn ? "2010 (Law 5982)" : "2010 (5982 s.K.)" },
      { name: isEn ? "Art. 104/17 Decree Hierarchy" : "m.104/17 CBK Normlar Hiyerarşisi", since: 20170416, label: isEn ? "2017 (Law 6771)" : "2017 (6771 s.K.)" }
    ];
    $("replayGrid").innerHTML = items.map(it => {
      const on = it.since <= ymd;
      const st = isEn ? (on ? "IN FORCE (true)" : "NOT YET ENACTED (false)") : (on ? "YÜRÜRLÜKTE (true)" : "HENÜZ YOK (false)");
      return `<div class="member" style="border-left:3px solid ${on ? "var(--teal)" : "var(--crimson)"};">
        <strong>${escapeHtml(it.name)}</strong><br>
        <span style="font-size:0.82rem;color:${on ? "var(--teal)" : "var(--crimson)"};">${escapeHtml(st)} · ${escapeHtml(it.label)}</span>
      </div>`;
    }).join("");
  };

  function renderDynamicLabels() {
    const isEn = curLang === "en";
    if (metricsData) {
      $("kpiThms").textContent = metricsData.total_theorems;
      $("lblThms").textContent = isEn
        ? `${metricsData.original_trlaw_theorems} Original TR + ${metricsData.adapted_kernel_theorems} CC0 (0 sorry)`
        : `${metricsData.original_trlaw_theorems} Özgün TR + ${metricsData.adapted_kernel_theorems} CC0 (0 sorry)`;
      $("kpiFiles").textContent = metricsData.files_checked;
      $("kpiAxioms").textContent = `${metricsData.verified_axiom_checks} / ${metricsData.verified_axiom_checks}`;
      $("kpiNC").textContent = `${metricsData.negative_controls_passed}/${metricsData.negative_controls_total} · ${metricsData.golden_vectors_passed}/${metricsData.golden_vectors_total}`;
      $("kpiAnchors").textContent = `${metricsData.source_anchors_verified} / ${metricsData.source_anchors_total}`;
      $("kpiSha").textContent = metricsData.corpus_sha256.slice(0, 8);
    }
    if (goldenData) {
      $("goldenSummaryLbl").textContent = isEn
        ? `${goldenData.passed} / ${goldenData.total} Golden Vectors Exact Match (all_passed=${goldenData.all_passed})`
        : `${goldenData.passed} / ${goldenData.total} Altın Vektör Birebir Eşleşti (all_passed=${goldenData.all_passed})`;
    }
    if (rgAuditData && rgAuditData.summary && $("rgCorpusSummary")) {
      const s = rgAuditData.summary;
      $("rgCorpusSummary").textContent = isEn
        ? `${s.total_records_scanned} Official Gazette records (2022–2026), ${s.laws_parsed} Laws (${s.laws_consecutive_from_1} consecutive), ${s.aym_decisions_scanned} AYM decisions (${s.aym_annulment_pairs} annulment pairs), ${s.intra_law_refs_checked} intra-law refs (${s.intra_law_refs_dangling_candidates} dangling candidates), ${s.aym_annulment_collision_candidates} AYM collision candidates.`
        : `${s.total_records_scanned} Resmî Gazete kaydı (2022–2026), ${s.laws_parsed} Kanun (${s.laws_consecutive_from_1} ardışık), ${s.aym_decisions_scanned} AYM kararı (${s.aym_annulment_pairs} iptal çifti), ${s.intra_law_refs_checked} kanun-içi atıf (${s.intra_law_refs_dangling_candidates} kırık atıf adayı), ${s.aym_annulment_collision_candidates} AYM iptal çakışması adayı.`;
    }
    if (treatyAuditData && treatyAuditData.instruments && treatyAuditData.cross_references && $("treatyCorpusSummary")) {
      const ins = treatyAuditData.instruments;
      const cr = treatyAuditData.cross_references;
      $("treatyCorpusSummary").textContent = isEn
        ? `${(treatyAuditData.sources || []).length} official PDFs: ${ins.iccpr_articles}/53 ICCPR, ${ins.op_iccpr_articles}/14 OP-ICCPR, ${ins.echr_en_articles}/${ins.echr_tr_articles} ECHR EN↔TR parity, GC 29/32/34 (${ins.gc29_paragraphs}/${ins.gc32_paragraphs}/${ins.gc34_paragraphs} paras), ${cr.total_resolved}/${cr.total_checked} cross-references proved (target + verbatim source-text grounded).`
        : `${(treatyAuditData.sources || []).length} resmî PDF: ${ins.iccpr_articles}/53 ICCPR, ${ins.op_iccpr_articles}/14 OP-ICCPR, ${ins.echr_en_articles}/${ins.echr_tr_articles} AİHS EN↔TR eşliği, GC 29/32/34 (${ins.gc29_paragraphs}/${ins.gc32_paragraphs}/${ins.gc34_paragraphs} paragraf), ${cr.total_resolved}/${cr.total_checked} atıf hedef + kaynak madde metniyle çift yönlü kanıtlandı.`;
    }
    if (mevAtifData && mevAtifData.summary && $("mevAtifSummary")) {
      const ms = mevAtifData.summary;
      const ai = ms.ai_review || {};
      const bs = mevAtifData.bills_audit || {};
      $("mevAtifSummary").textContent = isEn
        ? `${ms.total_instruments.toLocaleString("en-US")} instruments (${ms.active_acts.toLocaleString("en-US")} active + ${ms.ghost_acts} ghosts), ${ms.total_refs_checked.toLocaleString("en-US")} citations, ${ms.broken_findings_total.toLocaleString("en-US")} broken findings across ${ms.acts_with_findings} acts (${ms.aym_annulled_total} AYM-annulled, ${ai.dogru} operative / ${ai.tarihsel} historical / ${ai.yanlis} false positives <0.5%), Kelsen split 490 upward / 353 primary / 85 secondary / 246 ghost, plus ${bs.laws_checked || 92} enacted-law bill checks. Upstream: eonurk/TR-law (MIT).`
        : `${ms.total_instruments.toLocaleString("tr-TR")} mevzuat (${ms.active_acts.toLocaleString("tr-TR")} yürürlükte + ${ms.ghost_acts} mülga hedef), ${ms.total_refs_checked.toLocaleString("tr-TR")} atıf, ${ms.acts_with_findings} mevzuatta ${ms.broken_findings_total.toLocaleString("tr-TR")} bozuk atıf (${ms.aym_annulled_total} AYM iptali, ${ai.dogru} operatif / ${ai.tarihsel} tarihsel / ${ai.yanlis} yanlış pozitif <%0,5), Kelsen dağılımı 490 yönetmelik→kanun / 353 kanun→kanun / 85 yönetmelik→yönetmelik / 246 mülga hedef ve ${bs.laws_checked || 92} kanun teklifi taraması. Kaynak: eonurk/TR-law (MIT).`;
    }
  }

  window.renderCorpusAudits = function () {
    const isEn = curLang === "en";
    const rgBody = $("rgCorpusTableBody");
    if (rgBody && rgAuditData) {
      const q = ($("rgCorpusSearch") ? $("rgCorpusSearch").value : "").toLowerCase().trim();
      const kind = $("rgCorpusFilter") ? $("rgCorpusFilter").value : "all";
      const rows = [];
      if (kind === "all" || kind === "aym_collision") {
        for (const c of (rgAuditData.aym_collision_candidates || [])) {
          const hay = `${c.src_law} ${c.src_baslik} ${c.tgt_law} ${c.aym_ek}`.toLowerCase();
          if (q && !hay.includes(q)) continue;
          const badge = isEn ? "AYM Collision" : "AYM Çakışması";
          const linkLbl = isEn ? "RG Law / AYM" : "RG Kanun / AYM";
          rows.push(`<tr>
            <td><span class="badge gold">${escapeHtml(badge)}</span></td>
            <td><code>${escapeHtml(c.src_law)} m.${escapeHtml(c.src_art)}</code> <span style="color:var(--muted);font-size:0.8rem;">(${escapeHtml(c.src_tarih)})</span></td>
            <td><code>${escapeHtml(c.tgt_law)} m.${escapeHtml(c.tgt_art)}</code> · <code>${escapeHtml(c.aym_ek)}</code></td>
            <td><a href="${encodeURI(String(c.aym_url || c.src_url || "#"))}" target="_blank" rel="noopener noreferrer" style="color:var(--teal);">${escapeHtml(linkLbl)}</a></td>
          </tr>`);
        }
      }
      if (kind === "all" || kind === "intra_dangling") {
        for (const d of (rgAuditData.intra_dangling_candidates || [])) {
          const hay = `${d.kanun_no} ${d.src_art} ${d.tgt_art} ${d.tarih}`.toLowerCase();
          if (q && !hay.includes(q)) continue;
          const badge = isEn ? "Intra-Law Candidate" : "Kanun-İçi Aday";
          const linkLbl = isEn ? "Official Gazette" : "Resmî Gazete";
          rows.push(`<tr>
            <td><span class="badge teal">${escapeHtml(badge)}</span></td>
            <td><code>${escapeHtml(d.kanun_no)} m.${escapeHtml(d.src_art)}</code> <span style="color:var(--muted);font-size:0.8rem;">(${escapeHtml(d.tarih)})</span></td>
            <td><code>bu Kanun m.${escapeHtml(d.tgt_art)}</code></td>
            <td><a href="${encodeURI(String(d.url || "#"))}" target="_blank" rel="noopener noreferrer" style="color:var(--teal);">${escapeHtml(linkLbl)}</a></td>
          </tr>`);
        }
      }
      const emptyMsg = isEn ? "No matching audit candidates." : "Eşleşen denetim adayı bulunamadı.";
      rgBody.innerHTML = rows.slice(0, 60).join("") || `<tr><td colspan="4" style="color:var(--muted);">${escapeHtml(emptyMsg)}</td></tr>`;
    }

    const trBody = $("treatyCorpusTableBody");
    if (trBody && treatyAuditData) {
      const pdfLbl = isEn ? "Official PDF" : "Resmî PDF";
      trBody.innerHTML = (treatyAuditData.sources || []).map(s =>
        `<tr>
          <td><strong>${escapeHtml(s.label)}</strong></td>
          <td>${parseInt(s.pages, 10) || 0}</td>
          <td><code>${escapeHtml(String(s.sha256 || "").slice(0, 14))}...</code></td>
          <td><a href="${encodeURI(String(s.url || "#"))}" target="_blank" rel="noopener noreferrer" style="color:var(--teal);">${escapeHtml(pdfLbl)}</a></td>
        </tr>`
      ).join("");
    }

    window.renderMevAtifAudit();
  };

  window.renderMevAtifAudit = function () {
    const body = $("mevAtifTableBody");
    if (!body || !mevAtifData) return;
    const isEn = curLang === "en";
    const scope = $("mevAtifScope") ? $("mevAtifScope").value : "all_1174";
    const statusFilter = $("mevAtifStatus") ? $("mevAtifStatus").value : "all";
    const kindFilter = $("mevAtifKind") ? $("mevAtifKind").value : "all";
    const q = ($("mevAtifSearch") ? $("mevAtifSearch").value : "").toLowerCase().trim();

    if (scope === "bills_92") {
      const bills = (mevAtifData.bills_audit && mevAtifData.bills_audit.laws) || [];
      const filteredBills = bills.filter(b => {
        if (statusFilter === "dogru" && !(b.flag_count > 0)) return false;
        if (statusFilter === "tarihsel" && b.flag_count > 0) return false;
        if (!q) return true;
        return `${b.law} ${b.title} ${b.accepted} ${JSON.stringify(b.by_kind || {})}`.toLowerCase().includes(q);
      });
      if ($("mevAtifCountLbl")) $("mevAtifCountLbl").textContent = `${filteredBills.length} / ${bills.length}`;
      const rows = filteredBills.slice(0, 100).map(b => {
        const flagged = b.flag_count > 0;
        const badgeCls = flagged ? "gold" : "teal";
        const stLbl = flagged
          ? (isEn ? `Flagged (${b.flag_count})` : `Bayraklı (${b.flag_count})`)
          : (isEn ? "Clean (0)" : "Temiz (0)");
        const kindsTxt = flagged
          ? Object.entries(b.by_kind || {}).map(([k, v]) => `${k}:${v}`).join(", ")
          : (isEn ? "No structural bill-lint flags" : "Yapısal kanun teklifi bayrağı yok");
        return `<tr>
          <td><span class="badge ${badgeCls}">${escapeHtml(stLbl)}</span></td>
          <td><code>K-${escapeHtml(b.law)}</code> <span style="color:var(--muted);font-size:0.78rem;">(${escapeHtml(b.accepted)})</span></td>
          <td style="font-size:0.82rem;">${escapeHtml(String(b.title || "").slice(0, 88))}</td>
          <td style="font-size:0.82rem;color:var(--muted);">${escapeHtml(kindsTxt)}</td>
        </tr>`;
      }).join("");
      const emptyMsg = isEn ? "No matching enacted-law bill records." : "Eşleşen kanun teklifi kaydı bulunamadı.";
      body.innerHTML = rows || `<tr><td colspan="4" style="color:var(--muted);">${escapeHtml(emptyMsg)}</td></tr>`;
      return;
    }

    const list = scope === "all_1174"
      ? (mevAtifData.all_findings || [])
      : scope === "core_origin"
        ? (mevAtifData.core_modeled_origin_findings || [])
        : scope === "core_target"
          ? (mevAtifData.core_modeled_target_findings || [])
          : (mevAtifData.aym_annulled_findings || []);
    const filtered = list.filter(r => {
      if (statusFilter !== "all" && r.ai_status !== statusFilter) return false;
      if (kindFilter !== "all" && r.kind !== kindFilter) return false;
      if (!q) return true;
      const hay = `${r.src_type}-${r.src_no} ${r.src_no} ${r.src_title || ""} ${r.src_loc} ${r.tgt_type}-${r.tgt_no} ${r.tgt_no} ${r.tgt_loc} ${r.kind} ${r.repealed_by} ${r.ai_note || ""}`.toLowerCase();
      return hay.includes(q);
    });
    if ($("mevAtifCountLbl")) {
      $("mevAtifCountLbl").textContent = `${filtered.length} / ${list.length}`;
    }
    const rows = filtered.slice(0, 100).map(r => {
      const badgeCls = r.ai_status === "dogru" ? "gold" : "teal";
      const statusLbl = r.ai_status === "dogru"
        ? (isEn ? ".ihlal (Operative)" : ".ihlal (Operatif)")
        : r.ai_status === "tarihsel"
          ? (isEn ? ".acikDoku (Historical)" : ".acikDoku (Tarihsel)")
          : (isEn ? ".saglandi (False Pos.)" : ".saglandi (Yanlış Poz.)");
      const tgtLabel = `${r.tgt_type}-${r.tgt_no || "?"}${r.tgt_loc ? " " + r.tgt_loc : ""}`;
      const detail = r.repealed_by
        ? `${r.kind} · ${r.repealed_by}${r.repealed_date ? " (" + r.repealed_date + ")" : ""}`
        : r.kind;
      return `<tr>
        <td><span class="badge ${badgeCls}">${escapeHtml(statusLbl)}</span></td>
        <td><code>${escapeHtml(r.src_type)}-${escapeHtml(r.src_no)} ${escapeHtml(r.src_loc)}</code></td>
        <td><code>${escapeHtml(tgtLabel)}</code></td>
        <td style="font-size:0.82rem;color:var(--muted);">${escapeHtml(detail)}</td>
      </tr>`;
    }).join("");
    const emptyMsg = isEn ? "No matching citation findings." : "Eşleşen mevzuat atıf bulgusu bulunamadı.";
    body.innerHTML = rows || `<tr><td colspan="4" style="color:var(--muted);">${escapeHtml(emptyMsg)}</td></tr>`;
  };

  window.renderLexifinaAudit = function () {
    const body = $("lexTemporalTableBody");
    const head = $("lexTemporalHead");
    if (!body || !lexTemporalData) return;
    const isEn = curLang === "en";
    const scope = $("lexTemporalScope") ? $("lexTemporalScope").value : "categories";
    const q = ($("lexTemporalSearch") ? $("lexTemporalSearch").value : "").trim().toLowerCase();

    if (scope === "categories") {
      if (head) {
        head.innerHTML = isEn
          ? "<tr><th>Category</th><th>Total Flags</th><th>In Law Texts</th><th>Reviewed / Surviving</th></tr>"
          : "<tr><th>Zafiyet Kategorisi</th><th>Toplam İşaret</th><th>Kanun Metninde</th><th>İncelenen / İtirazdan Geçen</th></tr>";
      }
      const list = lexTemporalData.categories || [];
      const filtered = list.filter(c => !q || `${c.category} ${c.category_tr}`.toLowerCase().includes(q));
      if ($("lexTemporalCountLbl")) $("lexTemporalCountLbl").textContent = `${filtered.length} / ${list.length}`;
      body.innerHTML = filtered.map(c => `<tr>
        <td><strong>${escapeHtml(isEn ? c.category : c.category_tr)}</strong></td>
        <td><code>${escapeHtml(c.flags)}</code></td>
        <td><code>${escapeHtml(c.in_law_texts)}</code></td>
        <td><span class="badge ${c.survive_rebuttal > 0 ? "gold" : "teal"}">${escapeHtml(c.model_reviewed)} / ${escapeHtml(c.survive_rebuttal)}</span></td>
      </tr>`).join("") || `<tr><td colspan="4" style="color:var(--muted);">${isEn ? "No matching categories." : "Eşleşen kategori bulunamadı."}</td></tr>`;
      return;
    }

    if (scope === "overlap") {
      if (head) {
        head.innerHTML = isEn
          ? "<tr><th>Statute</th><th>Lexifina Surviving Cases</th><th>Temporal Detectors</th><th>eonurk/TR-law Broken-Ref Mentions</th></tr>"
          : "<tr><th>Kanun No</th><th>Lexifina Vaka</th><th>Zamansal Dedektör</th><th>eonurk/TR-law Bozuk Atıf</th></tr>";
      }
      const list = lexTemporalData.cross_audit_overlap || [];
      const filtered = list.filter(r => !q || `${r.law_no} ${(r.lexifina_detectors || []).join(" ")}`.toLowerCase().includes(q));
      if ($("lexTemporalCountLbl")) $("lexTemporalCountLbl").textContent = `${filtered.length} / ${list.length}`;
      body.innerHTML = filtered.map(r => `<tr>
        <td><code>Kanun ${escapeHtml(r.law_no)}</code></td>
        <td><span class="badge gold">${escapeHtml(r.lexifina_surviving_cases)}</span></td>
        <td><code>${escapeHtml((r.lexifina_detectors || []).join(", "))}</code></td>
        <td><span class="badge teal">${escapeHtml(r.eonurk_broken_ref_mentions)}</span></td>
      </tr>`).join("") || `<tr><td colspan="4" style="color:var(--muted);">${isEn ? "No matching overlap statutes." : "Eşleşen ortak kanun bulunamadı."}</td></tr>`;
      return;
    }

    if (head) {
      head.innerHTML = isEn
        ? "<tr><th>Detector</th><th>Date &amp; Path</th><th>Reference</th><th>Cross-Audit &amp; Note</th></tr>"
        : "<tr><th>Dedektör</th><th>Tarih &amp; Dosya</th><th>Referans</th><th>Çapraz Denetim &amp; Not</th></tr>";
    }
    const list = lexTemporalData.surviving_cases || [];
    const filtered = list.filter(r => !q || `${r.detector} ${r.category} ${r.category_tr} ${r.law_no || ""} ${r.path} ${r.date} ${r.reference} ${r.review_note}`.toLowerCase().includes(q));
    if ($("lexTemporalCountLbl")) $("lexTemporalCountLbl").textContent = `${filtered.length} / ${list.length}`;
    body.innerHTML = filtered.map(r => {
      const badgeCls = r.detector === "same_day_conflict" ? "teal" : "gold";
      const overlapTag = r.in_eonurk_broken_refs
        ? (isEn ? `[Also in eonurk/TR-law: ${r.eonurk_finding_mentions}] ` : `[eonurk/TR-law kesişimi: ${r.eonurk_finding_mentions}] `)
        : "";
      return `<tr>
        <td><span class="badge ${badgeCls}">${escapeHtml(r.detector)}</span></td>
        <td><code>${escapeHtml(r.date)}</code><br><span style="font-size:0.78rem;color:var(--muted);">${escapeHtml(r.path)}</span></td>
        <td style="font-size:0.84rem;">${escapeHtml(r.reference)}</td>
        <td style="font-size:0.8rem;color:var(--muted);">${escapeHtml(overlapTag)}${escapeHtml(r.review_note.slice(0, 170))}</td>
      </tr>`;
    }).join("") || `<tr><td colspan="4" style="color:var(--muted);">${isEn ? "No matching cases." : "Eşleşen vaka bulunamadı."}</td></tr>`;
  };

  // --- Sync with nav.js global language switcher ---
  window.onPortalLangChange = function (lang) {
    curLang = lang;
    renderDynamicLabels();
    evalHierarchy(); evalAYM(); evalTCK(); evalLabor(); evalMiras(); evalM90(); evalHMK(); evalParser(); evalTreatyBridge(); evalYargitayGap(); evalDeniz(); evalOpenTextureBits(); evalReplay();
    renderCatalog();
    renderCorpusAudits();
    renderLexifinaAudit();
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
          `<tr><td><code>${escapeHtml(a.kanun_no)} m.${escapeHtml(a.madde)}</code></td><td><code>${escapeHtml(a.lean_module)}</code></td><td><code>${escapeHtml(String(a.sha256 || "").slice(0, 14))}...</code></td></tr>`
        ).join("");
      }
    } catch (_) {}

    try {
      const gRes = await fetch("golden_vectors_report.json");
      if (gRes.ok) {
        goldenData = await gRes.json();
      }
    } catch (_) {}

    try {
      const rgRes = await fetch("rg_corpus_audit.json");
      if (rgRes.ok) {
        rgAuditData = await rgRes.json();
      }
    } catch (_) {}

    try {
      const trRes = await fetch("treaty_corpus_audit.json");
      if (trRes.ok) {
        treatyAuditData = await trRes.json();
      }
    } catch (_) {}

    try {
      const mevRes = await fetch("mevzuat_atif_audit.json");
      if (mevRes.ok) {
        mevAtifData = await mevRes.json();
      }
    } catch (_) {}

    try {
      const lexRes = await fetch("lexifina_temporal_audit.json");
      if (lexRes.ok) {
        lexTemporalData = await lexRes.json();
      }
    } catch (_) {}

    renderDynamicLabels();
    renderCorpusAudits();
    renderLexifinaAudit();
    evalHierarchy(); evalAYM(); evalTCK(); evalLabor(); evalMiras(); evalM90(); evalHMK(); evalParser(); evalTreatyBridge(); evalYargitayGap(); evalDeniz(); evalOpenTextureBits(); evalReplay();

    const hashTab = (window.location.hash || "").replace("#", "");
    if (["tabSystem2", "tabSims", "tabCatalog", "tabReplay", "tabAudit", "tabPedigree"].includes(hashTab)) {
      window.switchTab(hashTab, null);
    }
  }

  document.addEventListener("DOMContentLoaded", hydrate);
})();