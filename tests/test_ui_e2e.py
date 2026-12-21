"""
End-to-end Playwright UI, mobile responsiveness, and functional UX tests
for the lean-tr-law 5-page static portal (docs/).
"""
from __future__ import annotations

import functools
import threading
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from typing import Generator

import pytest
from playwright.sync_api import sync_playwright

DOCS_DIR = Path(__file__).resolve().parent.parent / "docs"
PAGES = ["index.html", "kilavuz.html", "teknoloji.html", "halk-dili.html", "vitrin.html", "ecosystem.html"]
VIEWPORTS = [
    ("xs-mobile", {"width": 320, "height": 568}),
    ("mobile", {"width": 375, "height": 812}),
    ("tablet", {"width": 768, "height": 1024}),
    ("desktop", {"width": 1440, "height": 900}),
]


class QuietHandler(SimpleHTTPRequestHandler):
    def log_message(self, format: str, *args: object) -> None:
        pass


@pytest.fixture(scope="module")
def portal_url() -> Generator[str, None, None]:
    handler = functools.partial(QuietHandler, directory=str(DOCS_DIR))
    server = ThreadingHTTPServer(("127.0.0.1", 0), handler)
    port = server.server_address[1]
    thread = threading.Thread(target=server.serve_forever, daemon=True)
    thread.start()
    try:
        yield f"http://127.0.0.1:{port}"
    finally:
        server.shutdown()
        server.server_close()


@pytest.mark.parametrize("vp_name,viewport", VIEWPORTS)
def test_all_pages_responsive_and_clean(portal_url: str, vp_name: str, viewport: dict) -> None:
    with sync_playwright() as p:
        browser = p.chromium.launch(headless=True)
        context = browser.new_context(viewport=viewport)
        page = context.new_page()

        console_errors: list[str] = []
        page_errors: list[str] = []
        bad_responses: list[str] = []

        page.on("console", lambda msg: console_errors.append(msg.text) if msg.type == "error" else None)
        page.on("pageerror", lambda err: page_errors.append(str(err)))
        page.on(
            "response",
            lambda res: bad_responses.append(f"{res.status} {res.url}")
            if res.status >= 400 and "favicon.ico" not in res.url
            else None,
        )

        for pg in PAGES:
            page.goto(f"{portal_url}/{pg}", wait_until="networkidle")
            page.evaluate("document.querySelectorAll('details').forEach(d => d.open = true)")
            metrics = page.evaluate("""() => {
                const iw = window.innerWidth;
                const sw = document.documentElement.scrollWidth;
                const bad = [];
                document.querySelectorAll("h1,h2,h3,p,a,button,table,pre,.card,.status-pill,.kpi,.member,.flow-step,input,select,textarea,code,video,img,iframe,.video-shell").forEach(el => {
                    if (el.offsetParent === null) return;
                    const r = el.getBoundingClientRect();
                    if (r.right > iw + 2 && !el.closest(".table-wrap") && !el.closest("pre") && !el.closest(".out-box")) {
                        bad.push({tag: el.tagName, cls: String(el.className), right: Math.round(r.right), iw});
                    }
                });
                const smallTaps = [];
                if (iw === 375) {
                    document.querySelectorAll("button, .btn, .tab-btn, .preset-btn, summary, .copy-btn").forEach(el => {
                        if (el.offsetParent === null) return;
                        const r = el.getBoundingClientRect();
                        if (r.height > 0 && r.height < 36) {
                            smallTaps.push({tag: el.tagName, cls: String(el.className), h: Math.round(r.height), txt: (el.innerText||"").slice(0,25)});
                        }
                    });
                }
                return {sw, iw, bad, smallTaps};
            }""")
            assert metrics["sw"] <= metrics["iw"] + 1, (
                f"Horizontal overflow on {pg} at {vp_name}: scrollWidth={metrics['sw']} > innerWidth={metrics['iw']}"
            )
            assert not metrics["bad"], f"Element overflow on {pg} at {vp_name}: {metrics['bad']}"
            assert not metrics["smallTaps"], f"Small touch targets (<36px) on {pg}: {metrics['smallTaps']}"

            body_text = page.inner_text("body")
            assert "ticari" not in body_text.lower(), f"Forbidden word 'Ticari' found on {pg}"
            assert "commercial" not in body_text.lower(), f"Forbidden word 'Commercial' found on {pg}"
            if pg in ("teknoloji.html", "ecosystem.html"):
                assert "BSL 1.1" in body_text, f"BSL 1.1 missing on {pg}"

            if viewport["width"] <= 860:
                toggle = page.locator("#menuToggleBtn")
                nav = page.locator("#portalNavLinks")
                assert toggle.is_visible(), f"Mobile menu toggle hidden on {pg}"
                toggle.click()
                assert "open" in (nav.get_attribute("class") or ""), f"Mobile menu did not open on {pg}"
                open_sw = page.evaluate("() => ({sw: document.documentElement.scrollWidth, iw: window.innerWidth})")
                assert open_sw["sw"] <= open_sw["iw"] + 1, f"Overflow with mobile menu open on {pg} at {vp_name}"
                toggle.click()

        assert not console_errors, f"Console errors at {vp_name}: {console_errors}"
        assert not page_errors, f"Page errors at {vp_name}: {page_errors}"
        assert not bad_responses, f"HTTP >=400 responses at {vp_name}: {bad_responses}"
        browser.close()


