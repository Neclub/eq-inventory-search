# EQ Inventory Search — System Vision

This is the living reference for the app. Read it before changing the parser,
the screen, or the themes. If the vision changes, update this file in the same change.

## Purpose

Search every character's EverQuest inventory without logging each one in.
It is built for one person on their own Windows PC: no accounts, no multi-user install, and no network
use except opening an item page or the online guide in the browser and the update check on GitHub
(see **Updates**).

People with poor eyesight use this app. Readability is a requirement, not a nice-to-have.

## Stack

- C++20, CMake + Ninja, Qt 6.8 Quick / Quick Controls (Basic style), MSVC 2022.
- Compiler warnings are errors in spirit: `/W4 /permissive-`, and the build must finish with zero warnings.
- Data lives in C++. QML only draws and forwards clicks.
  - `InventoryParser` reads files (pure functions, no Qt GUI).
  - `RosterModel` owns the characters (`std::unique_ptr`).
  - `ResultsModel` is the virtualized results table (rows point into the roster).
  - `InventoryStore` is the one object QML talks to (`Store` singleton).
  - `UpdateChecker` (`Updater` singleton) is the update check and installer launcher; the pure parts
    (version compare, release JSON, trusted URL) live in `UpdateRelease` inside `inventory_core` so tests cover them.
- Parsing runs on a worker thread (`QtConcurrent`). The window never freezes while loading.
- Memory: RAII and Qt parent/child only. No bare `new`/`delete`. The results model is cleared
  before any roster change that could free the rows it points to.

## Files that get loaded

Only the root of the chosen folder, never subfolders:

| Pattern | Meaning |
|---|---|
| `{Character}_{Server}-Inventory.txt` | normal dump |
| `{Character}_{Server}-{Class}-Inventory.txt` | persona dump (class is 2–4 letters) |
| `{Character}_{Server}-RealEstate.txt` | housing / real estate dump |

- Character and server split on the first `_`. One character = character + server, case-insensitive.
- **Add Folder** keeps only the newest file (last-write time) per character, for inventory and real
  estate separately, then merges them onto one roster row. A character with only real estate still shows.
- **Add Files** opens a picker filtered to `*-Inventory.txt` and `*-RealEstate.txt`.
  A hand-picked file always replaces what is loaded for that character, even if it is older.
- The loaded file list, unchecked characters, last folder, and theme are saved (QSettings INI)
  and restored on the next launch. Missing files are skipped and counted in the status strip.
  Up to 3.1.1 the app was named "EQ Offline Inventory Search"; on first launch its old settings file
  (`EQOfflineInventory`) is copied to the new one (`EQInventory`) if the new one does not exist yet.
- The folder picker starts in the last folder, or the default Daybreak EverQuest folder if it exists.

## What a dump contains

Files are tab separated, read as UTF-8 first with a Windows-1252 fallback.
Rows named `Empty` or with ID 0 are skipped quietly. Malformed lines are counted, never fatal.

| Block | Header | Becomes |
|---|---|---|
| Inventory grid | `Location, Name, ID, Count, Slots` | worn slots → **Equipped**, `General N…` → **Bags**, `BankN…` → **Bank**, `SharedBankN…` → **Shared Bank** |
| Key ring | `KeyRing, Name, ID [, STAT]` | **Key Ring**; `STAT` marks the active one, shown as `Mount (active)`; Qty 1 |
| Gear list | `Equipment` / `Equipment-{Parent}` | **Gear list** (repeats equipped gear, so off by default) |
| Real estate file | `RealEstateLocation, RealEstateName, ItemName, ItemOwner, Status, ID, Count` | **Real Estate**, location `"{Name} / {Location}"` + owner if different + status |

"Slots" (container size) is never searchable. The **Slot** filter is the top-level place
(Charm, General 3, Bank12, Mount…), ordered worn → bags → bank → shared bank → key ring → gear → real estate.

## Search

- Columns: **Character | Item Name | Qty | Location | Item ID**. Only Item ID is right-aligned; Qty is
  left-aligned so it keeps an even gap from Location.
  Cells have 14px side padding. Character, Qty, and Item ID are compact; Item Name and Location
  split the remaining width equally.
- Item name: case-insensitive substring, live as you type (short debounce).
- Item ID: sits beside Item name, digits only, exact match, live as you type. Works together with
  every other filter. Reset clears it.
- Server and Slot dropdowns, both default to All.
- Location chips: Equipped, Bags, Bank, Shared Bank, Key Ring, Real Estate on; Gear list off.
  They sit in an equal-width 2-column grid, with Gear list on its own full-width row.
- Click a header to sort; click again to reverse. Default sort is character, then item name.
  Sorting is natural (Slot2 before Slot10).
- Unchecking a character hides their items. Shared bank is not merged across characters.
- **Reset** puts every filter back to its default. **Find Items** re-runs the search.

There is deliberately **no Compare mode** (removed by the owner as not useful). Do not re-add it
unless the owner asks.

## Copy item name

Click an **Item Name** to copy it to the clipboard, so you can paste it into the in-game search
after switching to that character. The name is underlined on hover, and a small "Copied …" pill
confirms for about two seconds. Double-clicking a row still inspects the item.

