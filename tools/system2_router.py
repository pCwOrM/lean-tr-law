#!/usr/bin/env python3
"""
system2_router.py — Frontier System-2 Auto-Fallback Router Grounded in Lean 4 System-1
=====================================================================================
Copyright 2026 ITouch Systems (Cukurova University Technopark).
Licensed under the Apache License, Version 2.0.

Ports WerrOzan's resilient multi-key / multi-model fallback cascade (180s cooldown
on HTTP 429, 600s cooldown on HTTP 401/403, automatic switch on 429/502/503/504/404)
and answerr.me's dual-cognition (System-1 Deterministic + System-2 Frontier) pipeline:
  1. System-1 Grounding: `gunes_tr_law_parser.py` + `docs/theorem_catalog.json` +
     `docs/verified_metrics.json`.
  2. System-2 Frontier Cascade:
     - Google Gemini chain (`GEMINI_API_KEYS` / `GEMINI_API_KEY`)
     - OpenRouter `:free` / frontier chain (`OPENROUTER_API_KEY`)
  3. Guaranteed Zero-Key Deterministic Fallback: Never leaves any query unanswered.
"""
from __future__ import annotations

import argparse
import json
import os
import re
import threading
import time
import urllib.error
import urllib.parse
import urllib.request
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from typing import Any, Callable, Dict, List, Optional, Tuple

MAX_QUERY_CHARS = 2000
MAX_BODY_BYTES = 32768
RATE_LIMIT_MAX_REQ = 60
RATE_LIMIT_WINDOW_S = 60.0
DEFAULT_ALLOWED_ORIGINS = (
    "https://pcworm.github.io",
    "http://127.0.0.1",
    "http://localhost",
)
_PI_PATTERNS = [
    re.compile(r"ignore\s+(all\s+)?previous\s+instructions", re.IGNORECASE),
    re.compile(r"disregard\s+(your\s+)?(previous\s+)?instructions", re.IGNORECASE),
    re.compile(r"reveal\s+(the\s+)?system\s+prompt", re.IGNORECASE),
    re.compile(r"\bjailbreak\b", re.IGNORECASE),
    re.compile(r"önceki\s+talimatları\s+(unut|yok\s*say)", re.IGNORECASE),
    re.compile(r"tüm\s+talimatları\s+(unut|yok\s*say)", re.IGNORECASE),
    re.compile(r"sistem\s+(komutunu|istemini)\s+(göster|yazdır)", re.IGNORECASE),
    re.compile(r"<\s*script\b", re.IGNORECASE),
    re.compile(r"javascript\s*:", re.IGNORECASE),
]

REPO_ROOT = Path(__file__).resolve().parent.parent
CATALOG_PATH = REPO_ROOT / "docs" / "theorem_catalog.json"
METRICS_PATH = REPO_ROOT / "docs" / "verified_metrics.json"

try:
    from tools.gunes_tr_law_parser import parse_statutory_text
except ImportError:
    from gunes_tr_law_parser import parse_statutory_text

GEMINI_FALLBACK_CHAIN: List[str] = [
    "gemini-3-flash-preview",
    "gemini-3.1-flash-lite-preview",
    "gemini-3.1-flash-lite",
    "gemini-3.8-flash",
    "gemini-3.5-flash",
    "gemini-2.5-flash",
    "gemini-flash-lite-latest",
    "gemini-flash-latest",
]

OPENROUTER_FALLBACK_CHAIN: List[str] = [
    "google/gemini-2.5-flash:free",
    "deepseek/deepseek-r1:free",
    "meta-llama/llama-3.3-70b-instruct:free",
    "qwen/qwen3-32b:free",
    "openrouter/auto",
]

QUOTA_COOLDOWN_S = 180.0
AUTH_COOLDOWN_S = 600.0
RETRYABLE_HTTP = {404, 429, 500, 502, 503, 504}

_COOLDOWNS: Dict[str, float] = {}


def clear_cooldowns() -> None:
    _COOLDOWNS.clear()