def test_index_functional_tabs_simulators_and_i18n(portal_url: str) -> None:
    with sync_playwright() as p:
        browser = p.chromium.launch(headless=True)
        context = browser.new_context(viewport={"width": 375, "height": 812})
        page = context.new_page()

        console_errors: list[str] = []
        page_errors: list[str] = []
        page.on("console", lambda msg: console_errors.append(msg.text) if msg.type == "error" else None)
        page.on("pageerror", lambda err: page_errors.append(str(err)))

        page.goto(f"{portal_url}/index.html", wait_until="networkidle")
        page.wait_for_function("() => document.getElementById('kpiThms')?.textContent.trim() === '527'")

        # Tab 1: System-2 Query & Key management
        page.locator("button:has-text('TMK Saklı Pay')").click()
        assert "saklı pay" in page.locator("#s2Query").input_value().lower()
        page.locator("#s2RunBtn").click()
        page.wait_for_function("() => (document.getElementById('s2Output')?.textContent || '').trim().length > 20")
        assert len(page.locator("#s2Trace").inner_text().strip()) > 0
        assert len(page.locator("#s2Grounding").inner_text().strip()) > 0

        page.locator("#s2GeminiKey").fill("test-dummy-key")
        page.locator("button.btn.teal").click()
        assert "saklandı" in page.locator("#s2KeyStatus").inner_text().lower() or "saved" in page.locator("#s2KeyStatus").inner_text().lower()
        page.locator("button:has-text('Temizle')").click()

        # Tab 2: 8 Simulators + mobile overflow check
        page.locator("button.tab-btn[onclick*='tabSims']").click()
        metrics = page.evaluate("() => ({sw: document.documentElement.scrollWidth, iw: window.innerWidth})")
        assert metrics["sw"] <= metrics["iw"] + 1

        page.locator("#normA").select_option("3:hgk")
        page.locator("#normB").select_option("3:kanun")
        assert "eş basamak" in page.locator("#outHierarchy").inner_text().lower()
        page.locator("#normA").select_option("1")
        page.locator("#normB").select_option("3:hgk")
        assert "norm b" in page.locator("#outHierarchy").inner_text().lower()

        page.locator("#aymDay").fill("366")
        page.locator("#aymDay").dispatch_event("input")
        assert len(page.locator("#outAYM").inner_text().strip()) > 5

        page.locator("#tckAge").fill("14")
        page.locator("#tckBase").fill("12")
        page.locator("#tckKarar").fill("6")
        page.locator("#tckKarar").dispatch_event("input")
        assert len(page.locator("#outTCK").inner_text().strip()) > 5

        page.locator("#iskMonths").fill("18")
        page.locator("#iskAge").fill("22")
        page.locator("#iskMonths").dispatch_event("input")
        assert len(page.locator("#outLabor").inner_text().strip()) > 5

        page.locator("#mirasClass").select_option("birinci")
        page.locator("#mirasEstate").fill("1200000")
        page.locator("#mirasDisp").fill("700000")
        page.locator("#mirasDisp").dispatch_event("input")
        assert len(page.locator("#outMiras").inner_text().strip()) > 5

        page.locator("#m90Exhaust").select_option("true")
        page.locator("#m90Days").fill("30")
        page.locator("#m90Exhaust").dispatch_event("change")
        assert len(page.locator("#outM90").inner_text().strip()) > 5

        page.locator("#hmkStart").fill("10")
        page.locator("#hmkTerm").fill("14")
        page.locator("#hmkRecess").uncheck()
        assert len(page.locator("#outHMK").inner_text().strip()) > 5

        page.locator("#lawTxt").fill("Madde 5 - Veri sorumlusu gerekli teknik ve idari tedbirleri almak zorundadır.")
        page.locator("#lawTxt").dispatch_event("input")
        assert len(page.locator("#outParser").inner_text().strip()) > 5

        page.locator("#tbDate").select_option("20261212")
        page.locator("#tbDays").fill("150")
        page.locator("#tbObsGrade").select_option("A")
        page.locator("#tbLisPendens").check()
        assert "derdestlik" in page.locator("#outTreatyBridge").inner_text().lower()

        page.locator("#ygLawState").select_option("normBoslugu")
        page.locator("#ygType").select_option("hgk")
        assert "boşluk dolduruldu" in page.locator("#outYargitayGap").inner_text().lower()
        page.locator("#ygType").select_option("cgk")
        page.locator("#ygAnalogy").check()
        assert "tck m.2/3" in page.locator("#outYargitayGap").inner_text().lower()

        # Tab 3: Theorem Explorer
        page.locator("button.tab-btn[onclick*='tabCatalog']").click()
        metrics = page.evaluate("() => ({sw: document.documentElement.scrollWidth, iw: window.innerWidth})")
        assert metrics["sw"] <= metrics["iw"] + 1
        assert "527 / 527" in page.locator("#thmCountLbl").inner_text()

        page.locator("#thmOrigin").select_option("original_trlaw")
        assert "452 / 527" in page.locator("#thmCountLbl").inner_text()

        page.locator("#thmOrigin").select_option("adapted_cc0")
        assert "75 / 527" in page.locator("#thmCountLbl").inner_text()

        page.locator("#thmOrigin").select_option("all")
        page.locator("#thmSearch").fill("Hierarchy")
        page.locator("#thmSearch").dispatch_event("input")
        assert page.locator("#thmTableBody tr").count() >= 1

        # Tab 4: Constitution Replay
        page.locator("button.tab-btn[onclick*='tabReplay']").click()
        metrics = page.evaluate("() => ({sw: document.documentElement.scrollWidth, iw: window.innerWidth})")
        assert metrics["sw"] <= metrics["iw"] + 1
        page.locator("#replayYear").fill("1982")
        page.locator("#replayYear").dispatch_event("input")
        assert "1982" in page.locator("#replayYearLbl").inner_text()
        grid_1982 = page.locator("#replayGrid").inner_text()
        page.locator("#replayYear").fill("2026")
        page.locator("#replayYear").dispatch_event("input")
        assert "2026" in page.locator("#replayYearLbl").inner_text()
        grid_2026 = page.locator("#replayGrid").inner_text()
        assert grid_1982 != grid_2026

        # Tab 5: Audit Evidence, Corpus Audits & Golden Vectors
        page.locator("button.tab-btn[onclick*='tabAudit']").click()
        metrics = page.evaluate("() => ({sw: document.documentElement.scrollWidth, iw: window.innerWidth})")
        assert metrics["sw"] <= metrics["iw"] + 1
        assert "387 / 387" in page.locator("#goldenSummaryLbl").inner_text()
        assert page.locator("#anchorsTableBody tr").count() == 42
        assert page.locator("#rgCorpusTableBody tr").count() >= 10
        assert page.locator("#treatyCorpusTableBody tr").count() == 6
        assert "1174 / 1174" in page.locator("#mevAtifCountLbl").inner_text()
        page.locator("#mevAtifScope").select_option("aym")
        assert page.locator("#mevAtifTableBody tr").count() == 70
        assert "70 / 70" in page.locator("#mevAtifCountLbl").inner_text()
        page.locator("#mevAtifStatus").select_option("dogru")
        assert "59 / 70" in page.locator("#mevAtifCountLbl").inner_text()
        page.locator("#mevAtifStatus").select_option("all")
        page.locator("#mevAtifScope").select_option("core_origin")
        assert "30 / 30" in page.locator("#mevAtifCountLbl").inner_text()
        page.locator("#mevAtifScope").select_option("core_target")
        assert "44 / 44" in page.locator("#mevAtifCountLbl").inner_text()

        # Lexifina CC0-1.0 Temporal & Dual-Source Cross-Audit card
        assert "9 / 9" in page.locator("#lexTemporalCountLbl").inner_text()
        assert page.locator("#lexTemporalTableBody tr").count() == 9
        page.locator("#lexTemporalScope").select_option("overlap")
        assert "9 / 9" in page.locator("#lexTemporalCountLbl").inner_text()
        assert page.locator("#lexTemporalTableBody tr").count() == 9
        page.locator("#lexTemporalScope").select_option("surviving")
        assert "28 / 28" in page.locator("#lexTemporalCountLbl").inner_text()
        assert page.locator("#lexTemporalTableBody tr").count() == 28
        page.locator("#lexTemporalScope").select_option("categories")
        page.locator("#mevAtifScope").select_option("bills_92")
        assert "92 / 92" in page.locator("#mevAtifCountLbl").inner_text()
        page.locator("#mevAtifScope").select_option("all_1174")
        page.locator("#mevAtifKind").select_option("annulled")
        assert "70 / 1174" in page.locator("#mevAtifCountLbl").inner_text()
        page.locator("#mevAtifKind").select_option("all")
        page.locator("#rgCorpusFilter").select_option("aym_collision")
        assert page.locator("#rgCorpusTableBody tr").count() >= 10
        page.locator("#rgCorpusFilter").select_option("all")

        # Tab 6: Team & BSL 1.1 Pedigree
        page.locator("button.tab-btn[onclick*='tabPedigree']").click()
        metrics = page.evaluate("() => ({sw: document.documentElement.scrollWidth, iw: window.innerWidth})")
        assert metrics["sw"] <= metrics["iw"] + 1
        ped_text = page.locator("#tabPedigree").inner_text()
        assert "BSL 1.1" in ped_text
        assert "Volkan Dağlı" in ped_text
        assert "Dr. Zerrin Dağlı" in ped_text

        # TR/EN toggle persistence across pages (open mobile menu if langBtn is collapsed)
        if not page.locator("#langBtn").is_visible():
            page.locator("#menuToggleBtn").click()
        page.locator("#langBtn").click()
        assert "Machine-Checked" in page.locator("#heroTitle").inner_text()
        page.goto(f"{portal_url}/kilavuz.html", wait_until="networkidle")
        lang_val = page.evaluate("() => localStorage.getItem('leantrlaw_lang')")
        assert lang_val == "en"
        # Toggle back to TR
        if not page.locator("#langBtn").is_visible():
            page.locator("#menuToggleBtn").click()
        page.locator("#langBtn").click()
        assert page.evaluate("() => localStorage.getItem('leantrlaw_lang')") == "tr"

        # Accordion check on kilavuz.html, teknoloji.html, halk-dili.html
        for acc_page in ["kilavuz.html", "teknoloji.html", "halk-dili.html"]:
            page.goto(f"{portal_url}/{acc_page}", wait_until="networkidle")
            first_det = page.locator("details.acc").first
            if first_det.count() > 0:
                was_open = first_det.get_attribute("open") is not None
                first_det.locator("summary").click()
                is_open = first_det.get_attribute("open") is not None
                assert is_open != was_open, f"Accordion did not toggle on {acc_page}"

        # Deep-link hash navigation check
        page.goto(f"{portal_url}/index.html#tabSims", wait_until="networkidle")
        assert "active" in (page.locator("#tabSims").get_attribute("class") or "")

        assert not console_errors, f"Console errors during functional test: {console_errors}"
        assert not page_errors, f"Page errors during functional test: {page_errors}"
        browser.close()


