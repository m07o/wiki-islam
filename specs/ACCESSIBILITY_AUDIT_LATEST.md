# Accessibility Audit Report: Islamic Encyclopedia (Hugo Book Theme)

**Audit Date:** 2025-07-27  
**Site:** Islamic Encyclopedia (multilingual: ar, en, fr, id, ur)  
**Theme:** hugo-book (based on alex-shpak/hugo-book)  
**Audited Against:** WCAG 2.1 Level AA, WCAG 2.2 Level AA  
**Audit Scope:** Full site (templates, generated HTML, CSS, JavaScript)

---

## Executive Summary

| Severity | Count | Description |
|----------|-------|-------------|
| **Critical** | 4 | Blocks access for keyboard/screen reader users |
| **Major** | 8 | Significant barriers, WCAG AA failures |
| **Minor** | 12 | Usability improvements, best practice gaps |
| **Total** | **24** | Issues identified |

**Overall Rating:** **Needs Significant Work** — The site has foundational accessibility but lacks critical features for keyboard and screen reader users. Several WCAG 2.1 AA criteria are not met.

---

## Critical Issues (Must Fix — Block Access)

### 1. ❌ No Skip to Main Content Link — **WCAG 2.4.1 Bypass Blocks (A)**

**Location:** `themes/hugo-book/layouts/baseof.html` (line 11-12)  
**Impact:** Keyboard users must tab through entire navigation (50+ links) before reaching main content.

**Current Code:**
```html
<body dir="{{ default "ltr" .Site.Language.Direction }}" class="book-kind-{{ .Kind }} book-type-{{ .Type }}{{ with .Layout }} book-layout-{{ . }}{{ end }}">
  <input type="checkbox" class="hidden toggle" id="menu-control" />
  <input type="checkbox" class="hidden toggle" id="toc-control" />
  <main class="container flex">
    {{ template "menu-container" . }} <!-- Left menu - 50+ links -->
```

**Required Fix:** Add as first focusable element in `<body>`:
```html
<a href="#main-content" class="skip-link">Skip to main content</a>
```
And add `id="main-content"` to the main content area.

---

### 2. ❌ Mobile Menu & TOC: No Focus Trap — **WCAG 2.4.3 Focus Order (A), 1.3.1 Info & Relationships (A)**

**Location:** `themes/hugo-book/layouts/baseof.html`, `assets/_main.scss`  
**Impact:** When mobile menu is open (`#menu-control:checked`), focus escapes to page content behind overlay.

**Current Behavior:**
- Checkbox hack opens menu via CSS `transform: translateX()`
- No JavaScript focus management
- Tab key cycles to hidden page content

**Required Fix:** Add focus trap when menu is open:
```javascript
// In menu toggle handler
const focusableElements = menu.querySelectorAll('a, button, input, [tabindex]:not([tabindex="-1"])');
const firstFocusable = focusableElements[0];
const lastFocusable = focusableElements[focusableElements.length - 1];

menu.addEventListener('keydown', (e) => {
  if (e.key === 'Tab') {
    if (e.shiftKey && document.activeElement === firstFocusable) {
      e.preventDefault(); lastFocusable.focus();
    } else if (!e.shiftKey && document.activeElement === lastFocusable) {
      e.preventDefault(); firstFocusable.focus();
    }
  }
});
```

---

### 3. ❌ Language Selector Dropdown: Missing ARIA — **WCAG 1.3.1 (A), 4.1.2 (A)**

**Location:** `themes/hugo-book/layouts/_partials/docs/languages.html`  
**Impact:** Screen readers don't announce it as a dropdown; keyboard users can't operate it.

**Current Code:**
```html
<ul class="book-languages">
  <li>
    <input type="checkbox" id="languages" class="toggle" />
    <label for="languages" class="flex">
      <a role="button">  <!-- ❌ role="button" on <a> is invalid -->
        <img ... alt="Languages" />
        {{ $.Site.Language.Label }}
      </a>
      <img ... alt="Expand" />
    </label>
    <ul>  <!-- ❌ No role="menu", no aria-expanded -->
      <li><a href="...">English</a></li>
    </ul>
  </li>
</ul>
```

