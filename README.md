# Shelf

A calm, local-first home for the links you collect. One HTML file, zero dependencies, no account, no server — your bookmarks live on your machine and nowhere else.

Shelf is a single-file bookmark manager built around a simple idea: saving a link should take two seconds, and finding it again should take even less. Paste a URL, tag it, star it, move on. Everything is stored locally and stays yours.

| | |
|---|---|
| **App** | One `index.html` file — no build step, no install |
| **Platform** | Any modern browser, plus a native macOS companion app |
| **Data** | Local-only: `localStorage`, with optional auto-backup to a JSON file |
| **Import** | JSON and CSV (including browser bookmark exports) |
| **Dependencies** | None |

> Shelf was previously called **Link Vault** — the repo name and storage keys keep the original name.

---

## Features

**Saving links**
- Add a link with a keyboard shortcut, the add button, or paste a URL anywhere (`⌘V`)
- URLs are normalized automatically; titles fall back to the site's brand name
- Links can stand alone or be grouped as **children under a parent card** — handy for "docs for project X" or a set of pages from one site

**Organizing**
- **Categories** — tag links and filter the shelf from the sidebar
- **Starred** — a pinned view of your favorites, with its own filter
- **Search** — instant title/URL search, one keystroke away
- **Sort** — by date added, title, or domain
- **Grid or list view** — your choice, remembered between sessions

**Data safety**
- **Auto-backup to a real file** — in Chromium browsers, Shelf can write every save straight to a `shelf-backup.json` file you pick once (File System Access API). A status pill shows when the backup file is live.
- **Export / import** — full JSON export (lossless), plus CSV export for spreadsheets. Import merges by URL, so re-importing never duplicates.
- **Native shell sync** — the macOS app keeps a rolling JSON backup on disk and syncs changes between the app and your browser in real time.

**Design**
- Light and dark themes that follow your system preference, with a manual toggle
- Per-domain tinted favicon tiles — each site gets its own hue, so the shelf scans like a bookshelf
- Subtle entrance animations that respect `prefers-reduced-motion`

---

## Quick start

No install, no build:

```bash
# clone, then just open the file
git clone https://github.com/ShaunRodrix/link-vault.git
open index.html        # or double-click it
```

That's the whole app. Your data is saved in that browser's `localStorage` under the key `linkvault:v1`.

**One thing to know:** `localStorage` is per-browser and per-machine. If you clear site data or switch browsers, the shelf starts empty — so set up a backup (next section) if the links matter to you.

### Recommended: turn on file backup

1. Open the settings menu → **Backup file…**
2. Choose where `shelf-backup.json` should live (Documents, Dropbox, iCloud — anywhere)
3. Done. Every save now also writes to that file.

Works in Chromium browsers (Chrome, Edge, Arc, Brave). After a page reload, Chrome requires one click to re-grant file access — the backup pill tells you when. Firefox and Safari don't support this API; use Export JSON there.

---

## Everyday use

### Keyboard shortcuts

| Key | Action |
|---|---|
| `A` | Add a link |
| `/` | Focus search |
| `⌘V` / `Ctrl+V` | Paste a URL anywhere on the page to save it |
| `Esc` | Close menus and dialogs |

### Organizing tips

- **Categories** live in the sidebar — click one to filter, click again to clear. New categories are created on the fly while editing a link.
- **Star** a link to pin it to the Starred view; stars and category filters combine.
- **Parent + children** — add child links to a card from its context menu. The parent shows a count badge; children are searchable and export as part of the parent entry.

### Import & export

**Export JSON** — the complete, lossless format:

```json
{
  "version": 1,
  "exportedAt": "2026-12-09T12:00:00.000Z",
  "entries": [
    {
      "id": "…",
      "title": "Example",
      "url": "https://example.com",
      "domain": "example.com",
      "tags": ["reading"],
      "star": false,
      "children": [
        { "id": "…", "title": "Docs", "url": "https://example.com/docs", "domain": "example.com" }
      ]
    }
  ]
}
```