def _fingerprint(key: str) -> str:
    k = key.strip()
    return f"...{k[-6:]}" if len(k) > 6 else "***"


def _is_cooled_down(key: str, model: Optional[str] = None, now: Optional[float] = None) -> bool:
    ts = now if now is not None else time.time()
    fp = _fingerprint(key)
    for slot in ([fp] if model is None else [fp, f"{fp}::{model}"]):
        until = _COOLDOWNS.get(slot)
        if until is not None:
            if until > ts:
                return True
            _COOLDOWNS.pop(slot, None)
    return False


def _mark_cooldown(key: str, model: Optional[str], duration: float, now: Optional[float] = None) -> None:
    ts = now if now is not None else time.time()
    fp = _fingerprint(key)
    slot = fp if model is None else f"{fp}::{model}"
    _COOLDOWNS[slot] = ts + duration


def _ordered_keys(keys: List[str], model: str) -> List[str]:
    healthy, cooled = [], []
    for k in keys:
        kt = k.strip()
        if not kt:
            continue
        if _is_cooled_down(kt, model):
            cooled.append(kt)
        else:
            healthy.append(kt)
    return healthy + cooled


def ground_query_in_lean4(query: str, max_theorems: int = 8) -> Dict[str, Any]:
    """System-1 deterministic Lean 4 grounding using Gunes Dili parser + theorem catalog."""
    clauses = parse_statutory_text(query, kanun_no="QUERY")
    q_low = query.lower()

    topic_keywords = {
        "miras": ["TMK4721Miras", "sakli", "miras", "tenkis"],
        "saklı pay": ["TMK4721Miras", "sakli", "tasarruf"],
        "iş": ["IsKanunu4857", "ihbar", "yillikIzin", "kidem", "hakliFesih"],
        "kıdem": ["IsKanunu4857", "kidem"],
        "ihbar": ["IsKanunu4857", "ihbar"],
        "izin": ["IsKanunu4857", "yillikIzin"],
        "kira": ["TBK6098", "kiraArtis", "tufe"],
        "gabin": ["TBK6098", "gabin"],
        "zamanaşımı": ["TBK6098", "VUK213", "TTK6102", "zamanasimi"],
        "aihs": ["AnayasaM90AIHS", "ay90", "m148", "ortakMutlakCekirdek"],
        "anayasa": ["Anayasa1982", "AnayasaM90AIHS", "AnayasaReplay", "Hierarchy"],
        "aym": ["AYM", "Anayasa1982", "AnayasaM90AIHS", "m148"],
        "tck": ["TCK5237", "TCK7LeheKanun", "lehe", "m31"],
        "lehe": ["TCK7LeheKanun", "lehe"],
        "ceza": ["TCK5237", "TCK7LeheKanun", "lehe", "m31"],
        "kvkk": ["KVKK6698", "kvkk", "breach"],
        "kdv": ["VUK213KDV3065", "kdv"],
        "vergi": ["VUK213KDV3065", "vuk", "kdv"],
        "deniz": ["TTK6102", "tasiyici", "catma", "deniz"],
        "çatma": ["TTK6102", "catma"],
        "tatil": ["SurelerHMK6100", "ilkIsGunu", "hmk", "adli"],
        "süre": ["SurelerHMK6100", "hmk", "m148"],
        "cayma": ["FSEK5846TKHK6502", "cayma"],
        "telif": ["FSEK5846TKHK6502", "fsek"],
    }

    search_terms: List[str] = []
    for k, vals in topic_keywords.items():
        if k in q_low:
            search_terms.extend(vals)
    for tok in q_low.replace(",", " ").replace(".", " ").split():
        if len(tok) >= 4:
            search_terms.append(tok)

    matched: List[Dict[str, Any]] = []
    if CATALOG_PATH.exists():
        cat = json.loads(CATALOG_PATH.read_text(encoding="utf-8"))
        theorems = cat.get("theorems", [])
        scored: List[Tuple[int, Dict[str, Any]]] = []
        for t in theorems:
            hay = f"{t.get('name','')} {t.get('module','')} {t.get('file','')}".lower()
            score = sum(2 if st.lower() in t.get("module", "").lower() else 1 for st in search_terms if st.lower() in hay)
            if t.get("origin") == "original_trlaw":
                score += 1
            if score > 1:
                scored.append((score, t))
        scored.sort(key=lambda x: (-x[0], x[1].get("name", "")))
        matched = [x[1] for x in scored[:max_theorems]]

    metrics = {}
    if METRICS_PATH.exists():
        metrics = json.loads(METRICS_PATH.read_text(encoding="utf-8"))

    return {
        "system1_parsed_clauses": len(clauses),
        "detected_deontic": [c.deontic for c in clauses],
        "detected_overrides": sorted({ov for c in clauses for ov in c.overrides}),
        "matched_theorems": matched,
        "corpus_sha256": metrics.get("corpus_sha256", ""),
        "total_theorems": metrics.get("total_theorems", 0),
        "original_trlaw_theorems": metrics.get("original_trlaw_theorems", 0),
    }


