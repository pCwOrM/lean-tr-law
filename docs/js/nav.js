/**
 * nav.js — Shared Responsive Mobile Drawer & Site-Wide TR/EN Language Switcher
 * Copyright 2026 ITouch Systems (Cukurova University Technopark) — Apache-2.0
 */
(function (global) {
  "use strict";

  function getLang() {
    return localStorage.getItem("leantrlaw_lang") || "tr";
  }

  function applyLang(lang) {
    const isTr = lang === "tr";
    document.documentElement.lang = lang;

    const titleAttr = isTr ? document.body.getAttribute("data-title-tr") : document.body.getAttribute("data-title-en");
    if (titleAttr) document.title = titleAttr;

    document.querySelectorAll("[data-tr][data-en]").forEach(el => {
      const val = isTr ? el.getAttribute("data-tr") : el.getAttribute("data-en");
      if (el.hasAttribute("data-html")) {
        el.innerHTML = val;
      } else {
        el.textContent = val;
      }
    });

    document.querySelectorAll("[data-placeholder-tr][data-placeholder-en]").forEach(el => {
      el.placeholder = isTr ? el.getAttribute("data-placeholder-tr") : el.getAttribute("data-placeholder-en");
    });

    document.querySelectorAll("button.copy-btn").forEach(btn => {
      btn.textContent = isTr ? "Kopyala" : "Copy";
    });

    const langBtn = document.getElementById("langBtn");
    if (langBtn) langBtn.textContent = isTr ? "EN" : "TR";

    if (typeof global.onPortalLangChange === "function") {
      global.onPortalLangChange(lang);
    }
  }

  global.toggleLang = function () {
    const next = getLang() === "tr" ? "en" : "tr";
    localStorage.setItem("leantrlaw_lang", next);
    applyLang(next);
  };

  global.toggleMobileMenu = function () {
    const nav = document.getElementById("portalNavLinks");
    const btn = document.getElementById("menuToggleBtn");
    if (!nav) return;
    const isOpen = nav.classList.toggle("open");
    if (btn) btn.setAttribute("aria-expanded", isOpen ? "true" : "false");
  };

  document.addEventListener("DOMContentLoaded", function () {
    applyLang(getLang());

    const nav = document.getElementById("portalNavLinks");
    if (nav) {
      nav.querySelectorAll("a").forEach(a => {
        a.addEventListener("click", () => {
          nav.classList.remove("open");
        });
      });
    }

    document.querySelectorAll("pre.code-block").forEach(pre => {
      if (pre.parentElement && pre.parentElement.classList.contains("copy-wrap")) return;
      const wrap = document.createElement("div");
      wrap.className = "copy-wrap";
      pre.parentNode.insertBefore(wrap, pre);
      wrap.appendChild(pre);

      const btn = document.createElement("button");
      btn.type = "button";
      btn.className = "copy-btn";
      btn.textContent = getLang() === "tr" ? "Kopyala" : "Copy";
      btn.addEventListener("click", async () => {
        try {
          await navigator.clipboard.writeText(pre.textContent || "");
          btn.textContent = getLang() === "tr" ? "Kopyalandı" : "Copied";
        } catch (_) {
          btn.textContent = getLang() === "tr" ? "Hazır" : "Ready";
        }
        setTimeout(() => {
          btn.textContent = getLang() === "tr" ? "Kopyala" : "Copy";
        }, 1600);
      });
      wrap.appendChild(btn);
    });
  });
})(window);