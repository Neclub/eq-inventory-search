# EQ Offline Inventory Search

Search every character's EverQuest inventory without logging each one in.
Load your EverQuest folder, type part of an item name, and see who has it and where.

It is a Windows desktop app for one person on their own PC. No accounts and no sign-in.
It is built to be easy to read, with large text, visible focus outlines, and ten color themes.

## What it does

- Reads the inventory and real estate dumps that EverQuest writes with `/outputfile inventory`
  and `/outputfile realestate`.
- Loads a whole folder at once (keeping the newest dump for each character) or individual files.
- Shows every item in one table: character, item name, quantity, location, and item ID.
- Finds items across worn gear, bags, bank, shared bank, key ring, and real estate.
- Remembers your loaded files, hidden characters, and theme between launches.

## Searching

- Type part of an item name, or an exact item ID, and results update as you type.
- Narrow by server, slot, or location, and show or hide individual characters.
- Click a column header to sort, and click again to reverse.
- Click an item name to copy it, so you can paste it into the in-game search.
- Click an item ID (or double-click a row) to open the item on EQResource in your browser.

## Updates

A moment after it opens, the app quietly checks GitHub for a newer release. If there is one, it asks
whether to download and install it. If you are offline or up to date, nothing is shown.
**Help → Check for updates** runs the check on demand.

## Help

**Help → How to use** explains how to get your files out of EverQuest. The full user guide is the
[wiki](https://github.com/Neclub/eq-offline-inventory-search/wiki).