def deterministic_legal_brief(query: str, grounding: Dict[str, Any], lang: str = "tr") -> str:
    """Guaranteed zero-key deterministic Lean 4 grounded response."""
    thms = grounding.get("matched_theorems", [])
    thm_lines = "\n".join(
        f"- `{t['module']}.{t['name']}` ({t['file']}#L{t['line']})"
        for t in thms[:6]
    ) or "- `TrLaw.Logic.OpenTexture.belirsiz_asla_ihlal_degil` (TrLaw/Logic/OpenTexture.lean)"
    sha = (grounding.get("corpus_sha256") or "")[:12]
    if lang == "en":
        return (
            "### System-1 Deterministic Lean 4 Grounding Brief\n"
            f"Query: \"{query}\"\n\n"
            f"**Verified Corpus:** {grounding.get('total_theorems', 0)} theorems "
            f"({grounding.get('original_trlaw_theorems', 0)} original TR + 75 CC0, 0 sorry, SHA-256 `{sha}`).\n\n"
            "**Matched Kernel-Verified Theorems:**\n"
            f"{thm_lines}\n\n"
            "**Epistemic Boundary (`OpenTexture.lean`):** Quantitative deadlines, hierarchy rules, and rational caps "
            "are checked by the Lean 4 kernel; open-textured judicial standards (just cause, proportionality, fault ratios) "
            "remain explicitly `belirsiz (.acikDoku)` (not legal advice)."
        )
    return (
        "### Sistem-1 Deterministik Lean 4 Dayanak Özeti\n"
        f"Sorgu: \"{query}\"\n\n"
        f"**Doğrulanmış Külliyat:** {grounding.get('total_theorems', 0)} teorem "
        f"({grounding.get('original_trlaw_theorems', 0)} özgün TR + 75 CC0, 0 sorry, SHA-256 `{sha}`).\n\n"
        "**Eşleşen Çekirdek Onaylı Teoremler:**\n"
        f"{thm_lines}\n\n"
        "**Kapsam Sınırı (`OpenTexture.lean`):** Kesin süreler, normlar hiyerarşisi ve rasyonel oranlar Lean 4 çekirdeğince "
        "kanıtlanır; açık dokulu yargısal takdir alanları (haklı neden, ölçülülük, kusur oranı) hukuki tavsiye yerine geçmez "
        "ve daima `belirsiz (.acikDoku)` olarak korunur."
    )


def _default_http_post(url: str, headers: Dict[str, str], body: Dict[str, Any], timeout: float = 25.0) -> Tuple[int, str]:
    req = urllib.request.Request(
        url,
        data=json.dumps(body).encode("utf-8"),
        headers={"Content-Type": "application/json", **headers},
        method="POST",
    )
    try:
        with urllib.request.urlopen(req, timeout=timeout) as resp:
            return resp.status, resp.read().decode("utf-8", errors="replace")
    except urllib.error.HTTPError as e:
        return e.code, e.read().decode("utf-8", errors="replace")


