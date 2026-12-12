# Security Policy

Maintained by **ITouch Systems (Cukurova University Technopark)**.

## Reporting a Vulnerability

If you discover a security issue in the Lean 4 corpus, Python tools, or static web portal, report it privately to `ask@answerr.me` with reproduction steps and the affected file or endpoint. Please do not open public issues with exploit payloads before a fix is released.

## Static Web Portal (`docs/`)

Every HTML page enforces a `<meta http-equiv="Content-Security-Policy">` policy that restricts scripts, styles, images, objects, base URIs, and network connections to self and the explicit BYOK LLM API origins (`generativelanguage.googleapis.com`, `openrouter.ai`, and loopback `127.0.0.1` or `localhost`). Every page sets `<meta name="referrer" content="no-referrer">`, and all external `target="_blank"` links include `rel="noopener noreferrer"`.

Dynamic values rendered inside `docs/js/studio.js` (theorem catalog, System-2 grounding chips, SHA-256 source anchors, and constitution replay cards) are escaped with `escapeHtml()` before DOM insertion. Optional Gemini and OpenRouter API keys stay strictly in browser `localStorage` and are never sent to any repository server; Gemini browser requests pass the key via the `x-goog-api-key` header rather than URL query parameters. `docs/js/system2_router.js` restricts custom System-2 endpoints to `https://` or loopback `http://127.0.0.1` / `http://localhost`, caps queries at 2,000 characters, and blocks common prompt or script injection patterns before network calls.

## Optional Self-Hosted Router (`tools/system2_router.py --serve`)

The local JSON server disables wildcard CORS (`*`) and only accepts `https://pcworm.github.io`, loopback origins, or origins listed in `ALLOWED_ORIGINS`. It enforces a 32 KB request body cap (`413`), a 2,000-character query limit (`400`), per-IP sliding-window rate limiting (60 requests per 60 seconds, `429`), deterministic EN/TR prompt-injection filtering, and response hardening headers (`X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`, `Referrer-Policy: no-referrer`, `Cache-Control: no-store`).

## Opt-In Google reCAPTCHA v3 (Server-Side Only)

The public GitHub Pages site is static and has no server-side verification backend, so it does not embed client-only reCAPTCHA scripts. When running `tools/system2_router.py --serve` behind a public proxy, enable server-side reCAPTCHA v3 verification via environment variables:

```powershell
$env:RECAPTCHA_SECRET_KEY = "<your-secret-key>"
$env:RECAPTCHA_MIN_SCORE = "0.5"
$env:RECAPTCHA_EXPECTED_ACTION = "system2_query"  # optional
python tools/system2_router.py --serve
```

Never commit `RECAPTCHA_SECRET_KEY` or API keys to the repository. For high-volume production deployments, migrate from the legacy `siteverify` endpoint to Google Cloud reCAPTCHA Enterprise `CreateAssessment`.