def test_all_subpages_interactive_links_copy_and_i18n(portal_url: str) -> None:
    with sync_playwright() as p:
        browser = p.chromium.launch(headless=True)
        context = browser.new_context(viewport={"width": 375, "height": 812})
        page = context.new_page()

        # 1) Verify every internal *.html link across all 5 pages resolves HTTP 200
        seen_links: set[str] = set()
        for pg in PAGES:
            page.goto(f"{portal_url}/{pg}", wait_until="networkidle")
            hrefs = page.evaluate("() => Array.from(document.querySelectorAll('a[href]')).map(a => a.getAttribute('href'))")
            for h in hrefs:
                if h and not h.startswith(("http://", "https://", "mailto:", "javascript:", "data:", "#")):
                    target = h.split("#")[0].strip()
                    if target and target.endswith((".html", ".json", ".css", ".js")) and target not in seen_links:
                        seen_links.add(target)
                        resp = page.request.get(f"{portal_url}/{target}")
                        assert resp.status == 200, f"Broken internal link {target} from {pg}"

        # 2) Copy buttons on kilavuz.html
        page.goto(f"{portal_url}/kilavuz.html", wait_until="networkidle")
        copy_btns = page.locator("button.copy-btn")
        assert copy_btns.count() >= 2
        copy_btns.first.click()
        page.wait_for_function(
            "() => ['Kopyalandı','Hazır','Copied','Ready'].includes(document.querySelector('button.copy-btn')?.textContent?.trim())"
        )

        # 3) TR/EN toggle on all 5 subpages + restore to TR
        for sub in ["kilavuz.html", "teknoloji.html", "halk-dili.html", "vitrin.html", "ecosystem.html"]:
            page.goto(f"{portal_url}/{sub}", wait_until="networkidle")
            h1_tr = page.locator("h1").inner_text()
            if not page.locator("#langBtn").is_visible():
                page.locator("#menuToggleBtn").click()
            page.locator("#langBtn").click()
            h1_en = page.locator("h1").inner_text()
            assert h1_en != h1_tr, f"h1 did not translate to EN on {sub}"
            if not page.locator("#langBtn").is_visible():
                page.locator("#menuToggleBtn").click()
            page.locator("#langBtn").click()
            assert page.locator("h1").inner_text() == h1_tr, f"h1 did not restore to TR on {sub}"

        # 4) Toggle every accordion on kilavuz.html and halk-dili.html
        for acc_page in ["kilavuz.html", "halk-dili.html"]:
            page.goto(f"{portal_url}/{acc_page}", wait_until="networkidle")
            cnt = page.locator("details.acc").count()
            assert cnt >= 4
            for idx in range(cnt):
                det = page.locator("details.acc").nth(idx)
                before = det.get_attribute("open") is not None
                det.locator("summary").click()
                after = det.get_attribute("open") is not None
                assert after != before, f"Accordion #{idx} failed to toggle on {acc_page}"

        browser.close()


