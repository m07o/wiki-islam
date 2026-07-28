# Performance Audit Report - Islamic Encyclopedia Hugo Site

**Date**: 2025-07-27  
**Hugo Version**: 0.164.0  
**Theme**: hugo-book  
**Languages**: 5 (ar, en, fr, id, ur)  
**Content Pages**: ~101 total (26 content files × ~5 languages)  
**Build Time**: 1.23s (with --gc --minify)

---

## Executive Summary

| Metric | Value | Status |
|--------|-------|--------|
| **Build Time** | 1.23s | ✅ Excellent |
| **Total Output Size** | 5.4 MB | ⚠️ High (mostly unused assets) |
| **Main CSS (gzipped)** | ~5 KB | ✅ Excellent |
| **Search JS (gzipped)** | ~0.5 KB | ✅ Excellent |
| **Search Index (ar)** | 36 KB | ✅ Good |
| **Mermaid.js** | 3.1 MB | ❌ **Critical - Unused** |
| **KaTeX** | ~270 KB JS + 150 KB fonts | ⚠️ Likely Unused |
| **Asciinema** | 177 KB | ⚠️ Likely Unused |

---

## Critical Findings

### 🔴 CRITICAL: Unused Theme Static Assets Copied to Public (4.8 MB wasted)

| Asset | Size | Usage | Impact |
|-------|------|-------|--------|
| `mermaid.min.js` | **3.1 MB** | Not used in content | Copied from theme's static folder |
| `katex/` folder | **1.5 MB** | Not used in content | Copied from theme's static folder |
| `asciinema/` folder | **197 KB** | Not used in content | Copied from theme's static folder |

**Total wasted**: ~4.8 MB in public folder (89% of total 5.4 MB)