**Export CSV** — flat rows for spreadsheets.

**Import JSON** — entries are merged by URL; existing links are kept, new ones added.

**Import CSV** — understands the common bookmark-export column names: `name`, `url` / `short url` / `link`, `favorite` (`Y` → starred), `type` (becomes a category unless it's "Website"), and `tags` (a comma-separated list — cells that contain URLs become child links).

---

## Where your data lives

Shelf is local-first. There is no account, no sync service, no telemetry — nothing leaves your machine. Depending on how you run it, your data exists in up to three places:

| Layer | Where | When it's written |
|---|---|---|
| Live store | Browser `localStorage` (`linkvault:v1`) | Every save, instantly |
| File backup | A `shelf-backup.json` you choose (Chromium) | Every save, once connected |
| Native shell | `~/Documents/ui ux library/ShelfJson/shelf-backup.json` (macOS app) | Every save, automatically |

The macOS shell watches its backup file, so edits made in Chrome appear in the running app within a moment, and the app merges the file back in at launch. For a portable copy you can email or archive, use **Export JSON**.

---

## The macOS app

`index.html` runs great in a browser tab — but Shelf also ships a tiny native macOS shell (`brand/Shelf.swift`, ~200 lines of AppKit + WebKit, no frameworks) that makes it feel like a real app:

- A proper window with native menus — `⌘C` / `⌘V` / `⌘Z` / `⌘A` all work in the web view
- File open/save panels wired to import and export
- JavaScript alerts, confirms and prompts routed to native dialogs
- Links that open in new tabs go to your **default browser**
- The rolling JSON backup + live two-way sync described above
- Ships with the Shelf icon (`brand/Shelf.icns`)

### Building it

You need the Xcode command line tools (`xcode-select --install`). From the repo root:

```bash
# 1. compile the shell
swiftc brand/Shelf.swift -o Shelf-bin

# 2. wrap it in a minimal .app bundle
mkdir -p Shelf.app/Contents/MacOS Shelf.app/Contents/Resources
cp Shelf-bin Shelf.app/Contents/MacOS/Shelf
cp brand/Shelf.icns Shelf.app/Contents/Resources/Shelf.icns
cp index.html Shelf.app/Contents/Resources/index.html

cat > Shelf.app/Contents/Info.plist <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleExecutable</key><string>Shelf</string>
  <key>CFBundleName</key><string>Shelf</string>
  <key>CFBundleIdentifier</key><string>com.shaunrodrix.shelf</string>
  <key>CFBundleIconFile</key><string>Shelf</string>
  <key>CFBundlePackageType</key><string>APPL</string>
</dict>
</plist>
PLIST

# 3. launch
open Shelf.app
```

The shell looks for `index.html` in the Resources folder, beside the bundle, or in a known project folder — so you can keep editing one `index.html` and relaunch to pick up changes.

---

## Design

Shelf is designed like a bookshelf: quiet, dense, calm. Flat solid surfaces, a restrained slate-blue accent used only where it means something, Inter + JetBrains Mono, and one color moment — the per-domain favicon tiles. No gradients, no glow, no decorative motion.

The full system — palette values, type scale, spacing grid, motion rules, and the decision log — lives in [`docs/design-system.md`](docs/design-system.md).

---

## Project structure

```
.
├── index.html              # the entire app — UI, styles, logic in one file
├── brand/                  # app icon (icns, iconset, svg/pngs) + macOS shell
│   ├── Shelf.swift         # native shell source
│   ├── Shelf-bin           # compiled shell binary
│   └── Shelf.icns
└── docs/
    └── design-system.md    # palette, type, spacing, motion rules + decision log
```

## Browser support

Everything works in current Chrome, Edge, Arc, Brave, Firefox and Safari. The only feature with a browser requirement is the **file auto-backup**, which uses the File System Access API (Chromium browsers). On Firefox/Safari, Export JSON is the backup path.

## Privacy

No network requests beyond the favicons you'd load anywhere, no analytics, no accounts, no cloud. Your links are your business — Shelf just keeps them tidy.
