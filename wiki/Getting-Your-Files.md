# Getting your files out of EverQuest

The app reads text files that EverQuest writes for you. Log in each character and type these commands
in the chat box, **one at a time** (send the first, then the second):

```
/outputfile inventory
/outputfile realestate
```

In the app, **Help → How to use** has a **Copy** button for each command. Copy, switch to the game,
and paste into the chat box with **Ctrl+V**.

![The How to use card with the two commands and a Copy button for each](images/app-help.png)

## Where the files go

They are saved in your EverQuest folder (usually
`C:\Users\Public\Daybreak Game Company\Installed Games\EverQuest`):

| File | Made by | Contains |
|---|---|---|
| `Name_server-Inventory.txt` | `/outputfile inventory` | worn gear, bags, bank, shared bank, key ring |
| `Name_server-RealEstate.txt` | `/outputfile realestate` | items in houses and other real estate |

Skip the second command if the character has no housing.

![How the file names are built: character, server, and what is inside](images/file-names.png)

Persona characters write `Name_server-CLASS-Inventory.txt` (for example `Bob_firiona-WAR-Inventory.txt`).
These load the same way.

## Make it one click: social hotkeys

1. In game, press **Ctrl+O** to open the Actions window and go to the **Socials** tab.
2. Right-click an empty social button.
3. Name it (for example `Inv`) and type `/outputfile inventory` on line 1.
4. Do the same for `/outputfile realestate` on a second social.
5. Drag each social onto a hotbar button.

![The five steps for making a social hotkey in game](images/social-hotkey.png)

Now each character is one or two clicks away from a fresh file.

## Keeping files fresh

The files are a snapshot. Run the commands again whenever a character's inventory changes, then load
the folder again in the app (see [Loading characters](Loading-Characters)).