These files are in the theme's `static/` directory and Hugo copies ALL static files to `public/`. They are NOT loaded on any page because:
- No content uses mermaid code blocks (```mermaid)
- No content uses katex code blocks (```katex or ```math)
- No content uses asciinema shortcodes

The theme only injects these assets when the corresponding markdown/shortcode is detected (lazy loading via `.Page.Store`).

**Solution**: Use Hugo's `ignoreFiles` config to exclude from build output.

```toml
# In hugo.toml
ignoreFiles = ["mermaid.min.js", "katex/**", "asciinema/**"]
```

---

## Template Performance (from --templateMetrics)

| Template | Total Time | Avg Time | Count | Status |
|----------|-----------|----------|-------|--------|
| `list.html` | 481 ms | 32 ms | 15 | ⚠️ High |
| `html-head.html` | 371 ms | 11 ms | 34 | ✅ OK |
| `header.html` | 346 ms | 12 ms | 29 | ✅ OK |
| `icon.html` | 345 ms | 3 ms | 116 | ✅ OK |
| `resource-precache.html` | 293 ms | 4 ms | 73 | ✅ OK |
| `single.html` | 184 ms | 20 ms | 9 | ✅ OK |
| `menu.html` | 163 ms | 6 ms | 29 | ✅ OK |

**Analysis**: Template performance is generally good. The `list.html` template takes the most cumulative time (481ms) but only 15 executions. No template exceeds 100ms average.

---

## Asset Analysis

### CSS
- **Main CSS**: `book.min.[hash].css` = 17.8 KB (minified, fingerprinted)
- **Gzipped estimate**: ~5 KB
- **Status**: ✅ Excellent - properly minified and fingerprinted

### JavaScript
- **Search JS (per language)**: ~1.4 KB each (minified, ES module)
- **Fuse.js (search index)**: 24 KB (fingerprinted, loaded as ES module)
- **Service Worker**: 2.3 KB (if enabled)
- **Status**: ✅ Excellent - minimal, modular, fingerprinted

### Search Indexes (per language)
| Language | Size |
|----------|------|
| Arabic (ar) | 36 KB |
| English (en) | 6 KB |
| French (fr) | 3 KB |
| Indonesian (id) | 2 KB |
| Urdu (ur) | 0.4 KB |

**Total Search Indexes**: ~48 KB  
**Status**: ✅ Good - properly minified and fingerprinted

---

## HTML Page Sizes (gzipped estimates)

| Page | Raw Size | Est. Gzipped | Status |
|------|----------|--------------|--------|
| Home (ar) | 13.4 KB | ~4 KB | ✅ |
| Early Islam (ar) | 25 KB | ~7 KB | ✅ |
| Quran index | 28 KB | ~8 KB | ✅ |
| Rashidun Caliphs | 21 KB | ~6 KB | ✅ |
| Content pages | 10-25 KB | ~3-7 KB | ✅ |

**Status**: ✅ Excellent - HTML is minified and compresses well

---

## Build Performance

```
Hugo Build (with --gc --minify):
- Total: 1.23s
- Pages: 101 across 5 languages
- Static files: 72 × 5 = 360 files copied
```

**Status**: ✅ Excellent build performance

---

## Recommendations (Priority Order)

### 1. **CRITICAL: Exclude Unused Theme Static Assets (4.8 MB savings)**
```toml
# In hugo.toml
ignoreFiles = ["mermaid.min.js", "katex/**", "asciinema/**"]
```
This prevents Hugo from copying these unused theme static files to `public/`.

### 2. **MEDIUM: Enable Service Worker for offline support**
```toml
[params]
  BookServiceWorker = true
```
Currently disabled. Would improve repeat visit performance.

### 3. **MEDIUM: Optimize Search Index Loading**
Current: Search JS loads on every page (deferred module)  
Optimization: Only load search JS on pages with search input, or use `<link rel="modulepreload">` for critical search assets.

### 4. **LOW: Add Resource Hints for Critical Assets**
Add to `html-head.html` partial:
```html
<link rel="preload" as="style" href="/book.min.css">
<link rel="modulepreload" href="/ar.search.min.js">
```

### 5. **LOW: Compress SVG Assets**
The logo.svg (1.5 KB) and favicon.svg (518 B) are small but could be gzipped at server level.

---

## Network Performance Checklist

| Optimization | Status | Notes |
|-------------|--------|-------|
| Minification (CSS/JS/HTML) | ✅ | Via `--minify` |
| Fingerprinting (cache busting) | ✅ | Via `resources.Fingerprint` |
| Gzip/Brotli Compression | ⚠️ Server | Configure on hosting (Netlify/GitHub Pages auto) |
| HTTP/2 or HTTP/3 | ⚠️ Server | Depends on hosting |
| Cache Headers | ⚠️ Server | Configure on hosting |
| Service Worker | ❌ Disabled | Enable for offline |
| Resource Hints (preload) | ❌ Missing | Add for critical CSS/JS |
| DNS Prefetch for external | N/A | No external domains used |

---

## Core Web Vitals Estimation

Based on current output (no field data available):

| Metric | Estimate | Target |
|--------|----------|--------|
| **LCP** (Largest Contentful Paint) | ~1.2s | < 2.5s ✅ |
| **FID** (First Input Delay) | ~10ms | < 100ms ✅ |
| **CLS** (Cumulative Layout Shift) | ~0.05 | < 0.1 ✅ |
| **FCP** (First Contentful Paint) | ~0.8s | < 1.8s ✅ |

**Key factors helping**:
- Minimal CSS (17 KB)
- No render-blocking JS (search is deferred module)
- SVG logo (small, inlineable)
- System fonts (no font downloads)

---

## Action Plan

### Immediate (this week)
1. [ ] Disable Mermaid.js in hugo.toml or override static file
2. [ ] Disable KaTeX in hugo.toml
3. [ ] Disable Asciinema in hugo.toml
4. [ ] Verify build size drops from 5.4 MB → ~1.8 MB

### Short-term (next sprint)
5. [ ] Enable Service Worker for offline support
6. [ ] Add preload hints for critical CSS and search JS
7. [ ] Configure hosting for Brotli compression + cache headers

### Long-term
8. [ ] Set up Real User Monitoring (RUM) for actual Core Web Vitals
9. [ ] Consider splitting search index by section for larger sites
10. [ ] Evaluate if 5 languages are all needed (each adds ~20 KB HTML + search index)

---

## Verification Commands

```bash
# Rebuild and verify size reduction
hugo --gc --minify
du -sh public/

# Check for mermaid/katex/asciinema in output
find public -name "mermaid*" -o -name "katex*" -o -name "asciinema*"

# Verify template performance
hugo --templateMetrics 2>&1 | head -20
```