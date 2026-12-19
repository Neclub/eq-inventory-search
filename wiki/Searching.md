# Searching

Results appear in a table with the columns **Character | Item Name | Qty | Location | Item ID**.
The table updates as you type.

## Filters

| Filter | How it works |
|---|---|
| **Item name** | Any part of the name, upper or lower case. `cloak` finds *Cloak of Flames* and *Fine Cloak*. Press **Ctrl+F** to jump here. |
| **Item ID** | Digits only, **exact** match. `1001` finds only item 1001. Works together with every other filter. |
| **Server** | One server, or All. |
| **Slot** | One top-level place: a worn slot (Charm, Head…), a bag (General 3), a bank slot (Bank12), Mount, and so on. Or All. |
| **Locations** | Chips for where an item is. See below. |

**Reset** puts every filter back to its default. **Find Items** runs the search again.

![Searching by Item ID: only item 5504 is shown](images/app-search-id.png)

## Location chips

![Which part of a dump file becomes which location chip](images/location-map.png)

| Chip | Covers | On by default |
|---|---|---|
| Equipped | worn slots | yes |
| Bags | `General 1`–`General 10` and everything inside them | yes |
| Bank | bank slots and their bags | yes |
| Shared Bank | shared bank slots (shown per character, not merged) | yes |
| Key Ring | mounts, illusions, familiars, and other key-ring items; the active one says *(active)* | yes |
| Real Estate | items in houses, from the real-estate file | yes |
| Gear list | a second listing of equipped gear and its augments | **no** |

The chips sit two to a row, with Gear list on its own row at the bottom.
Gear list is off by default because it repeats what is already under Equipped.

## Hiding characters

Click a character chip in **Loaded Characters** to hide or show their items. Right-click a chip for
*Show only {name}*. See [Loading characters](Loading-Characters).

## Sorting

Click a column header to sort by it; click again to reverse. The default is character, then item
name. Numbers sort naturally, so `Slot2` comes before `Slot10`.

## The status strip

The bottom line reads like "7 files loaded · 3,861 results".

- **Green dot**: everything loaded cleanly.
- **Amber dot**: some files were missing or unreadable lines were skipped. The text says how many.
  See [Troubleshooting](Troubleshooting).

## No results?

![The "No items match these filters" message with a Reset filters link](images/app-no-matches.png)

- Check the location chips: the item may be somewhere that is switched off.
- Check that the character is not hidden (empty ring on its chip).
- Clear the Item ID box, or press **Reset**.
