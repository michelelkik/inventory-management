---
name: saas-redesign
description: Redesign a Vue 3 app's UI into a modern SaaS interface built for a reader who scans layout, not text (ADHD-friendly, "dorsal" reading). Moves the top nav into a responsive left sidebar, sets design tokens, and restyles pages into a shape readable in one glance. Use when asked to redesign, modernise, restyle or "make SaaS-style" the frontend, or to add/fix the sidebar.
---

# SaaS redesign: built for scanning

The person using this app reads **layout first, text last**. Every screen must answer three questions
before any word is read:

1. **Where am I?** The active page is visible in the sidebar and in the page header.
2. **What matters most?** The key numbers sit at the top, largest on the page.
3. **What is wrong?** Status shows as colour and badge, never only as a word.

## Design rules

| # | Rule | Concretely |
|---|---|---|
| 1 | Shape first | Every page, top to bottom: header (title + one-line purpose) → KPI strip → main chart → detail tables |
| 2 | Max 5 per group | KPI strip ≤ 5 cards per row; sidebar ≤ 7 items; more → group them |
| 3 | Numbers are the picture | KPI value 28–32 px, `font-variant-numeric: tabular-nums`; label 12–13 px muted, above the value |
| 4 | Status by colour | success green, warning amber, danger red, info indigo; always as a badge or a left border, with the word inside |
| 5 | Where am I, always | Active sidebar item: accent background tint + 3 px accent bar on the left; page header repeats the page name |
| 6 | One accent | Indigo `#4f46e5` for active, focus and primary buttons only. Everything else neutral slate |
| 7 | Calm surfaces | White cards, 1 px `#e2e8f0` border, radius 12 px, shadow only on hover; page background `#f8fafc` |
| 8 | Short labels | Sentence case, no paragraphs inside cards, no emojis (inline SVG icons only) |
| 9 | Visible focus | `:focus-visible` ring in the accent on every link, button and input; targets ≥ 40 px |

## Tokens (one place: `:root` in `client/src/App.vue`)

```css
--accent:#4f46e5; --accent-soft:#eef2ff; --accent-ink:#3730a3;
--ink:#0f172a; --ink-2:#334155; --mute:#64748b; --line:#e2e8f0; --bg:#f8fafc; --card:#fff;
--ok:#16a34a; --warn:#d97706; --bad:#dc2626;
--radius:12px; --sidebar:240px; --rail:72px; --topbar:56px; --gap:24px;
```

All component styles read these variables. No new hard-coded hex values outside `:root`.

## Responsive sidebar

```
≥ 1200 px   full sidebar (240 px): logo, icon + label, collapse button at the bottom
768–1199    icons-only rail (72 px): label as tooltip (title attr + CSS), logo mark only
< 768       no sidebar: slim top bar with menu button → slide-in drawer over a dimmed backdrop
```

1. The user can collapse or expand the sidebar by hand on desktop; remember the choice in `localStorage` (wrapped in try/catch).
2. The drawer closes on route change, on backdrop click and on `Escape`.
3. Language switcher and profile menu live in a slim topbar (56 px) over the content, right-aligned, next to the current page name. Not in the sidebar: their dropdowns open downward. The ☰ drawer button sits at the topbar's left below 768 px.
4. The main area shifts with the sidebar width (`margin-left` transition 200 ms, off under `prefers-reduced-motion`).
5. The filter bar stays at the top of the main area, sticky at `top: var(--topbar)`.

## Process

1. **Inventory**: read `App.vue` (global styles live there), `FilterBar.vue`, every `views/*.vue`; list the shared classes (`.card`, `.stat-card`, `.badge`, `.table-container`, `.page-header`).
2. **Tokens**: add the `:root` tokens; repoint the shared classes to them.
3. **Shell**: build `components/AppSidebar.vue`; replace the top header in `App.vue` with sidebar + main.
4. **Shared classes**: restyle cards, KPI cards, tables, badges, page header per the rules. Most pages update from this alone.
5. **Page pass**: for each view, check the shape order (rule 1) and fix only the layout; never touch data logic.
6. **Verify** (next section).

## Constraints

- Do not change `api.js`, composables' logic, route paths, i18n keys or any `server/` file.
- Keep every `t('...')` label; add new keys to both `locales/en.js` and `locales/ja.js` if needed.
- No new npm dependencies. Icons are inline SVG.
- Per this repo's CLAUDE.md, significant `.vue` work goes to the `vue-expert` subagent.

## Verify before saying done

1. `cd client && npm run build` passes.
2. Every route renders: `/`, `/inventory`, `/orders`, `/spending`, `/demand`, `/reports`.
3. Check widths 1440, 1024 and 390 px: full sidebar, rail, drawer.
4. Filters still change data on the Dashboard.
5. The 3-second test: on each page, the title, the KPIs and anything red are visible without scrolling.
