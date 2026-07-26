# TODO — ops backlog for islamic-encyclopedia

Generated from baseline scan on 2026-07-26.

## P0 — Blockers (must clear before writing new content)

1. **Install Hugo binary**. Not in PATH. `winget install Hugo.Hugo.Extended` (recommended;
   Hugo extended is required for `hugo-book` SCSS pipeline).
2. **Initial git commit** (tree is staged, zero commits yet). Subject suggestion:
   `chore: initial hugo-book scaffold + parallel-content policy`.
3. **Recreate `.gitignore`** covering: `public/`, `resources/_gen/`, `node_modules/` (if any),
   `.vscode/`, local `*.log`.
4. **Add static assets**: `static/images/logo.svg`, `static/images/favicon.ico` (currently
   `hugo.toml` references URLs that 404).

## P1 — Content-tree fix (D-bug #1: dual naming system)

The Arabic tree mixes English slugs (`early-islam/`, `quran/`, ...) with Arabic display-name
folders (`البداية-الإسلام/`, `القرآن-علومه/`, ...). This breaks validator and produces duplicate
routes. Pick one canonical slug per concept, rename the Arabic-display folders, update all
`menus`/internal links, then re-run validator.

| Current Arabic-display folder | English-existing slug | Action |
|---|---|---|
| `البداية-الإسلام/` | `early-islam/` | merge into `early-islam/` |
| `القرآن-علومه/` | `quran/` | merge into `quran/` |
| `الخلفاء-الراشدون/` | `rashidun-caliphs/` | merge into `rashidun-caliphs/` |
| `السيرة-النبوية/` | (no en slug yet) | create `prophet-biography/` (matches existing en name) |
| `العلوم-الشرعية/` | `islamic-sciences/` (en) | merge into `islamic-sciences/` |
| `الفتوحات-الإسلامية/` | `islamic-conquests/` (en) | merge into `islamic-conquests/` |

After each rename: `scripts/validate-mirror.ps1` until clean.

## P2 — i18n UI strings (D-bug #4)

Create:
- `i18n/ar.toml`
- `i18n/en.toml`
- `i18n/fr.toml`
- `i18n/id.toml`
- `i18n/ur.toml`

Keys lifted from `hugo-book` theme (`themes/hugo-book/i18n/en.yaml`):
`Search`, `Edit this page`, `Last modified on`, `bookMenuBundle`, `bookMenu`, etc.
See `themes/hugo-book/i18n/*.yaml` for the full key list.

## P3 — Orphan mirrors (current baseline)

The validator flagged two English-orphans under `early-islam/`:
- `early-islam/birth-of-prophet/` → Arabic side is `early-islam/prophet-birth-makkah/`
- `early-islam/mission-and-revelation/` → Arabic side is `early-islam/mission-revelation/`

**Decision:** standardize on the **Arabic side** (`prophet-birth-makkah`, `mission-revelation`)
since Arabic is the primary source. Rename English-side folders to match. Or vice-versa: if the
English side already has better content, translate Arabic to match. — **await user decision.**

## P4 — First flagship content batch

After P0–P3 are clean, write the first article in Arabic (full body, citations, sources), then
mirror to en/fr/id/ur following `POLICY_PARALLEL_CONTENT.md` §7. Suggested flagship: **`early-
islam/prophet-birth-makkah/index.md`** — its content exists in both languages and is the most
content-rich slug on site.

## P5 — Custom layouts (C)

After content flows:
- Custom landing page (`layouts/index.html`) with intro card and featured-article grid.
- RTL polish for `ar` and `ur` (verify font fallbacks; consider Amiri / Noto Naskh Arabic / Noto
  Nastaliq for ur).
- Custom taxonomy pages (`layouts/taxonomy/term.html`).

---

## Tools shipped (already in repo)

- `docs/POLICY_PARALLEL_CONTENT.md` — content-creation rulebook.
- `scripts/validate-mirror.ps1` — enforces §1, §3, §4, §7 by structural diff. Run before
  every commit that touches `content/**`.

## Dependencies added

Tier-1 pi packages installed:
- `npm:pi-web-access`
- `npm:@juicesharp/rpiv-ask-user-question`
- `npm:pi-simplify`
- `npm:@narumitw/pi-plan-mode`
- `npm:@mjasnikovs/pi-task`

Already-present: `npm:bigpowers`, `npm:pi-subagents`,
`npm:@quintinshaw/pi-dynamic-workflows`.

---

## Next action

Await user confirmation on:
1. P1 slug standard — Arabic-side wins (`prophet-birth-makkah`) or English-side wins (`birth-of-prophet`)?
2. Whether to proceed with P0 #1–3 in order or skip-and-write a draft article first.

Until then: no file changes outside this `docs/` and `scripts/` set.
