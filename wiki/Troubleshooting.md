# Troubleshooting

## A character is missing

- Was the file made? Look in your EverQuest folder for `Name_server-Inventory.txt`. If it is not
  there, log in that character and run `/outputfile inventory`. See [Getting your files](Getting-Your-Files).
- Is it in a subfolder? **Add Folder** only reads the folder you pick, not folders inside it.
  Move the file up, or use **Add Files**.
- Was the file renamed? The name must stay `Name_server-Inventory.txt` (or
  `Name_server-CLASS-Inventory.txt`, or `Name_server-RealEstate.txt`).

## A character shows old items

Run `/outputfile inventory` again on that character, then **Add Folder** again. The newest file wins.
If you once picked an older file with **Add Files**, Add Folder still uses the newest one.

## An item is in the game but not in results

- Check the location chips in Filters. **Gear list** is off by default; the item may be under another
  chip that is switched off.
- Check that the character's chip has a check, not an empty ring.
- Clear the **Item ID** box, set Server and Slot to **All**, or press **Reset**.
- The file is a snapshot. If the item moved after you ran `/outputfile`, run it again.

## The status strip is amber

![A green status strip next to an amber one that lists skipped files and unreadable lines](images/status-strip.png)

- **"… files skipped"**: a file that was loaded last time has been moved or deleted. Load the folder
  again, or remove the character.
- **"… unreadable lines ignored"**: some lines in a file did not look like inventory rows. The rest of
  the file still loaded. Running `/outputfile` again usually fixes it.

## Windows says "Windows protected your PC"

The installer is not code-signed. Click **More info**, then **Run anyway**.

## The update failed

The app opens again on the old version. Try **Help → Check for updates** later, or download the
`.msi` from the [latest release](https://github.com/Neclub/eq-offline-inventory-search/releases/latest)
and run it.

## Still stuck?

Open an [issue on GitHub](https://github.com/Neclub/eq-offline-inventory-search/issues) with what you
tried and what you saw. Please do not attach your inventory files unless you are happy for them to be public.
