# pi.dev packages — findings for "موسوعة الإسلام" (islamic-encyclopedia)

**Project:** `B:\for-programing\web-site\islamic-encyclopedia`
Hugo site, theme `hugo-book`, languages `ar (RTL, default), en, fr, id, ur`,
research into sources, multilingual content, GitHub Pages deployment.

**Method:** `curl https://pi.dev/packages` (HTTPS 200, 205 KB HTML) + DOM regex extraction.
The site does server-rendered HTML but client-rendered filtering, so direct query strings
return all 5315 packages regardless of `?q=…`. API endpoints on `pi.dev/api/*` are reserved
for future use and return 501. Filtering was done client-side, on the HTML.

**Dataset:** ~50 of the most-downloaded packages, with one-line descriptions.

---

## Already installed & most relevant

| Package | Why it matters here |
|---|---|
| `npm:bigpowers`                  | 73 prescriptive agent skills (scope, plan, TDD, audit, release). Heavyweight built-in methodology — start here for any non-trivial work. |
| `npm:pi-subagents`               | Subagent delegation with chains, parallel execution — perfect for "write 10 articles in parallel across 5 languages". |
| `npm:@quintinshaw/pi-dynamic-workflows` | Multi-perspective reviews, `/deep-research`, `/code-review`, worktree isolation — useful for sourcing/content review flows. |

## Strongly recommended (high relevance to this mission)

| Package | Install | Why |
|---|---|---|
| `pi-web-access`           | `npm:pi-web-access` | **Critical** — web search / URL fetch / PDF / YouTube / GitHub clone. You'll want this for verifying Quran citations, Hadith sources, and pulling reference material. |
| `@juicesharp/rpiv-ask-user-question` | `npm:@juicesharp/rpiv-ask-user-question` | Forces structured questions before guessing. Islamic content has lots of forks (madhab, source authenticity, translation choice) — this stops me from assuming. |
| `@mjasnikovs/pi-task`     | `npm:@mjasnikovs/pi-task` | Deterministic `/task` pipelines with verify/enforce gates — fits a big multi-section build with strict review checkpoints. |
| `gentle-pi`               | `npm:gentle-pi` | Spec-driven SDD/OpenSpec harness, strict TDD evidence — good for encyclopedia milestones if you want spec discipline. |
| `pi-simplify`             | `npm:pi-simplify` | Reviews recently changed code for clarity/consistency — useful on Hugo templates and Markdown. |
| `@narumitw/pi-plan-mode`  | `npm:@narumitw/pi-plan-mode` | Read-only `/plan` collaboration mode — protects against accidental deploys/edits on the live site. |
| `pi-vault-mind`           | `npm:pi-vault-mind` | Passive Obsidian vault with subagents (Miner, Broadcaster, Heavy-Lifter) — turn articles into a connected knowledge graph automatically. |
| `pi-crew`                 | `npm:pi-crew` | Coordinated agent teams + worktrees + async — useful for parallel article generation per language. |
| `pi-hermes-memory`        | `npm:pi-hermes-memory` | Persistent memory + session search + secret scanning, FTS5 — keep editorial decisions coherent across many sessions. |
| `@tintinweb/pi-subagents` | `npm:@tintinweb/pi-subagents` | Claude-Code-style autonomous subagents, possibly stronger research mode for sourcing. |

## Worth considering (medium relevance)

