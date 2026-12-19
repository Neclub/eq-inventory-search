# Installing

1. Open the [latest release](https://github.com/Neclub/eq-offline-inventory-search/releases/latest).
2. Download `EQOfflineInventory-Setup-{version}.msi`.
3. Double-click it. It installs for your Windows user only, so there is **no admin prompt**.

The installer:

- puts the app in `%LOCALAPPDATA%\Programs\EQ Offline Inventory Search`,
- adds a **Start Menu** shortcut (a desktop shortcut is optional and off by default),
- registers the app in Windows **Settings → Apps**, where you can remove it.

Needs Windows 10 or 11 (64-bit). Nothing else to install.

The first time you open it, the app looks like this. Next, [get your files](Getting-Your-Files) out of EverQuest.

![The app on first launch, with no files loaded](images/app-empty.png)

## Windows SmartScreen

The installer is not code-signed, so Windows may show "Windows protected your PC" the first time.
Click **More info**, then **Run anyway**.

## Upgrading

Installing a newer `.msi` upgrades the app in place and keeps your loaded files and settings.
The app can also do this for you; see [Updates](Updates).