def test_bilingual_tr_en_completeness(portal_url: str) -> None:
    import re

    tr_chars = re.compile(r"[ğĞşŞıİöÖüÜçÇ]")
    allowed_tokens = (
        "Dağlı", "Özkaya", "Yargıtay", "Güneş", "Boğaziçi", "Çukurova",
        "Anayasa", "Resmî", "Mevzuat", "YİBK", "AİHS", "İhbar", "TÜFE",
        "acikDoku", "normBoslugu", "eksikOlgu", "saglandi", "ihlal",
        "belirsiz", "catisma", "Hukum", "Madde", "Fıkra", "Bent",
        "Erdős", "Schönhage", "Łukasz", "m.", "beşinci"
    )

    with sync_playwright() as p:
        browser = p.chromium.launch(headless=True)
        context = browser.new_context(viewport={"width": 1280, "height": 900})
        page = context.new_page()

        # 1) Live TR -> EN -> TR switching on index.html
        page.goto(f"{portal_url}/index.html", wait_until="networkidle")
        page.wait_for_function("() => document.getElementById('kpiThms')?.textContent.trim() === '527'")
        assert "Özgün TR" in page.locator("#lblThms").inner_text()
        page.locator("#langBtn").click()
        assert "Original TR" in page.locator("#lblThms").inner_text()
        assert "RESULT:" in page.locator("#outHierarchy").inner_text()
        page.locator("button.tab-btn[onclick*='tabAudit']").click()
        assert "Exact Match" in page.locator("#goldenSummaryLbl").inner_text()

        # 2) Zero untranslated Turkish UI elements across all 5 pages in EN mode
        for pg in PAGES:
            page.goto(f"{portal_url}/{pg}", wait_until="networkidle")
            page.evaluate("document.querySelectorAll('details').forEach(d => d.open = true)")
            if pg == "index.html":
                page.evaluate("document.querySelectorAll('.tab-panel').forEach(t => t.classList.add('active'))")
            texts = page.evaluate("""() => {
                const out = [];
                document.querySelectorAll("h1,h2,h3,h4,p,label,summary,th,button,a,.desc,.lbl,.step-num,.out-box,.callout").forEach(el => {
                    if (el.closest("script,style")) return;
                    const t = (el.innerText || "").trim();
                    if (t) out.push(t);
                });
                return out;
            }""")
            for t in texts:
                cleaned = t
                for tok in allowed_tokens:
                    cleaned = cleaned.replace(tok, "")
                # Ignore raw Turkish statutory sample inside textarea & theorem names
                if "MADDE 18 -" in cleaned:
                    continue
                assert not tr_chars.search(cleaned), f"Untranslated Turkish text in EN mode on {pg}: {t[:100]}"

        # Restore back to TR cleanly
        page.locator("#langBtn").click()
        assert page.evaluate("() => localStorage.getItem('leantrlaw_lang')") == "tr"
        browser.close()


