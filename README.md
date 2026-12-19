# EQ Offline Inventory Search

Search every character's EverQuest inventory dumps offline, without logging each character in.
Load your EverQuest folder, type part of an item name, and see who has it and where.
## Requirements

- Windows 10 or 11
- Visual Studio 2022 with the "Desktop development with C++" workload
- Qt 6.8 for MSVC 2022 64-bit (Quick, Quick Controls 2, Concurrent, Svg).
  Default path is `C:\Qt\6.8.3\msvc2022_64`; set `QT_DIR` if yours is elsewhere.
- CMake 3.22+ and Ninja (on PATH, or in the local `.tools` venv)
- .NET SDK (`build.bat` automatically installs WiX Toolset v5 into `.tools\wix` to build the `.msi` installer)

## Build and install

```bat
build.bat
```

Every build produces one Windows Installer package in the `dist` folder, for example
`dist\EQOfflineInventory-Setup-3.1.0.msi`. It installs for your Windows user only
(no admin prompt), adds a Start Menu shortcut (desktop shortcut optional), and can be removed from
Windows **Settings → Apps**. `build.bat test` also runs the parser tests.

To try a build without installing it, run `run_gui.bat` (it starts `build\app\EQOfflineInventory.exe`).

## Using it

1. In EverQuest, type `/outputfile inventory` and then `/outputfile realestate` (one command at a time)
   on each character. **Help → How to use** has a Copy button for each, and a tip to make social hotkeys.
2. Click **Add Folder** and pick your EverQuest folder, or **Add Files** for single dumps.
3. Type in **Item name**, narrow with the server, slot, and location filters.
4. Click an **Item ID** (or double-click a row) to open the item on EQResource.
5. Click an **Item Name** to copy it, then paste it into the in-game search.

The full user guide is the [wiki](https://github.com/Neclub/eq-offline-inventory-search/wiki)
(also **Help → Online guide (wiki)** in the app). Its source pages are in [`wiki/`](wiki).

Pick from 10 color themes with the theme dropdown in the header (or **Help → Themes**).

## Updates

A moment after it opens, the app asks GitHub (once, quietly) whether a newer release exists. If one does,
it asks whether to download and install it. Say yes and it downloads the `.msi`, checks it against
GitHub's checksum, closes, upgrades in place, and opens again. Offline or no update: nothing is shown.
**Help → Check for updates** runs the same check on demand.

To publish an update: raise the version in `CMakeLists.txt`, run `build.bat`, then create a GitHub release
tagged `v{version}` (for example `v3.1.0`) and attach `dist\EQOfflineInventory-Setup-{version}.msi`.

## Project vision

See [`system.md`](system.md) for the rules this app follows: file handling, search behavior,
screen rules, and themes.
