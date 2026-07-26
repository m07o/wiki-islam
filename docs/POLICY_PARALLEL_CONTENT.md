# Parallel Content Policy — islamic-encyclopedia

**Status:** active. Source of truth for every content-creating agent and human on this repo.
**Owner:** `@bigpowers/scope-work` style spec. Update via PR with at least one maintainer review.

---

## 1. Principle

The site is a multilingual Islamic encyclopedia. **Arabic is the source-language** (primary,
RTL, default per `hugo.toml`). Every article **must** exist in **all 5 languages** with
**structurally-identical** content:

- Same relative path under `content/<lang>/...`
- Same `weight`
- Same `params.*` keys (and same key-set)
- Same heading hierarchy (heading levels + plain-text heading strings)
- Same number/order of top-level sections
- Same archetype (front-matter shape)

Only the **values** translate. Never the structure.

---

## 2. Language code → folder mapping (canonical)

| ISO-639 (Hugo) | Folder | Script | Direction |
|---|---|---|---|
| `ar` | `content/ar/` | Arabic | RTL |
| `en` | `content/en/` | Latin  | LTR |
| `fr` | `content/fr/` | Latin  | LTR |
| `id` | `content/id/` | Latin  | LTR |
| `ur` | `content/ur/` | Perso-Arabic | RTL |

`ur` is right-to-left. Same mirroring rules apply for layout direction.

---

## 3. Required front-matter on every article

Every `.md` file MUST have, at minimum:

```toml
+++
title = "<translated title>"
description = "<translated description>"
weight = <integer>
archetype = "<archetype-name>"   # if not default
+++```

The same **set of keys** must appear in all 5 mirrors (any optional keys must be in all
5 mirrors or in none). The validator checks this.

---

## 4. Section / folder naming

**Slugs only. Latin lowercase + hyphens.** No parallel Arabic-named folders.

Examples (canonical):
- `content/ar/misbah-al-huda/` ❌ (Arabic display-name folder — prohibited)
- `content/ar/misbah-al-huda/_index.md` ✅
- mirrors:
  - `content/en/misbah-al-huda/_index.md`
  - `content/fr/misbah-al-huda/_index.md`
  - `content/ur/misbah-al-huda/_index.md`
  - `content/id/misbah-al-huda/_index.md`

Title in Arabic **can** use Arabic script; the *filename* and *folder* must be ASCII slugs.

> **Migration path** for the current state: `content/ar/البداية-الإسلام/`, `content/ar/القرآن-علومه/`,
> etc. must be renamed to ASCII slugs mirroring the English-side names. See `docs/TODO.md` #1.

---

## 5. Heading mirror rule

For every `#`/`##`/`###` heading in source `ar/<file>.md`, the same heading **level** must
appear at the same relative position in the four mirror files, with the **translated**
text. Heading text DOES change language-to-language; heading-LEVEL and POSITION do not.

Implementation: validator reads `#+\s.+` lines, hashes (lang, level, position, hash of
source-text), and enforces structural identity ignoring translated text.

---

## 6. Translation conventions

- **Quranic verses:** Arabic first (primary), then translation in parentheses. Reference sura:ayah.
  Example:
  `﴿ إِنَّا نَحْنُ نَزَّلْنَا الذِّكْرَ وَإِنَّا لَهُ لَحَافِظُونَ ﴾ (سورة الحجر: ٩)`
- **Hadith:** Arabic first, then translation. Reference book + number (e.g. `صحيح البخاري ١`).
- **Names:** Keep Arabic original diacritics optional; transliterate on first appearance in
  non-Arabic languages, with Arabic in parens. Example for English:
  `Prophet Muhammad ﷺ`. Honorifics `ﷺ` for the Prophet, `رضي الله عنه` for Sahaba — keep them in all
  languages (Pope-like honorifics have Arabic-script original).
- **Dates:** Hijri first, then CE in parens. Example:
  `٥٣ هـ / ٦٧٣ م`. Use numerals consistent with the language script.
- **Money/units:** localize per language but reference the primary measure.

When two valid scholarly opinions exist (madhabs), pick **the most commonly-cited** and
mention alternatives; do not invent positions. Use the structured-question prompt
(`@juicesharp/rpiv-ask-user-question`) on every ambiguous theological call.

---

## 7. Authoring workflow (per article)

```
1. Create Arabic source   at  content/ar/<slug>/<article>.md
2. Create Arabic section  at  content/ar/<slug>/_index.md  (if new section)
3. Validator auto-generates mirror stubs at content/{en,fr,id,ur}/<slug>/<article>.md
   with translated titles + empty body sections
4. Translation agents fill in each mirror (must preserve headings+structure)
5. Run  scripts/validate-mirror.ps1  → must pass before commit
6. Run  hugo --minify  → must build clean before commit
```

Full fan-out uses `pi-subagents` chains (one chain per language). Use `@narumitw/pi-plan-mode`
before any batch edit that touches >5 files.

---

## 8. Validation (structural mirror check)

The validator lives at `scripts/validate-mirror.ps1`. It enforces:

- Same set of paths under each language tree.
- Same `weight`s in same positions.
- Same front-matter KEYS in all mirrors.
- Same heading levels + positional counts.
- Same number of `_index` section indices.
- Reports the diff in a machine-readable table.

`hugo` build (if installed) is also run by the validator; `hugo --printPathWarnings` would
catch duplicate slugs.

---

## 9. Practical constraints

- **Source first, mirror after.** Never start a translation before the Arabic source exists
  and is reviewed.
- **One article at a time**, then mirror — keeps review cycles tight.
- **No orphan mirrors.** Never translate a file whose source doesn't exist.
- **Never delete a mirror** without also deleting the source (and all mirrors).
- **Re-validate after every content change**, even if you only edited one file.

---

## 10. RTL note for non-Arabic ligaments

`ur` is also RTL. Both `ar` and `ur` share RTL behaviors, font needs (Arabic-script
rendering), and search indexing quirks. `fr`, `en`, `id` are LTR. `hugo-book` handles
RTL via per-language CSS; verify with `hugo server` rendering at minimum after any CSS edit.

---

## 11. When in doubt

Ask. Use the structured questionnaire. Islamic content has legitimate scholarly variance —
never silently invent. Citing the difference is better than resolving it wrongly.
