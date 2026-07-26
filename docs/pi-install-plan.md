# Install + work plan — islamic-encyclopedia

## Mission (confirmed)
**A** write/build content, **C** features, **D** bug fixes — with translation mirrors across all 5 langs (ar/en/fr/id/ur).

## Site assessment (`B:\for-programing\web-site\islamic-encyclopedia`)

| Area | State |
|---|---|
| Hugo binary | **Not installed** — `where hugo` returns nothing. Install needed before any build/test work. |
| Theme | `hugo-book` as git submodule, staged. ✅ |
| `content/ar/` | 10 sections — but **two parallel folder naming systems**: English slugs (`early-islam`, `quran`, `rashidun-caliphs`) **and** Arabic display names (`البداية-الإسلام`, `القرآن-علومه`, `الخلفاء-الراشدون`). This is a bug (C/D) — Hugo requires slugs to be stable, mixing both creates duplicate routes. |
| `content/en/` | 8 sections, partial content, English slugs only. |
| `content/fr|sc|id|ur/` | Only `menu/` skeleton. **All 4 need content translation mirrors**. |
| `i18n/` | Empty. UI strings (search, navigation, "next/prev", etc.) will fall back to theme's own translations — likely broken for fr/id/ur out of the box. |
| `layouts/` | Empty — no custom overrides; you inherit theme as-is. |
| `static/` | Empty — no custom assets (logo, favicon, images — `BookLogo` points to `/images/logo.svg` which doesn't exist). |
| Git | Initialized, no commits. One staged tree (`.gitmodules` + submodule). |
| Hugo stats | Generated, suggests the site **does build** somewhere already. |

## Bugs to call out (D)

1. **Two parallel naming systems in `content/ar/`** — fix to single canonical slug scheme.
2. **No logo / favicon** — `hugo.toml` references `/images/logo.svg` and `/images/favicon.ico` but `static/` is empty → broken-icon look.
3. **Empty multilingual content** for fr/id/ur — graceful fallback works but reads as "site is empty".
4. **Empty `i18n/`** — sidebar UI strings ("Search", "Edit this page", "Last modified on…") need per-language files.
5. **No hugo binary on PATH** — first-time build will fail without install.

## Recommended package install (Tier 1, 5 packages)

For A+C+D with translation mirrors, you want:
- real web access for citations
- structured Q&A for the many Islamic-content forks
- simplify + plan for code/template hygiene
- pipelined task orchestration for the 5-language build fan-out

```
pi install npm:pi-web-access
pi install npm:@juicesharp/rpiv-ask-user-question
pi install npm:pi-simplify
pi install npm:@narumitw/pi-plan-mode
pi install npm:@mjasnikovs/pi-task
```

Already installed (no action): `bigpowers`, `pi-subagents`, `@quintinshaw/pi-dynamic-workflows`, `context-mode`.

## Recommended install upon progression (Tier 2)

After we hit Tier 1's main goals, consider:
- `npm:gentle-pi` — if you want spec-driven SDD discipline on the build
- `npm:pi-vault-mind` — auto-graph articles once the corpus grows
- `npm:pi-crew` — coordinated teams for parallel content generation
- `npm:pi-hermes-memory` — persistent editorial decisions across sessions
- `npm:pi-lens` — LSP/lint on the Hugo Go templates as we add custom layouts

## Suggested work-stream order

1. **Install hugo + initialize git commit** (no content changes).
2. **Single commit: rename folders to canonical slugs** (fix D bug #1).
3. **Add logo + favicon** (fix D bug #2).
4. **Add `i18n/ar.toml`, `i18n/en.toml`, …** (fix D bug #4).
5. **Content fan-out (A + translation mirrors)** — one English article at a time, then mirror to ar/fr/id/ur. Use `pi-subagents` + `@mjasnikovs/pi-task` to parallelize.
6. **Custom layout/CSS (C)** — once content flows, add RTL polish, search overlay, custom taxonomy pages.

## Git & language (you didn't answer yet)

I asked: do you want git initialized and where to push. Project has `.git/` now but **no commits**. Suggested: initial commit on `main`, GitHub repo `islamic-encyclopedia`. Confirm or change.

## Decision needed from you

- Install the **5 Tier-1 packages** now? (yes/no)
- Or smaller start: just **`pi-web-access` + `@juicesharp/rpiv-ask-user-question`** (2) for now?
- Git: push to a new GitHub repo? (you'll need to create it / share auth) or local-only?