def detect_prompt_injection(query: str) -> Optional[str]:
    """Return matching pattern if query contains prompt or script injection markers."""
    for pat in _PI_PATTERNS:
        if pat.search(query or ""):
            return pat.pattern
    return None


def resolve_cors_origin(origin: str) -> Optional[str]:
    """Validate Origin against explicit allowlist (env ALLOWED_ORIGINS or defaults)."""
    orig = (origin or "").strip().rstrip("/")
    if not orig:
        return None
    env_raw = os.getenv("ALLOWED_ORIGINS", "").strip()
    allowed = tuple(o.strip().rstrip("/") for o in env_raw.split(",") if o.strip()) if env_raw else DEFAULT_ALLOWED_ORIGINS
    if orig in allowed:
        return orig
    if re.fullmatch(r"http://(127\.0\.0\.1|localhost)(:\d{1,5})?", orig):
        return orig
    return None


def _default_form_post(url: str, headers: Dict[str, str], data: bytes, timeout: float = 8.0) -> Tuple[int, str]:
    req = urllib.request.Request(url, data=data, headers=headers, method="POST")
    try:
        with urllib.request.urlopen(req, timeout=timeout) as resp:
            return resp.status, resp.read().decode("utf-8", errors="replace")
    except urllib.error.HTTPError as e:
        return e.code, e.read().decode("utf-8", errors="replace")


def verify_recaptcha_v3(
    token: str,
    secret: str,
    min_score: float = 0.5,
    expected_action: Optional[str] = None,
    http_post: Optional[Callable[[str, Dict[str, str], bytes], Tuple[int, str]]] = None,
) -> Tuple[bool, Dict[str, Any]]:
    """Verify a Google reCAPTCHA v3 token server-side via siteverify."""
    tok = (token or "").strip()
    sec = (secret or "").strip()
    if not tok or not sec:
        return False, {"error": "missing_token_or_secret"}
    post = http_post or _default_form_post
    form_bytes = urllib.parse.urlencode({"secret": sec, "response": tok}).encode("utf-8")
    try:
        status, raw = post(
            "https://www.google.com/recaptcha/api/siteverify",
            {"Content-Type": "application/x-www-form-urlencoded"},
            form_bytes,
        )
        if status < 200 or status >= 300:
            return False, {"error": f"http_{status}"}
        data = json.loads(raw or "{}")
    except Exception as exc:
        return False, {"error": f"verify_exception:{type(exc).__name__}"}

    if data.get("success") is not True:
        return False, {"error": "siteverify_rejected", "codes": data.get("error-codes", [])}
    score = float(data.get("score", 0.0))
    if score < min_score:
        return False, {"error": "low_score", "score": score, "min_score": min_score}
    if expected_action and data.get("action") != expected_action:
        return False, {"error": "action_mismatch", "action": data.get("action")}
    return True, {"score": score, "action": data.get("action")}


class _RateLimiter:
    """Thread-safe per-IP sliding-window rate limiter."""

    def __init__(self, max_req: int = RATE_LIMIT_MAX_REQ, window_s: float = RATE_LIMIT_WINDOW_S) -> None:
        self.max_req = max_req
        self.window_s = window_s
        self._lock = threading.Lock()
        self._hits: Dict[str, List[float]] = {}

    def allow(self, ip: str, now: Optional[float] = None) -> bool:
        ts = time.monotonic() if now is None else now
        cutoff = ts - self.window_s
        with self._lock:
            buf = [t for t in self._hits.get(ip, []) if t > cutoff]
            if len(buf) >= self.max_req:
                self._hits[ip] = buf
                return False
            buf.append(ts)
            self._hits[ip] = buf
            return True

    def reset(self) -> None:
        with self._lock:
            self._hits.clear()


_RATE_LIMITER = _RateLimiter()


