# Shelf — Design System

Living doc. Every decision Shaun makes gets logged here; the AI follows it on all work.
Last change: 2026-12-04 — palette swapped from warm paper/indigo to slate blue family.

## Direction

Shelf = a bookshelf. Quiet, dense, calm. Flat solid backgrounds, no gradients.
The per-domain tinted favicon tiles are the one color moment — chrome stays quiet.

## Palette

Source: Realtime Colors pick (2026-12-04) — `#0C0F11` text, `#FCFCFD` bg, `#708EA6` /
`#A7BBCC` / `#7F9FB8` slate family. The picked slate is too light for interactive fills
(~3.4:1), so buttons/active states use a darker step of the same hue 207 (≥4.5:1 with
white text). Backgrounds, text and borders take the picked values; dark mode is derived
from the same cool family.

| Role | Light | Dark | Use |
|---|---|---|---|
| bg | `#FCFCFD` | `#12161A` | page, inputs, sort |
| surface | `#FFFFFF` | `#1A2026` | sidebar, cards, menus, modals |
| surface-2 | `#F2F4F6` | `#232B32` | hover fills, seg track, chips |
| surface-3 | `#E9EDF0` | `#2C353D` | deeper fills |
| text | `#0C0F11` | `#EDF1F4` | primary |
| text-2 | `#57626D` | `#97A2AC` | secondary (domains, meta, labels) |
| text-3 | `#84919C` | `#7E8A94` | muted meta (counts) |
| border | `#E6EAEE` | `#262E36` | hairlines |
| border-strong | `#D4DAE0` | `#39434D` | hover borders |
| accent | `#4E6E88` | `#547894` | buttons, active nav, focus, child badge |
| accent-strong | `#42607A` | `#7FA3C0` | hover step / light accent on dark |
| accent-soft | `#E9F0F5` | `#22303B` | child-badge bg |
| star | `#DE9B33` | `#E4A93F` | starred only — warm pop, semantic, keep |
| danger | `#C0453E` | `#E06B64` | destructive only |

Rules: one accent, used rarely (primary action + selection). No hue gradients, no
glows, no colored shadows — shadows are cool neutral `rgba(15,23,30,…)`.

## Signature

Favicon tile — rounded square (24%), per-domain hue via inline `--h` (light
`62% 90%` / dark `26% 23%`), letter fallback in the same tint, hairline inset ring.
Appears everywhere a link appears. Tab favicon: noir shelf tile, books cream +
amber spine, slate-blue underline (`#7FA3C0`).

## Type

- Inter, 400–600 (700 brand wordmark only) + JetBrains Mono for code/meta.
- Scale: 11, 12, 13, 14, 15, 16 — no half-steps.
- Sentence case; no uppercase tracked labels; no negative tracking below 16px.
- Hierarchy by size + color, not weight.

## Spacing / shape

- 4px grid (2px nudges inside small controls ok).
- Sidebar rows ~32px; cards padding 12/16; rows padding 8/12; page edge 32.
- Radius: controls 8, rows 12, cards 16, modals 14, menus 10, chips 5–6.

## Motion

- No decorative motion, no press-scale, no hover translate on nav (standing rule).
- Card/row hover lift + favicon scale: approved, keep.
- GSAP entrances (card stagger, modal popIn, toast) respect `prefers-reduced-motion`.
- Transitions: background-color / border-color / color / opacity / transform only.

## Change log

- 2026-12-04: palette warm→slate. Accent indigo `#5B5BD6` → slate `#4E6E88` /
  `#547894`; bg `#F6F6F3` → `#FCFCFD`; text/borders cool-shifted. Star amber kept.
  Favicon underline purple → slate `#7FA3C0`. Unslop polish pass same day
  (spacing grid, sentence-case labels, one icon stroke, motion trim).
