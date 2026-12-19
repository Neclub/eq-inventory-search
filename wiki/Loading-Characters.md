# Loading characters

## Add Folder (recommended)

Click **Add Folder** (or press **Ctrl+Shift+O**) and pick your EverQuest folder. The picker starts in
the last folder you used, or the default EverQuest folder if it exists.

- Only files directly in that folder are read, never subfolders.
- If a character has several inventory files, the **newest one** (by last-modified time) wins.
  The same goes for real-estate files.
- A character's inventory and real-estate files are merged into one character.
- A character with only a real-estate file still shows up.

![Which file is used: Add Folder keeps the newest, Add Files uses the one you pick](images/newest-file-wins.png)

A character is the **name + server**, ignoring upper and lower case. `Bob_firiona` and `bob_Firiona`
are the same character; `Bob_firiona` and `Bob_mischief` are two.

## Add Files

Click **Add Files** (or press **Ctrl+O**) to pick individual `*-Inventory.txt` or `*-RealEstate.txt`
files. A file you pick by hand **always replaces** what is loaded for that character, even if it is
older. Use this to look at an old snapshot on purpose.

## The character chips

Every loaded character is a chip in **Loaded Characters**. All of them are always visible in a tidy
grid, three to a row, so the names line up. A very long name is shortened with "…"; hover the chip
to see it in full.

- A **check** means the character's items are included in results. An **empty ring** means hidden.
- **Click** (or **Space**) toggles a chip.
- **Right-click** (or the **Menu** key) offers *Show only {name}*, *Show all characters*, and
  *Remove {name}*. **Delete** removes the selected chip.
- Hover a chip to see its server, persona class, which files are loaded, and item count.
- **Clear** removes every character.

![Five character chips, all included, each with a check](images/app-overview.png)

![A check means included, an empty ring means hidden; right-click for Show only, Show all, or Remove](images/chip-states.png)

![Right-click a chip and choose Show only: only Aldwyn's items are listed](images/app-only-one.png)

Click the **Loaded Characters** header to collapse the section to one summary line, such as
"3 of 12 characters shown". The app remembers whether it was collapsed.

![The Loaded Characters section collapsed to one summary line](images/app-collapsed.png)

## What is remembered

The loaded files, hidden characters, last folder, and theme are saved and restored the next time you
open the app. If a file has been moved or deleted since, it is skipped and counted in the status strip
at the bottom.