| Package | Install | Why |
|---|---|---|
| `pi-lens` | `npm:pi-lens` | LSP/lint/format on Hugo Go templates. |
| `pi-prompt-template-model` | `npm:pi-prompt-template-model` | Switch cheap/fast vs deep-thinking per content kind. |
| `@juicesharp/rpiv-todo`  | `npm:@juicesharp/rpiv-todo` | Live todo overlay — survives `/reload` and compaction. |
| `@hypabolic/pi-hypa`     | `npm:@hypabolic/pi-hypa` | Compresses noisy tool output — saves context on big builds. |
| `pi-lean-ctx`            | `npm:pi-lean-ctx` | Persistent session cache for `bash/read/grep/find/ls` — ~13 tokens on re-reads. |
| `pi-fabric`              | `npm:pi-fabric` | Programmable tool/runtime if you want custom Hugo/Markdown workflows. |
| `pi-agent-browser-native`| `npm:pi-agent-browser-native` | Browser automation if you need to test the rendered Hugo output visually. |
| `@ff-labs/pi-fff`        | `npm:@ff-labs/pi-fff` | FFF-powered fuzzy file/content search — useful on 1000s of markdown articles. |
| `pi-shazam`              | `npm:pi-shazam` | 7 structural code-analysis tools. |
| `@narumitw/pi-lsp`       | `npm:@narumitw/pi-lsp` | LSP tools through shared runner. |
| `@narumitw/pi-goal`      | `npm:@narumitw/pi-goal` | Autonomous `/goal` with ordered queues. |
| `opencode-codebase-index`| `npm:opencode-codebase-index` | Semantic codebase indexing — find articles by meaning, not keywords. |
| `open-zk-kb`             | `npm:open-zk-kb` | Persistent memory: corrections stick, context compounds. |
| `pi-memory`              | `npm:pi-memory` | qmd-powered semantic memory. |
| `pi-intercom`            | `npm:pi-intercom` | Coordinated agent messaging. |
| `context-mode`           | `npm:context-mode` | MCP plugin for context savings + FTS5 KB + sandboxed exec. |
| `pi-readseek`            | `npm:pi-readseek` | Hash-anchored read/edit/grep, structural code maps. |
| `pi-deepseek-search`     | `npm:pi-deepseek-search` | Cheap web search (DeepSeek backend only). |
| `@ollama/pi-web-search`  | `npm:@ollama/pi-web-search` | Ollama-backed search/fetch. |

## Low / skip for now

`@vigolium/piolium` (security audit), `@dietrichgebert/ponytail` (anti-coding philosophy),
`@plannotator/pi-extension` (plan annotation — already covered by bigpowers),
`@nitra/cursor` / `@7n/rules` (Ukrainian rules), `@gotgenes/pi-permission-system`,
`@raindrop-ai/pi-agent` (tracing), `glimpseui` (micro-UI windows), `@pi-stef/atlassian` (Jira),
`@llblab/pi-telegram` (Telegram adapter), `pi-cursor-sdk` (Cursor provider),
`pi-llama-cpp` / `pi-llama-*` (local models), `pi-hero-*-usage` (model quota monitors),
`superpowers-zh` (Chinese localization), `context-mode` (overlaps with pi-web-access).

## Note on language-specific packages

I searched the visible top-50 page for `?q=hugo`, `?q=arabic`, `?q=multilingual`,
`?q=static site`, `?q=markdown`. The site returns the full list client-side, so I could
not empirically confirm via the registry that no Hugo/RTL/Arabic-specific package exists.
But scanning ~150 unique package names + descriptions, **none of the visible packages are
specifically about Hugo, Arabic, RTL, Islamic content, or multilingual workflows**. The
right pattern is to lean on the general-purpose agent skills above.

The strongest matches to *this* project are:

1. **`pi-web-access`** — for sourcing real citations.
2. **`@juicesharp/rpiv-ask-user-question`** — to stop me from guessing on Islamic-content forks.
3. **`bigpowers` + `pi-subagents` + `pi-dynamic-workflows`** (already installed) — for the actual build pipeline.
4. **`pi-simplify` + `pi-lens`** — for keeping templates and code clean.
5. **`@narumitw/pi-plan-mode`** — for `read-only /plan` collaboration on a live site.

---

## Open questions (still pending answers)

- **Mission:** write/edit content? add features? deploy? translate? fact-check? something else?
- **Language priority:** Arabic is the default per `hugo.toml`; English is the most complete in `BookLanguages`. French/Indonesian/Urdu have empty `content/{lang}/`.
- **Git:** the project has no `.git` directory yet — initialize one, or work without git?
- **Install cadence:** install a couple now or pull the whole high-relevance set in one go?