def test_deep_mobile_ergonomics_all_tabs_and_accordions(portal_url: str) -> None:
    """Permanent deep mobile UX test across 320px & 390px viewports, TR & EN, all 5 pages,
    all 6 tabs, expanded accordions, open mobile menu, iOS 16px inputs, and table code anti-squish."""
    mobile_vps = [
        ("xs-320", {"width": 320, "height": 568}),
        ("iphone-390", {"width": 390, "height": 844}),
    ]
    js_audit = """() => {
      const iw = window.innerWidth;
      const sw = document.documentElement.scrollWidth;
      const clipped = [];
      const smallTargets = [];
      const iosZoomInputs = [];
      document.querySelectorAll('h1,h2,h3,p,a,button,input,select,textarea,pre,.card,.kpi,.badge,.member,code,video,img,iframe,.video-shell').forEach(el => {
        const r = el.getBoundingClientRect();
        if (r.width === 0 || r.height === 0) return;
        const st = getComputedStyle(el);
        if (st.visibility === 'hidden' || st.display === 'none') return;
        if (el.closest('.table-wrap')) return;
        if (r.right > iw + 2) {
          clipped.push(`${el.tagName}#${el.id}.${String(el.className).slice(0,20)} right=${Math.round(r.right)}>${iw}`);
        }
        if (['BUTTON', 'INPUT', 'SELECT', 'TEXTAREA'].includes(el.tagName)) {
          const tp = (el.getAttribute('type') || '').toLowerCase();
          if (tp !== 'checkbox' && tp !== 'range') {
            if (r.height < 34) {
              smallTargets.push(`${el.tagName}#${el.id} h=${Math.round(r.height)}`);
            }
            if (el.tagName !== 'BUTTON' && parseFloat(st.fontSize) < 15.5) {
              iosZoomInputs.push(`${el.tagName}#${el.id} fs=${st.fontSize}`);
            }
          }
        }
      });
      const wrappedTableCodes = [];
      document.querySelectorAll('.table-wrap td code').forEach(el => {
        const r = el.getBoundingClientRect();
        if (r.width === 0 || r.height === 0) return;
        const st = getComputedStyle(el);
        if (st.whiteSpace !== 'nowrap') {
          wrappedTableCodes.push((el.innerText || '').slice(0, 24));
        }
      });
      return {iw, sw, clipped: clipped.slice(0, 5), smallTargets: smallTargets.slice(0, 5), iosZoomInputs: iosZoomInputs.slice(0, 5), wrappedTableCodes: wrappedTableCodes.slice(0, 5)};
    }"""

    with sync_playwright() as p:
        browser = p.chromium.launch(headless=True)
        for vp_name, vp in mobile_vps:
            ctx = browser.new_context(viewport=vp, is_mobile=True, has_touch=True)
            page = ctx.new_page()
            page_errors = []
            http_errors = []
            page.on("pageerror", lambda e: page_errors.append(str(e)))
            page.on("response", lambda r: http_errors.append(f"{r.status} {r.url}") if r.status >= 400 else None)

            for lang in ["tr", "en"]:
                for pg in PAGES:
                    page.goto(f"{portal_url}/{pg}", wait_until="networkidle")
                    if page.evaluate("() => document.documentElement.lang") != lang:
                        if not page.locator("#langBtn").is_visible():
                            page.locator("#menuToggleBtn").click()
                        page.locator("#langBtn").click()
                        if page.locator("#portalNavLinks.open").count() > 0:
                            page.locator("#menuToggleBtn").click()
                    page.evaluate("() => document.querySelectorAll('details').forEach(d => d.open = true)")

                    def check_now(label: str) -> None:
                        res = page.evaluate(js_audit)
                        assert res["sw"] <= res["iw"] + 1, f"[{vp_name} {lang} {label}] overflow {res['sw']}>{res['iw']}"
                        assert res["clipped"] == [], f"[{vp_name} {lang} {label}] clipped: {res['clipped']}"
                        assert res["smallTargets"] == [], f"[{vp_name} {lang} {label}] small tap: {res['smallTargets']}"
                        assert res["iosZoomInputs"] == [], f"[{vp_name} {lang} {label}] iOS zoom risk: {res['iosZoomInputs']}"
                        assert res["wrappedTableCodes"] == [], f"[{vp_name} {lang} {label}] wrapped table code: {res['wrappedTableCodes']}"

                    check_now(pg)
                    if pg == "index.html":
                        for tab_id in ["tabSystem2", "tabSims", "tabCatalog", "tabReplay", "tabAudit", "tabPedigree"]:
                            page.evaluate(f"() => window.switchTab('{tab_id}', null)")
                            check_now(f"{pg}#{tab_id}")

                    # Open & check mobile hamburger drawer
                    page.locator("#menuToggleBtn").click()
                    check_now(f"{pg}[menu-open]")
                    page.locator("#menuToggleBtn").click()

            assert page_errors == [], f"JS errors on {vp_name}: {page_errors}"
            assert http_errors == [], f"HTTP >=400 errors on {vp_name}: {http_errors}"
            ctx.close()
        browser.close()