## Inspect

Item ID is link-styled and opens `https://items.eqresource.com/items.php?id={ID}`.
Click the ID, double-click a row, press Enter on a selected row, or use the **Inspect** button
(enabled only when a row is selected).

## Updates

This is the app's only network use besides the item links and the online guide link. It talks to GitHub and nothing else.

- About 1.5 seconds after the window opens, the app makes **one quiet request** to
  `https://api.github.com/repos/Neclub/eq-inventory-search/releases/latest` (class `UpdateChecker`,
  Qt Network, on the GUI thread's event loop, 15-second timeout). It never blocks the window.
- Offline, rate-limited, a bad answer, or no newer version: **nothing is shown**. Capture mode
  (`EQ_CAPTURE`) never checks on its own.
- A newer version is the release tag (`v3.1.0`) compared as a dotted number against the running version
  (`project()` in `CMakeLists.txt`). Drafts, pre-releases, and tags that are not plain numbers are ignored.
- When one exists, a card over the dim scrim (`UpdateDialog.qml`) says which version is ready and asks
  **Download and install** or **Not now**. Not now just closes it; it asks again on the next launch.
  **What's new** opens the release page in the browser.
- Download and install fetches the release's `.msi` into `%TEMP%\EQInventory-update\` with a progress
  bar and a Cancel button. Only an `https://github.com/Neclub/eq-inventory-search/releases/download/...`
  installer is ever accepted. The file must match GitHub's published SHA-256 (and size); otherwise it is
  deleted and the dialog says so. Nothing is run without the user clicking Download and install.
- Then the app closes and a small hidden script runs Windows Installer with a progress-only window
  (`msiexec /i ... /passive /norestart`, no admin prompt, same `UpgradeCode` so it upgrades in place), keeps the
  desktop shortcut if the user had one, and **opens the app again** (the new version, or the old one if setup
  failed or was cancelled). The leftovers are cleared on the next launch.
- **Help → Check for updates** runs the same check on demand and also reports "You're up to date" or the
  problem. The dialog is blocked from closing (Esc, outside click) while a download is running; Cancel stops it.
- To ship an update: raise the version in `CMakeLists.txt`, run `build.bat`, create a GitHub release tagged
  `v{version}`, and attach `dist\EQInventory-Setup-{version}.msi`. A release without an `.msi` asset is
  treated as "no update".
- Dev only: `EQ_UPDATE_TEST_VERSION=2.0.0` makes the app believe it is an older version, so the prompt can be
  tried against the real latest release.

## Screen rules

These are not optional.

- **Native Windows frame** (resize, snap, taskbar). Everything inside the frame is custom drawn.
- **15px type floor** for anything you must read. Title 22px semibold, headings 18px, small labels 13px
  only for kicker captions. Font: Segoe UI Variable Text, fallback Segoe UI.
- Shape: 12px cards, 8px controls, 20px page padding, 360px left rail, 38px controls, 40px rows,
  32px chips.
- Every interactive control has a visible focus ring (thicker in High Contrast).
- Motion is 140–200ms ease-out and never required. It turns off when Windows "Show animations" is off.
- Layout: header (icon with gold halo, title, version pill, subtitle, theme dropdown,
  Help menu) → left rail card (Loaded Characters, Filters) + results card → status strip.
- Loaded Characters are **equal-width chips in a 3-column grid**, so names line up and every character
  is always visible (never a scrolling list). Chip text is left-aligned and long names elide ("…").
  Character and location chips are 8px-radius tiles, not pills. A chip shows a check when included and an empty ring when hidden, so state
  never relies on color alone. Click or Space toggles; right-click or the Menu key offers
  "Show only {name}", "Show all characters", and "Remove {name}"; Delete removes.
  Server, persona class, files (inventory / house), and item count are in the tooltip.
  The empty roster is a dashed well.
- The **Loaded Characters** header (chevron, title, count) expands and collapses the section.
  Collapsed, it shows one summary line ("All 12 characters shown" or "3 of 12 characters shown",
  amber filter icon when some are hidden) that also expands on click; chips, Clear, and the Add buttons
  hide (Ctrl+O / Ctrl+Shift+O still work). The choice is saved (`ui/rosterCollapsed`).
- With 12 characters the whole rail (chips and every filter) fits a 1400×880 window. The rail scrolls
  only when it cannot fit (many more characters or a short window).
- Results: virtualized table, sticky sortable header, zebra rows, hover and selection,
  link-styled IDs, keyboard navigation.
- Designed empty states: no files loaded, no matches.
- Status strip: "7 files loaded · 3,861 results" with a green dot when healthy, amber when files were skipped
  or unreadable lines were ignored (both counts are spelled out in the text).
- Help (How to use, Themes, Check for updates, About) are custom cards over a dim scrim. The card body scrolls on short windows.
- **Help → Online guide (wiki)** opens `https://github.com/Neclub/eq-inventory-search/wiki` in the
  browser. The wiki's source pages live in `wiki/` in this repo; when app behavior changes, update the
  matching wiki page and push it to the GitHub wiki repo (`eq-inventory-search.wiki.git`).
  The wiki's pictures are in `wiki/images/` (push that folder too). `tools/wiki_images/` remakes them:
  `capture_screens.ps1` takes real-app screenshots of made-up characters (capture mode, never real inventories),
  and `render_illustrations.ps1` draws the diagrams from the HTML in `tools/wiki_images/illustrations/`
  (Night Ledger colors). Re-run both after a UI change.
- **How to use** starts with "Get your files out of EverQuest": the in-game commands
  `/outputfile inventory` and `/outputfile realestate`, each with its own **Copy** button (one command
  per button, because the game accepts one command at a time; the button reads "Copied" for ~2 seconds),
  the saved file names, and a tip to make a social hotkey for each command. Loading and searching follow.
- Icon: photorealistic wide, bulging brown leather backpack stuffed with fantasy gear (sword, crystal staff,
  scrolls, bow, potion, round shield) and a brass magnifying glass (a character's inventory, not a chest), transparent background, 16–256px in `app.ico`.

Keyboard: `Ctrl+F` search box, `Ctrl+O` add files, `Ctrl+Shift+O` add folder,
`F1` help.

## Themes

Ten themes, picked from the **theme dropdown** in the header (left of Help) or from
**Help → Themes**. Both show a swatch per theme and a check on the current one.
Only colors change, never layout or sizes
(except High Contrast's thicker focus ring). The choice is saved. All tokens live in `qml/Theme.qml`;
no component hard-codes a color.

| # | Theme | Feel |
|---|---|---|
| 1 | **Night Ledger** (default) | deep navy, blue actions, violet kickers |
| 2 | Ember Vault | warm charcoal, copper, gold |
| 3 | Ash | neutral gray, silver, one clear blue |
| 4 | Frost | blue-black, ice, pale cyan |
| 5 | Verdant | forest near-black, leaf green, mint |
| 6 | Royal | indigo, gold, lilac |
| 7 | Dusk Rose | plum, rose, blush |
| 8 | Parchment | light warm paper, ink, brown-gold |
| 9 | Daylight | light cool gray, near-black text, blue |
| 10 | **High Contrast** | black, white, yellow links and focus, thick focus ring |

A new theme must define every token, keep body text readable at 15px against its card color,
and keep links clearly different from normal text.

## Build, run, test

Needs Visual Studio 2022 (C++ workload), Qt 6.8 for MSVC 2022 64-bit
(default path `C:\Qt\6.8.3\msvc2022_64`, override with `QT_DIR`), and .NET SDK (for WiX Toolset v5,
auto-installed into `.tools\wix\` by `build.bat`).

```bat
build.bat          :: configure + Release build, then make the MSI installer in dist\
build.bat test     :: same, then run the parser tests
run_gui.bat        :: build, then run the staged app without installing
```

- The final product is one Windows Installer package: `dist\EQInventory-Setup-{version}.msi`
  (version from `project()` in `CMakeLists.txt`). `dist\` is wiped and holds only that file.
- The installer (`installer\EQInventory.wxs`, WiX v5) is **per-user, no admin prompt**: it installs
  to `%LOCALAPPDATA%\Programs\EQ Inventory Search`, adds a Start Menu shortcut (desktop shortcut
  optional, off by default), and registers in **Settings → Apps**. It uses pure Windows Installer UI
  tables and `mszip` compression (no `.exe` stub or custom-action DLLs) to avoid antivirus false positives.
  Keep its `UpgradeCode` unchanged so upgrades work.
  The progress window uses plain wording ("Installing…" or "Removing…" title, steps like "Copying files...",
  no file or folder details) via `ProgressText` entries; a new install step needs one too.
  The title is one label whose text (`ProgressTitle`) is set before the window opens. Never stack two
  labels in the same spot, and never mark installer labels `Transparent`: Windows Installer paints them on
  top of each other.
- `build\app\` is the staged app the installer packs: the exe, the Qt runtime (`windeployqt`), and the
  MSVC runtime DLLs copied app-local (no `vc_redist`, so no admin rights are ever needed).
  It is rebuilt on every build, so close a running copy of it before building.

- `parser_tests` (Qt Test) covers file names, all three dump blocks, real estate, malformed lines,
  newest-file-wins, the Windows-1252 fallback, and the update logic (version comparison, reading the GitHub
  release JSON, trusted installer URLs). Tests that need the private sample files skip
  when `Design INFO/` is absent.
- `icon_forge` regenerates the PNGs and `app.ico` from `assets/icon-source.jpg` (a photo on a flat pure-green
  background; the green is keyed out, the subject is centered, and `assets/icon-cutout.png` keeps the full-size
  transparent cutout). It also accepts an `.svg`; `assets/icon.svg` is the older drawn version, kept as a fallback.
  Run: `build\icon_forge.exe assets\icon-source.jpg assets` (Qt's `bin` folder on `PATH`), then `build.bat`.

## Repo

- `Design INFO/` (old screenshots, sample dumps, original notes) is never pushed; it is gitignored.
- `build/`, `dist/`, `.tools/`, and IDE folders are gitignored.
- `.cursor/rules/vision.mdc` makes every session read this file first.
