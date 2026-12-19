# Updates

A moment after it opens, the app asks GitHub once, quietly, whether a newer version exists.

- **No newer version, or you are offline:** nothing is shown.
- **Newer version:** a card says which version is ready, with **Download and install** and **Not now**.
  **What's new** opens the release notes in your browser. **Not now** asks again next time you open the app.

![How the app updates itself: quiet check, you choose, download, updated](images/update-flow.png)

![The Update available card with What's new, Not now, and Download and install](images/app-update.png)

## Download and install

1. The installer downloads with a progress bar. **Cancel** stops it.
2. The file is checked against GitHub's published checksum. If it does not match, it is deleted and
   nothing is installed.
3. The app closes, Windows Installer upgrades it in place (no admin prompt), and the app opens again.

Your loaded files, hidden characters, and theme are kept. If you had a desktop shortcut, it stays.

## Check by hand

**Help → Check for updates** runs the same check any time and also tells you "You're up to date" or
what went wrong.

## Install by hand

Download the `.msi` from the
[latest release](https://github.com/Neclub/eq-offline-inventory-search/releases/latest) and run it.
See [Installing](Installing).