def test_ux_cross_page_audit_guide_and_all_10_simulators(portal_url: str) -> None:
    """Verify full lawyer UX journey: #tabAudit -> kilavuz.html#tabAuditRehberi + all 10 live simulators."""
    with sync_playwright() as p:
        browser = p.chromium.launch(headless=True)
        ctx = browser.new_context(viewport={"width": 1280, "height": 900})
        page = ctx.new_page()
        page.goto(f"{portal_url}/index.html#tabAudit", wait_until="networkidle")
        page.wait_for_function("() => document.getElementById('tabAudit')?.classList.contains('active')")

        # Search Avukatlik Kanunu 1136 directly across all 1,174 findings
        page.locator("#mevAtifSearch").fill("1136")
        page.locator("#mevAtifSearch").dispatch_event("input")
        assert page.locator("#mevAtifTableBody tr").count() >= 2
        assert "1136" in page.locator("#mevAtifTableBody").inner_text()

        # Click deep-link to detailed #tabAudit column glossary in kilavuz.html
        guide_link = page.locator("#tabAudit a[href='kilavuz.html#tabAuditRehberi']")
        assert guide_link.is_visible()
        guide_link.click()
        page.wait_for_load_state("networkidle")
        assert "kilavuz.html#tabAuditRehberi" in page.url
        assert page.locator("#tabAuditRehberi").is_visible()
        glossary = page.locator("#tabAuditRehberi details.acc").first
        glossary.locator("summary").click()
        assert "ref_to_repealed" in glossary.inner_text()

        # Verify all 12 live simulators render non-empty deterministic outputs on index.html#tabSims
        page.goto(f"{portal_url}/index.html#tabSims", wait_until="networkidle")
        sim_outputs = [
            "#outHierarchy", "#outAYM", "#outTCK", "#outLabor", "#outMiras",
            "#outM90", "#outHMK", "#outParser", "#outTreatyBridge", "#outYargitayGap",
            "#outDeniz", "#outOpenTextureBits",
        ]
        for sel in sim_outputs:
            txt = page.locator(sel).inner_text().strip()
            assert len(txt) >= 12, f"Simulator output {sel} was unexpectedly empty: {txt!r}"

        # Verify Simulator 11 (TTK Maritime) & Simulator 12 (OpenTexture 5-bit OR) live interactions
        page.locator("#denizFlag").select_option("foreign_domestic")
        assert "nc28" in page.locator("#outDeniz").inner_text().lower()
        page.locator("#otBatchA").select_option("saglandi")
        page.locator("#otBatchB").select_option("ihlal")
        assert ".catisma" in page.locator("#outOpenTextureBits").inner_text()
        assert "0b11000" in page.locator("#outOpenTextureBits").inner_text()

        # Verify vitrin.html 1080p 53-TET video player & interactive chapter seek buttons
        page.goto(f"{portal_url}/vitrin.html", wait_until="networkidle")
        assert page.locator("#v050Player source[src='assets/lean_tr_law_v050_showcase.mp4']").count() == 1
        chap_btns = page.locator(".chapter-btn")
        assert chap_btns.count() == 5
        chap_btns.nth(2).click()
        assert "active" in (chap_btns.nth(2).get_attribute("class") or "")

        ctx.close()
        browser.close()

