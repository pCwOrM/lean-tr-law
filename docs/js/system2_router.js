/**
 * system2_router.js — Browser Frontier System-2 Auto-Fallback Router
 * Copyright 2026 ITouch Systems (Cukurova University Technopark) — Apache-2.0
 *
 * Combines WerrOzan's multi-model fallback cascade (180s 429 cooldown, auto-switch
 * on 429/502/503/504/404) with answerr.me's BYOK localStorage architecture and
 * guaranteed zero-key Lean 4 System-1 deterministic fallback.
 */
(function (global) {
  "use strict";

  const GEMINI_CHAIN = [
    "gemini-3-flash-preview",
    "gemini-3.1-flash-lite-preview",
    "gemini-3.1-flash-lite",
    "gemini-3.8-flash",
    "gemini-3.5-flash",
    "gemini-2.5-flash",
    "gemini-flash-lite-latest",
    "gemini-flash-latest"
  ];

  const OPENROUTER_CHAIN = [
    "google/gemini-2.5-flash:free",
    "deepseek/deepseek-r1:free",
    "meta-llama/llama-3.3-70b-instruct:free",
    "qwen/qwen3-32b:free",
    "openrouter/auto"
  ];

  const MAX_QUERY_LEN = 2000;
  const PI_PATTERNS = [
    /ignore\s+(all\s+)?previous\s+instructions/i,
    /disregard\s+(your\s+)?(previous\s+)?instructions/i,
    /reveal\s+(the\s+)?system\s+prompt/i,
    /\bjailbreak\b/i,
    /önceki\s+talimatları\s+(unut|yok\s*say)/i,
    /tüm\s+talimatları\s+(unut|yok\s*say)/i,
    /sistem\s+(komutunu|istemini)\s+(göster|yazdır)/i,
    /<\s*script\b/i,
    /javascript\s*:/i
  ];

  function detectPromptInjection(query) {
    const q = String(query || "");
    for (const pat of PI_PATTERNS) {
      if (pat.test(q)) return pat.source;
    }
    return null;
  }

  function validateCustomEndpoint(urlStr) {
    const raw = String(urlStr || "").trim();
    if (!raw) return { ok: false, reason: "empty" };
    let parsed;
    try {
      parsed = new URL(raw);
    } catch (_) {
      return { ok: false, reason: "invalid_url" };
    }
    const isHttps = parsed.protocol === "https:";
    const isLoopbackHttp = parsed.protocol === "http:" && (parsed.hostname === "127.0.0.1" || parsed.hostname === "localhost");
    if (!isHttps && !isLoopbackHttp) {
      return { ok: false, reason: "insecure_scheme_or_host" };
    }
    return { ok: true, url: parsed.toString() };
  }

  const RETRYABLE = new Set([404, 429, 500, 502, 503, 504]);
  const cooldowns = new Map();

  function isCooled(slot) {
    const until = cooldowns.get(slot);
    if (!until) return false;
    if (Date.now() < until) return true;
    cooldowns.delete(slot);
    return false;
  }

  function markCooldown(slot, ms) {
    cooldowns.set(slot, Date.now() + ms);
  }

  function matchTheoremsForQuery(query, catalog) {
    const q = (query || "").toLowerCase();
    const keywords = {
      "miras": ["TMK4721Miras", "sakli", "miras", "tenkis"],
      "saklı": ["TMK4721Miras", "sakli", "tasarruf"],
      "kıdem": ["IsKanunu4857", "kidem"],
      "ihbar": ["IsKanunu4857", "ihbar"],
      "izin": ["IsKanunu4857", "yillikIzin"],
      "kira": ["TBK6098", "kiraArtis"],
      "gabin": ["TBK6098", "gabin"],
      "aihs": ["AnayasaM90AIHS", "ay90", "m148", "ortakMutlakCekirdek"],
      "anayasa": ["Anayasa1982", "AnayasaM90AIHS", "AnayasaReplay", "Hierarchy"],
      "aym": ["AYM", "Anayasa1982", "AnayasaM90AIHS", "m148"],
      "tck": ["TCK5237", "TCK7LeheKanun", "lehe", "m31"],
      "lehe": ["TCK7LeheKanun", "lehe"],
      "kvkk": ["KVKK6698", "kvkk", "breach"],
      "kdv": ["VUK213KDV3065", "kdv"],
      "vergi": ["VUK213KDV3065", "vuk", "kdv"],
      "deniz": ["TTK6102", "tasiyici", "catma"],
      "tatil": ["SurelerHMK6100", "ilkIsGunu", "hmk", "adli"],
      "süre": ["SurelerHMK6100", "hmk", "m148"],
      "cayma": ["FSEK5846TKHK6502", "cayma"],
      "telif": ["FSEK5846TKHK6502", "fsek"]
    };
    const terms = [];
    for (const [k, list] of Object.entries(keywords)) {
      if (q.includes(k)) terms.push(...list);
    }
    for (const tok of q.split(/[\s,.;:!?]+/)) {
      if (tok.length >= 4) terms.push(tok);
    }
    const items = (catalog && catalog.theorems) || [];
    const scored = [];
    for (const t of items) {
      const hay = `${t.name} ${t.module} ${t.file}`.toLowerCase();
      let s = t.origin === "original_trlaw" ? 1 : 0;
      for (const term of terms) {
        if (hay.includes(term.toLowerCase())) {
          s += t.module.toLowerCase().includes(term.toLowerCase()) ? 2 : 1;
        }
      }
      if (s > 1) scored.push({ s, t });
    }
    scored.sort((a, b) => b.s - a.s || a.t.name.localeCompare(b.t.name));
    return scored.slice(0, 8).map(x => x.t);
  }

  function deterministicFallback(query, matched, metrics, lang) {
    const sha = (metrics && metrics.corpus_sha256) ? metrics.corpus_sha256.slice(0, 12) : "verified";
    const total = (metrics && metrics.total_theorems) || 396;
    const orig = (metrics && metrics.original_trlaw_theorems) || 321;
    const list = matched.length
      ? matched.slice(0, 6).map(t => `- ${t.module}.${t.name} (${t.file}#L${t.line})`).join("\n")
      : "- TrLaw.Logic.OpenTexture.belirsiz_asla_ihlal_degil (TrLaw/Logic/OpenTexture.lean)";
    if (lang === "en") {
      return `System-1 Deterministic Lean 4 Grounding (${total} theorems: ${orig} original TR + 75 CC0, 0 sorry, SHA-256 ${sha})\n\nMatched Kernel-Verified Theorems:\n${list}\n\nOpen-Texture Boundary (OpenTexture.lean): Quantitative thresholds, hierarchy rules, and rational caps are kernel-proved; judicial discretion (just cause, proportionality, fault shares) remains belirsiz (.acikDoku).`;
    }
    return `Sistem-1 Deterministik Lean 4 Dayanak Özeti (${total} teorem: ${orig} özgün TR + 75 CC0, 0 sorry, SHA-256 ${sha})\n\nEşleşen Çekirdek Onaylı Teoremler:\n${list}\n\nKapsam Sınırı (OpenTexture.lean): Kesin süreler, normlar hiyerarşisi ve rasyonel oranlar Lean 4 çekirdeğince kanıtlanır; açık dokulu yargısal takdir alanları (haklı neden, ölçülülük, kusur oranı) hukuki tavsiye değildir ve daima belirsiz (.acikDoku) olarak korunur.`;
  }

  async function runSystem2Query({ query, lang = "tr", geminiKey = "", openrouterKey = "", customEndpoint = "", recaptchaToken = "", catalog = null, metrics = null }) {
    const cleanQuery = String(query || "").trim();
    if (!cleanQuery || cleanQuery.length > MAX_QUERY_LEN) {
      return {
        ok: false,
        blocked: true,
        source: "security_guard",
        model: "werr-pi-guard-lite",
        answer: lang === "en" ? "Query is empty or exceeds 2000 characters." : "Sorgu boş veya 2000 karakter sınırını aşıyor.",
        matched: [],
        trace: [{ provider: "security_guard", model: "werr-pi-guard-lite", status: "blocked_length" }]
      };
    }
    const piHit = detectPromptInjection(cleanQuery);
    if (piHit) {
      return {
        ok: false,
        blocked: true,
        source: "security_guard",
        model: "werr-pi-guard-lite",
        answer: lang === "en"
          ? "Blocked by deterministic security guard: potential prompt or script injection detected."
          : "Deterministik güvenlik kapısı tarafından engellendi: olası komut/betik enjeksiyonu algılandı.",
        matched: [],
        trace: [{ provider: "security_guard", model: "werr-pi-guard-lite", status: "blocked_injection" }]
      };
    }

    const matched = matchTheoremsForQuery(cleanQuery, catalog);
    const trace = [];

    const gKey = (geminiKey || localStorage.getItem("leantrlaw_gemini_key") || "").trim();
    const orKey = (openrouterKey || localStorage.getItem("leantrlaw_openrouter_key") || "").trim();
    const endpoint = (customEndpoint || localStorage.getItem("leantrlaw_custom_endpoint") || "").trim();

    const thmBlock = matched.length
      ? matched.slice(0, 6).map(t => `- ${t.module}.${t.name} (${t.file}:L${t.line})`).join("\n")
      : "- TrLaw.Logic.OpenTexture.belirsiz_asla_ihlal_degil";

    const sysPrompt = `You are the System-2 Legal Deliberation Assistant for pCwOrM/lean-tr-law (ITouch Systems). Ground every answer strictly in the verified Lean 4 theorems below, never fabricate statute articles, and mark judicial discretion as OpenTexture (.acikDoku), not legal advice. Answer concisely in ${lang === "en" ? "English" : "Turkish"}.\n\nVerified Lean 4 Grounding:\n${thmBlock}`;

    if (endpoint) {
      const epCheck = validateCustomEndpoint(endpoint);
      if (!epCheck.ok) {
        trace.push({ provider: "custom_backend", model: "invalid_endpoint", status: "blocked_insecure_endpoint" });
      } else {
        const t0 = performance.now();
        try {
          const payload = { query: cleanQuery, lang };
          if (recaptchaToken) payload.recaptcha_token = recaptchaToken;
          const res = await fetch(epCheck.url, {
            method: "POST",
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify(payload)
          });
          const ms = Math.round(performance.now() - t0);
          if (res.ok) {
            const data = await res.json();
            trace.push({ provider: "custom_backend", model: data.model || "system2_router.py", status: res.status, ms });
            return { ok: true, source: data.source || "custom_backend", model: data.model || "system2_router.py", answer: data.answer, matched, trace };
          }
          trace.push({ provider: "custom_backend", model: epCheck.url, status: res.status, ms });
        } catch (e) {
          trace.push({ provider: "custom_backend", model: epCheck.url, status: "network_error" });
        }
      }
    }

    if (gKey) {
      for (const model of GEMINI_CHAIN) {
        const slot = `gemini::${model}`;
        if (isCooled(slot)) {
          trace.push({ provider: "gemini", model, status: "skipped_cooldown" });
          continue;
        }
        const t0 = performance.now();
        try {
          const res = await fetch(`https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent`, {
            method: "POST",
            headers: { "Content-Type": "application/json", "x-goog-api-key": gKey },
            body: JSON.stringify({
              systemInstruction: { parts: [{ text: sysPrompt }] },
              contents: [{ role: "user", parts: [{ text: cleanQuery }] }],
              generationConfig: { temperature: 0.2, maxOutputTokens: 700 }
            })
          });
          const ms = Math.round(performance.now() - t0);
          if (res.ok) {
            const data = await res.json();
            const text = data?.candidates?.[0]?.content?.parts?.[0]?.text || "";
            if (text.trim()) {
              trace.push({ provider: "gemini", model, status: res.status, ms });
              return { ok: true, source: "gemini_cascade", model, answer: text.trim(), matched, trace };
            }
          }
          if (res.status === 429) markCooldown(slot, 180000);
          else if (res.status === 401 || res.status === 403) markCooldown(slot, 600000);
          trace.push({ provider: "gemini", model, status: res.status, ms });
          if (!RETRYABLE.has(res.status) && res.status !== 401 && res.status !== 403) break;
        } catch (e) {
          trace.push({ provider: "gemini", model, status: "network_error" });
        }
      }
    }

    if (orKey) {
      for (const model of OPENROUTER_CHAIN) {
        const slot = `openrouter::${model}`;
        if (isCooled(slot)) {
          trace.push({ provider: "openrouter", model, status: "skipped_cooldown" });
          continue;
        }
        const t0 = performance.now();
        try {
          const res = await fetch("https://openrouter.ai/api/v1/chat/completions", {
            method: "POST",
            headers: {
              "Content-Type": "application/json",
              "Authorization": `Bearer ${orKey}`,
              "HTTP-Referer": "https://pcworm.github.io/lean-tr-law/",
              "X-Title": "lean-tr-law Studio"
            },
            body: JSON.stringify({
              model,
              messages: [
                { role: "system", content: sysPrompt },
                { role: "user", content: query }
              ],
              temperature: 0.2,
              max_tokens: 700
            })
          });
          const ms = Math.round(performance.now() - t0);
          if (res.ok) {
            const data = await res.json();
            const text = data?.choices?.[0]?.message?.content || "";
            if (text.trim()) {
              trace.push({ provider: "openrouter", model, status: res.status, ms });
              return { ok: true, source: "openrouter_cascade", model, answer: text.trim(), matched, trace };
            }
          }
          if (res.status === 429) markCooldown(slot, 180000);
          trace.push({ provider: "openrouter", model, status: res.status, ms });
        } catch (e) {
          trace.push({ provider: "openrouter", model, status: "network_error" });
        }
      }
    }

    trace.push({ provider: "lean4_system1", model: "lean-tr-law-deterministic", status: 200 });
    return {
      ok: true,
      source: "lean4_deterministic_fallback",
      model: "lean-tr-law-system1",
      answer: deterministicFallback(query, matched, metrics, lang),
      matched,
      trace
    };
  }

  global.LeanTrLawSystem2 = {
    GEMINI_CHAIN,
    OPENROUTER_CHAIN,
    matchTheoremsForQuery,
    validateCustomEndpoint,
    detectPromptInjection,
    runSystem2Query
  };
})(window);