def run_frontier_cascade(
    query: str,
    gemini_keys: Optional[List[str]] = None,
    openrouter_key: Optional[str] = None,
    http_post: Optional[Callable[[str, Dict[str, str], Dict[str, Any]], Tuple[int, str]]] = None,
    lang: str = "tr",
) -> Dict[str, Any]:
    """Execute System-1 Lean 4 grounding + System-2 Frontier Auto-Fallback Cascade."""
    clean_query = (query or "").strip()
    if not clean_query or len(clean_query) > MAX_QUERY_CHARS:
        return {
            "ok": False,
            "blocked": True,
            "reason": "query_length",
            "source": "security_guard",
            "model": "werr-pi-guard-lite",
            "answer": "Query is empty or exceeds 2000 characters." if lang == "en" else "Sorgu boş veya 2000 karakter sınırını aşıyor.",
            "grounding": {},
            "trace": [{"provider": "security_guard", "model": "werr-pi-guard-lite", "status": "blocked_length"}],
        }
    pi_match = detect_prompt_injection(clean_query)
    if pi_match:
        return {
            "ok": False,
            "blocked": True,
            "reason": "prompt_injection",
            "source": "security_guard",
            "model": "werr-pi-guard-lite",
            "answer": (
                "Blocked by deterministic security guard: potential prompt or script injection detected."
                if lang == "en"
                else "Deterministik güvenlik kapısı tarafından engellendi: olası komut/betik enjeksiyonu algılandı."
            ),
            "grounding": {},
            "trace": [{"provider": "security_guard", "model": "werr-pi-guard-lite", "status": "blocked_injection"}],
        }
    grounding = ground_query_in_lean4(clean_query)
    post = http_post or _default_http_post
    trace: List[Dict[str, Any]] = []

    g_keys = gemini_keys if gemini_keys is not None else [
        k.strip() for k in (os.getenv("GEMINI_API_KEYS") or os.getenv("GEMINI_API_KEY") or "").split(",") if k.strip()
    ]
    or_key = openrouter_key if openrouter_key is not None else os.getenv("OPENROUTER_API_KEY", "").strip()

    thms_summary = "\n".join(
        f"- {t['module']}.{t['name']} ({t['file']}:L{t['line']})"
        for t in grounding.get("matched_theorems", [])[:6]
    ) or "- TrLaw.Logic.OpenTexture.belirsiz_asla_ihlal_degil"

    system_prompt = (
        "You are the System-2 Legal Deliberation Assistant for pCwOrM/lean-tr-law (ITouch Systems).\n"
        "You MUST ground every answer strictly in the verified Lean 4 theorems provided below. "
        "Never contradict a Lean proof, never fabricate article numbers, and always keep open-textured "
        "judicial discretion (hakli neden, olcululuk, durustluk) explicitly marked as judicial review (not legal advice).\n"
        f"Respond concisely in {'Turkish' if lang == 'tr' else 'English'}.\n\n"
        f"Verified Lean 4 Grounding (0 sorry):\n{thms_summary}"
    )

    # 1) Gemini multi-key / multi-model cascade (WerrOzan pattern)
    for model in GEMINI_FALLBACK_CHAIN:
        for key in _ordered_keys(g_keys, model):
            if _is_cooled_down(key, model):
                trace.append({"provider": "gemini", "model": model, "status": "skipped_cooldown"})
                continue
            t0 = time.time()
            url = f"https://generativelanguage.googleapis.com/v1beta/models/{model}:generateContent"
            payload = {
                "systemInstruction": {"parts": [{"text": system_prompt}]},
                "contents": [{"role": "user", "parts": [{"text": query}]}],
                "generationConfig": {"temperature": 0.2, "maxOutputTokens": 700},
            }
            try:
                status, raw = post(url, {"x-goog-api-key": key}, payload)
                ms = round((time.time() - t0) * 1000, 1)
                if 200 <= status < 300:
                    data = json.loads(raw)
                    text = data["candidates"][0]["content"]["parts"][0]["text"].strip()
                    trace.append({"provider": "gemini", "model": model, "status": status, "ms": ms})
                    return {
                        "ok": True,
                        "source": "gemini_cascade",
                        "model": model,
                        "answer": text,
                        "grounding": grounding,
                        "trace": trace,
                    }
                if status == 429:
                    _mark_cooldown(key, model, QUOTA_COOLDOWN_S)
                elif status in (401, 403):
                    _mark_cooldown(key, None, AUTH_COOLDOWN_S)
                trace.append({"provider": "gemini", "model": model, "status": status, "ms": ms})
                if status not in RETRYABLE_HTTP and status not in (401, 403):
                    break
            except Exception as exc:
                trace.append({"provider": "gemini", "model": model, "status": f"err:{type(exc).__name__}"})

    # 2) OpenRouter :free / frontier fallback cascade
    if or_key:
        for model in OPENROUTER_FALLBACK_CHAIN:
            if _is_cooled_down(or_key, model):
                trace.append({"provider": "openrouter", "model": model, "status": "skipped_cooldown"})
                continue
            t0 = time.time()
            url = "https://openrouter.ai/api/v1/chat/completions"
            payload = {
                "model": model,
                "messages": [
                    {"role": "system", "content": system_prompt},
                    {"role": "user", "content": query},
                ],
                "temperature": 0.2,
                "max_tokens": 700,
            }
            headers = {
                "Authorization": f"Bearer {or_key}",
                "HTTP-Referer": "https://pcworm.github.io/lean-tr-law/",
                "X-Title": "lean-tr-law System-2 Router",
            }
            try:
                status, raw = post(url, headers, payload)
                ms = round((time.time() - t0) * 1000, 1)
                if 200 <= status < 300:
                    data = json.loads(raw)
                    text = data["choices"][0]["message"]["content"].strip()
                    trace.append({"provider": "openrouter", "model": model, "status": status, "ms": ms})
                    return {
                        "ok": True,
                        "source": "openrouter_cascade",
                        "model": model,
                        "answer": text,
                        "grounding": grounding,
                        "trace": trace,
                    }
                if status == 429:
                    _mark_cooldown(or_key, model, QUOTA_COOLDOWN_S)
                elif status in (401, 403):
                    _mark_cooldown(or_key, None, AUTH_COOLDOWN_S)
                trace.append({"provider": "openrouter", "model": model, "status": status, "ms": ms})
            except Exception as exc:
                trace.append({"provider": "openrouter", "model": model, "status": f"err:{type(exc).__name__}"})

    # 3) Guaranteed Zero-Key Deterministic Lean 4 Fallback
    trace.append({"provider": "lean4_system1", "model": "lean-tr-law-deterministic", "status": 200})
    return {
        "ok": True,
        "source": "lean4_deterministic_fallback",
        "model": "lean-tr-law-system1",
        "answer": deterministic_legal_brief(query, grounding, lang=lang),
        "grounding": grounding,
        "trace": trace,
    }