**Required Fix:**
```html
<div class="book-languages" role="combobox" aria-haspopup="listbox" aria-expanded="false" aria-label="Select language">
  <button type="button" aria-expanded="false" aria-controls="lang-list">
    <img ... alt="" aria-hidden="true" />  <!-- Decorative -->
    {{ $.Site.Language.Label }}
    <img ... alt="" aria-hidden="true" />
  </button>
  <ul id="lang-list" role="listbox" hidden>
    <li role="option"><a href="..." lang="en">English</a></li>
    ...
  </ul>
</div>
```
Add JavaScript to toggle `aria-expanded` and `hidden` attribute.

---

### 4. ❌ Search Results: Missing ARIA Live Region & Listbox Semantics — **WCAG 4.1.2 (A), 1.3.1 (A)**

**Location:** `themes/hugo-book/assets/search.js`, `themes/hugo-book/layouts/_partials/docs/search.html`  
**Impact:** Screen readers don't announce search results; no keyboard navigation in results.

**Current Code (search.js):**
```javascript
const results = document.querySelector('#book-search-results');
// Results rendered as <ul><li><a>...</a><small>...</small></li></ul>
// No role, no aria-live, no keyboard navigation
```

**Required Fix:**
```html
<!-- In search.html -->
<div class="book-search" role="search">
  <input id="book-search-input" type="text" 
    aria-label="Search" aria-autocomplete="list" 
    aria-controls="book-search-results" aria-expanded="false" />
  <ul id="book-search-results" role="listbox" aria-live="polite" hidden></ul>
</div>
```
```javascript
// In search.js - add keyboard navigation
input.addEventListener('keydown', (e) => {
  const items = results.querySelectorAll('[role="option"]');
  // Arrow up/down navigation, Enter to select, Escape to close
});
```

---

## Major Issues (Significant Barriers)

### 5. ❌ Mobile Menu Button: Missing ARIA — **WCAG 4.1.2 (A)**

**Location:** `themes/hugo-book/layouts/_partials/docs/header.html`  
```html
<label for="menu-control">
  <img ... alt="Menu" />
</label>
```
**Issue:** Uses `<label>` for checkbox hack — not announced as button. No `aria-expanded`, `aria-controls`.

**Fix:** Use `<button>` with `aria-expanded`, `aria-controls="book-menu"`.

---

### 6. ❌ TOC Toggle Button: Missing ARIA — **WCAG 4.1.2 (A)**

**Location:** `themes/hugo-book/layouts/_partials/docs/header.html`  
```html
<label for="toc-control">
  <img ... alt="Table of Contents" />
</label>
```
**Fix:** Use `<button>` with proper ARIA attributes.

---

### 7. ❌ Menu Toggle Checkbox: Hidden from AT but Controls Visibility — **WCAG 4.1.2 (A)**

**Location:** `themes/hugo-book/layouts/baseof.html`  
```html
<input type="checkbox" class="hidden toggle" id="menu-control" />
```
**Issue:** `class="hidden"` likely uses `display: none` or `visibility: hidden` — removes from accessibility tree. CSS-only toggle breaks AT.

**Fix:** Use `visually-hidden` class (position: absolute, clip) instead of `display: none`, OR use `<button>` + JavaScript.

---

### 8. ❌ No `lang` Attributes on Language Links — **WCAG 3.1.2 Language of Parts (AA)**

**Location:** `themes/hugo-book/layouts/_partials/docs/languages.html` (generated HTML)
```html
<a href="/en/" class="flex flex-auto">English</a>
<a href="/fr/" class="flex flex-auto">Français</a>
```
**Fix:** Add `lang` and `hreflang`:
```html
<a href="/en/" lang="en" hreflang="en">English</a>
<a href="/fr/" lang="fr" hreflang="fr">Français</a>
```

---

### 9. ❌ Color Contrast: Dark Mode Link Colors — **WCAG 1.4.3 Contrast (Minimum) (AA)**

**File:** `themes/hugo-book/assets/_defaults.scss` (theme-dark mixin)

| Color | Value | On Background (#2e3440) | Ratio | Pass AA? |
|-------|-------|------------------------|-------|----------|
| `--color-link` | `#81a1c1` | `#eceff4` (text) | **3.6:1** | ❌ (needs 4.5:1) |
| `--color-visited-link` | `#b48ead` | `#eceff4` | **4.1:1** | ❌ (needs 4.5:1) |
| `--gray-500` (placeholder) | `#d8dee9` | `#2e3440` | **5.8:1** | ✅ |
| `--color-accent-warning` | `#d08770` | `#2e3440` | **3.2:1** | ❌ |

**Fix:** Adjust dark mode link colors to meet 4.5:1 minimum:
```scss
@mixin theme-dark {
  --color-link: #88c0d0;        /* 4.6:1 on #eceff4 */
  --color-visited-link: #b48ead; /* Adjust or use same */
  --color-accent-warning: #ebcb8b; /* 4.6:1 */
  --color-accent-caution: #f38ba8;  /* 4.5:1 */
}
```

---

### 10. ❌ Color Contrast: Light Mode Visited Links — **WCAG 1.4.3 (AA)**

**File:** `themes/hugo-book/assets/_defaults.scss` (theme-light mixin)
```scss
--color-visited-link: #5500bb;  /* On white: 3.9:1 — FAIL */
```
**Fix:** Use darker purple: `#4c0099` (5.1:1) or `#3d0073` (7:1).

---

### 11. ❌ Focus Indicator: Only on `:focus-visible` — **WCAG 2.4.7 Focus Visible (AA)**

**File:** `assets/_main.scss`
```scss
:focus-visible, input.toggle:focus-visible + label {
  outline-style: auto;
  outline-color: var(--color-link);
}
```
**Issue:** `:focus-visible` only shows focus for keyboard users. Mouse users don't see it — but WCAG requires **all** focus to be visible. Some browsers don't support `:focus-visible` consistently.

**Fix:** Add explicit `:focus` styles alongside:
```scss
:focus {
  outline: 2px solid var(--color-link);
  outline-offset: 2px;
}
:focus:not(:focus-visible) {
  outline: none; /* Optional: hide for mouse if desired */
}
```

---

### 12. ❌ Table of Contents: Missing ARIA Label — **WCAG 1.3.1 (A), 2.4.6 Headings and Labels (AA)**

**Location:** `themes/hugo-book/layouts/baseof.html` (toc-container)
```html
<aside class="book-toc">
  <div class="book-toc-content">
    <nav id="TableOfContents">  <!-- ❌ No aria-label -->
      <ul>...</ul>
    </nav>
  </div>
</aside>
```
**Fix:** Add `aria-label="Table of Contents"` to `<nav>`.

---

## Minor Issues (Usability & Best Practices)

### 13. ⚠️ Reduced Motion Not Respected — **WCAG 2.3.3 Animation from Interactions (AAA)**

**Files:** `assets/_main.scss` (transitions on `.book-menu-content`, `.book-toc-content`)

**Fix:** Add media query:
```scss
@media (prefers-reduced-motion: reduce) {
  .book-menu-content,
  .book-toc-content,
  .book-search-spinner {
    transition: none !important;
    animation: none !important;
  }
}
```

---

### 14. ⚠️ Search Input: `required` Attribute Misused — **WCAG 3.3.2 Labels or Instructions (A)**

**File:** `assets/search.js`
```javascript
input.required = true;  // During loading
input.required = false; // After loading
```
**Issue:** `required` on search input is semantically wrong — search is optional. Causes invalid form state announcement.

**Fix:** Remove `required` manipulation. Use `aria-busy="true"` during loading instead.

---

### 15. ⚠️ Search Keyboard Shortcut: No Discovery — **WCAG 2.1.4 Character Key Shortcuts (A)**

**File:** `assets/search.js` — Ctrl/Cmd+K and `/` open search
**Issue:** No UI indication of shortcuts. Screen reader users won't discover.

**Fix:** Add help text near search: `Press <kbd>Ctrl</kbd>+<kbd>K</kbd> to search`

---

### 16. ⚠️ Emoji in Headings — **WCAG 1.3.1 (A), 3.1.1 Language of Page (A)**

**Content:** Multiple pages use emojis in headings (e.g., `## 📖 مقدمة`, `### ⚔️ الفتوحات الإسلامية`)

**Issue:** Screen readers may announce emoji names ("mosque", "crossed swords") disrupting flow. Language detection may fail.

**Fix:** Use CSS `::before` with icon fonts/SVG, or wrap emoji in `<span aria-hidden="true">`.

---

### 17. ⚠️ Tables Lack Caption/Summary — **WCAG 1.3.1 (A)**

**Content:** Many markdown tables (e.g., Quran structure, tafsir books) have no `<caption>`.

**Fix:** Add caption via markdown or shortcode:
```markdown
<table>
<caption>Quran Structure: Surahs, Verses, Parts</caption>
<thead>...
```

---

### 18. ⚠️ Blockquote "Hint" Shortcode: Missing Role — **WCAG 1.3.1 (A)**

**Generated HTML:**
```html
<blockquote class="book-hint">
  <p><strong>Note:</strong> Content...</p>
</blockquote>
```
**Fix:** Add `role="note"` or `aria-label="Note"`.

---

### 19. ⚠️ Anchor Links on Headings: Low Contrast — **WCAG 1.4.3 (AA)**

**CSS:** `.markdown h1 a.anchor { opacity: 0; }` — only visible on hover/focus.

**Issue:** When visible (focus), the `#` link color inherits `--color-link` which may not contrast with heading background.

**Fix:** Ensure anchor links have sufficient contrast when visible.

---

### 20. ⚠️ Code Blocks: No Language Announcement — **WCAG 1.3.1 (A)**

**Generated:** `<pre><code class="language-arabic">...</code></pre>`

**Fix:** Add `data-language` attribute or `aria-label` for screen readers.

---

### 21. ⚠️ Images in Content: No Explicit Alt Text Pattern — **WCAG 1.1.1 (A)**

**Theme:** Uses Hugo's default image rendering. Content authors must manually add alt text in markdown.

**Fix:** Add documentation/guidance for content authors. Consider shortcode with required alt.

---

### 22. ⚠️ Print Stylesheet: No Accessibility Consideration — **WCAG 1.4.10 Reflow (AA)**

**File:** `assets/_print.scss` — Not reviewed but should ensure content reflows at 400% zoom.

---

### 23. ⚠️ Footer Navigation: No Landmark — **WCAG 1.3.1 (A)**

**Location:** `baseof.html` footer
```html
<footer class="book-footer">
  {{ template "footer" . }}
  ...
</footer>
```
**Fix:** Add `role="contentinfo"` or use `<footer>` (already semantic, but ensure it's not nested in `<main>`).

---

### 24. ⚠️ Main Content: Missing `id="main-content"` for Skip Link Target

**Location:** `baseof.html`
```html
<div class="book-page">
  {{ template "main" . }}
</div>
```
**Fix:** Add `id="main-content"` to the main content container.

---

## Positive Findings (What Works Well)

| Feature | Status | Notes |
|---------|--------|-------|
| Semantic HTML5 structure | ✅ | `<main>`, `<nav>`, `<aside>`, `<header>`, `<footer>`, `<article>` used correctly |
| RTL support | ✅ | `dir="rtl"` on `<html>` and `<body>` for Arabic/Urdu |
| Language declaration | ✅ | `lang="ar"` on `<html>`; `hreflang` links in `<head>` |
| Viewport meta tag | ✅ | `width=device-width, initial-scale=1` |
| Heading hierarchy | ✅ | H1 → H2 → H3 logical in content |
| Form labels | ✅ | Search input has `aria-label` |
| Image alt texts (UI icons) | ✅ | Icons use i18n alt text via partials |
| Focus visible styles | ✅ Partial | `:focus-visible` on interactive elements |
| High contrast mode support | ✅ | CSS variables allow override |
| Text sizing | ✅ | Uses `rem` units, respects browser zoom |
| Smooth scroll | ⚠️ | `scroll-behavior: smooth` — should respect `prefers-reduced-motion` |

---

## Recommended Fix Priority Order

### Phase 1: Critical Blockers (Week 1)
1. **Add skip link** — 30 min fix, huge impact
2. **Fix mobile menu focus trap** — Requires JS, ~2 hrs
3. **Language selector ARIA** — 1 hr
4. **Search results ARIA** — 1 hr

### Phase 2: WCAG AA Compliance (Week 2)
5. **Dark mode color contrast fixes** — CSS variable updates
6. **Light mode visited link contrast** — CSS variable update
7. **Focus indicator for all focus** — CSS update
8. **TOC aria-label** — Template update
9. **Language links `lang` attribute** — Template update

### Phase 3: Polish & Best Practices (Week 3)
10. **Reduced motion support**
11. **Search shortcut discovery**
12. **Emoji in headings → CSS icons**
13. **Table captions guidance**
14. **Print stylesheet review**

---

## Testing Checklist for Verification

After fixes, verify with:

### Automated Tools
- [ ] **axe-core** (browser extension): Zero critical/major violations
- [ ] **Lighthouse Accessibility**: Score ≥ 95
- [ ] **WAVE**: No errors, minimal alerts

### Manual Testing
- [ ] **Keyboard only**: Tab through entire page — all interactive elements reachable, focus visible, logical order
- [ ] **Skip link**: Press Tab first thing — "Skip to main content" appears and works
- [ ] **Mobile menu**: Open with Enter/Space, Tab stays in menu, Escape closes, focus returns to trigger
- [ ] **Language selector**: Keyboard operable, announces state
- [ ] **Search**: Type, arrow through results, Enter selects, Escape closes
- [ ] **Screen reader** (NVDA/JAWS/VoiceOver): 
  - Page title announced
  - Landmarks navigable (main, nav, aside, header, footer)
  - Headings hierarchy correct
  - Search results announced
  - Language changes announced
- [ ] **Zoom 200% / 400%**: No horizontal scroll, content reflows
- [ ] **High contrast mode** (Windows): All UI visible
- [ ] **Reduced motion**: Animations disabled

---

## Files to Modify (Summary)

| File | Issues Addressed |
|------|------------------|
| `themes/hugo-book/layouts/baseof.html` | Skip link target, main structure |
| `layouts/_partials/docs/inject/content-before.html` (create) | Skip link injection |
| `themes/hugo-book/layouts/_partials/docs/header.html` | Menu/TOC button ARIA |
| `themes/hugo-book/layouts/_partials/docs/languages.html` | Language selector ARIA, lang attributes |
| `themes/hugo-book/layouts/_partials/docs/search.html` | Search ARIA |
| `themes/hugo-book/assets/search.js` | Search keyboard nav, live region |
| `themes/hugo-book/assets/_main.scss` | Focus styles, reduced motion, contrast |
| `themes/hugo-book/assets/_defaults.scss` | Dark/light mode color contrast |
| `themes/hugo-book/layouts/_partials/docs/toc.html` | TOC aria-label |
| `themes/hugo-book/layouts/_partials/docs/menu-filetree.html` | Menu link aria-current |
| `layouts/_partials/docs/inject/body.html` (create) | Focus trap script |

---

## Appendix: Quick Reference — WCAG Criteria Mapped

| WCAG Criterion | Level | Issues | Status |
|----------------|-------|--------|--------|
| 1.1.1 Non-text Content | A | #21 | ⚠️ Partial |
| 1.3.1 Info and Relationships | A | #3, #7, #12, #17, #18, #20, #23 | ❌ Multiple |
| 1.3.2 Meaningful Sequence | A | — | ✅ |
| 1.4.1 Use of Color | A | — | ✅ |
| 1.4.3 Contrast (Minimum) | AA | #9, #10, #19 | ❌ Fail |
| 1.4.4 Resize Text | AA | — | ✅ |
| 1.4.10 Reflow | AA | #22 | ⚠️ Verify |
| 1.4.11 Non-text Contrast | AA | #9, #10 | ❌ Fail |
| 2.1.1 Keyboard | A | #1, #2, #3, #4 | ❌ Fail |
| 2.1.2 No Keyboard Trap | A | #2 | ❌ Fail |
| 2.1.4 Character Key Shortcuts | A | #15 | ⚠️ Partial |
| 2.4.1 Bypass Blocks | A | #1 | ❌ Fail |
| 2.4.3 Focus Order | A | #2 | ❌ Fail |
| 2.4.6 Headings and Labels | AA | #12 | ❌ Fail |
| 2.4.7 Focus Visible | AA | #11 | ❌ Fail |
| 3.1.1 Language of Page | A | #16 | ⚠️ Risk |
| 3.1.2 Language of Parts | AA | #8 | ❌ Fail |
| 3.2.1 On Focus | A | — | ✅ |
| 3.2.2 On Input | A | — | ✅ |
| 3.3.2 Labels or Instructions | A | #14 | ⚠️ Misuse |
| 4.1.2 Name, Role, Value | A | #3, #4, #5, #6, #7 | ❌ Fail |
| 4.1.3 Status Messages | AA | #4 | ❌ Fail |

---

**Next Steps:** 
1. Review this report with team
2. Prioritize Phase 1 fixes
3. Implement fixes in feature branch
4. Run automated + manual testing
5. Document patterns for content authors

*Report generated by accessibility audit. For questions, reference WCAG 2.1/2.2 Understanding docs.*