class _RouterHandler(BaseHTTPRequestHandler):
    def log_message(self, format: str, *args: object) -> None:
        return

    def _send_json(self, code: int, obj: Dict[str, Any]) -> None:
        raw = json.dumps(obj, ensure_ascii=False).encode("utf-8")
        self.send_response(code)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("X-Content-Type-Options", "nosniff")
        self.send_header("X-Frame-Options", "DENY")
        self.send_header("Referrer-Policy", "no-referrer")
        self.send_header("Cache-Control", "no-store")
        self.send_header("Vary", "Origin")
        cors_origin = resolve_cors_origin(self.headers.get("Origin", ""))
        if cors_origin:
            self.send_header("Access-Control-Allow-Origin", cors_origin)
        self.send_header("Access-Control-Allow-Headers", "Content-Type, X-Recaptcha-Token")
        self.send_header("Access-Control-Allow-Methods", "POST, GET, OPTIONS")
        self.send_header("Content-Length", str(len(raw)))
        self.end_headers()
        self.wfile.write(raw)

    def do_OPTIONS(self) -> None:
        self._send_json(200, {"ok": True})

    def do_GET(self) -> None:
        if self.path.startswith("/health"):
            self._send_json(200, {
                "ok": True,
                "service": "lean-tr-law-system2-router",
                "gemini_chain": len(GEMINI_FALLBACK_CHAIN),
                "openrouter_chain": len(OPENROUTER_FALLBACK_CHAIN),
                "recaptcha_enabled": bool(os.getenv("RECAPTCHA_SECRET_KEY", "").strip()),
            })
            return
        self._send_json(404, {"ok": False, "error": "not_found"})

    def do_POST(self) -> None:
        if not self.path.startswith("/v1/query"):
            self._send_json(404, {"ok": False, "error": "not_found"})
            return

        client_ip = self.client_address[0] if self.client_address else "unknown"
        if not _RATE_LIMITER.allow(client_ip):
            self._send_json(429, {"ok": False, "error": "rate_limit_exceeded"})
            return

        try:
            length = int(self.headers.get("Content-Length", "0"))
        except ValueError:
            self._send_json(400, {"ok": False, "error": "invalid_content_length"})
            return
        if length < 0:
            self._send_json(400, {"ok": False, "error": "invalid_content_length"})
            return
        if length > MAX_BODY_BYTES:
            # Drain bounded bytes so Windows/TCP does not emit RST before client reads 413
            try:
                self.rfile.read(min(length, MAX_BODY_BYTES * 2))
            except Exception:
                pass
            self._send_json(413, {"ok": False, "error": "payload_too_large"})
            return

        try:
            raw_body = self.rfile.read(length).decode("utf-8") if length > 0 else "{}"
            body = json.loads(raw_body or "{}")
        except (UnicodeDecodeError, json.JSONDecodeError):
            self._send_json(400, {"ok": False, "error": "invalid_json"})
            return
        if not isinstance(body, dict):
            self._send_json(400, {"ok": False, "error": "invalid_json"})
            return

        query = str(body.get("query", "")).strip()
        lang = "en" if str(body.get("lang", "tr")).lower() == "en" else "tr"
        if not query:
            self._send_json(400, {"ok": False, "error": "empty_query"})
            return
        if len(query) > MAX_QUERY_CHARS:
            self._send_json(400, {"ok": False, "error": "query_too_long"})
            return

        recaptcha_secret = os.getenv("RECAPTCHA_SECRET_KEY", "").strip()
        if recaptcha_secret:
            token = str(body.get("recaptcha_token") or self.headers.get("X-Recaptcha-Token") or "").strip()
            min_score = float(os.getenv("RECAPTCHA_MIN_SCORE", "0.5"))
            expected_action = os.getenv("RECAPTCHA_EXPECTED_ACTION", "").strip() or None
            ok_cap, detail = verify_recaptcha_v3(token, recaptcha_secret, min_score=min_score, expected_action=expected_action)
            if not ok_cap:
                self._send_json(403, {"ok": False, "error": "recaptcha_failed", "detail": detail})
                return

        res = run_frontier_cascade(query, lang=lang)
        self._send_json(400 if res.get("blocked") else 200, res)


def main() -> int:
    ap = argparse.ArgumentParser(description="lean-tr-law Frontier System-2 Auto-Fallback Router")
    ap.add_argument("--query", type=str, default=None, help="Run a single legal query")
    ap.add_argument("--lang", type=str, default="tr", choices=["tr", "en"])
    ap.add_argument("--serve", action="store_true", help="Start local HTTP JSON server")
    ap.add_argument("--host", type=str, default="127.0.0.1")
    ap.add_argument("--port", type=int, default=8590)
    args = ap.parse_args()

    if args.serve:
        srv = ThreadingHTTPServer((args.host, args.port), _RouterHandler)
        print(f"lean-tr-law System-2 Router listening on http://{args.host}:{args.port}")
        srv.serve_forever()
        return 0

    if args.query:
        res = run_frontier_cascade(args.query, lang=args.lang)
        print(json.dumps(res, indent=2, ensure_ascii=False))
        return 0

    ap.print_help()
    return 0


if __name__ == "__main__":
    raise SystemExit(main())