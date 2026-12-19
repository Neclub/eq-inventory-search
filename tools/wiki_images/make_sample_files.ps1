# Makes small made-up EverQuest dump files for the wiki pictures.
# Fictional characters only, so no real inventory is ever shown on the public wiki.
# Usage: powershell -File tools\wiki_images\make_sample_files.ps1 -OutDir <folder>
param([string]$OutDir = "$env:TEMP\eq_wiki_sample")

$utf8 = New-Object System.Text.UTF8Encoding($false)
Remove-Item $OutDir -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory $OutDir | Out-Null

# file | location | item name | id | count | slots
$data = @'
Aldwyn_firiona-Inventory.txt|Charm|Scalewrought Warden's Charm|173738|1|6
Aldwyn_firiona-Inventory.txt|Head|Frostfire Cap of Shattered Dominion|175681|1|6
Aldwyn_firiona-Inventory.txt|Primary|Blade of the Silent Watch|175969|1|6
Aldwyn_firiona-Inventory.txt|Cloak|Cloak of Flames|20763|1|0
Aldwyn_firiona-Inventory.txt|General1|Large Backpack|32601|1|8
Aldwyn_firiona-Inventory.txt|General1-Slot1|Fine Steel Rapier|5504|1|0
Aldwyn_firiona-Inventory.txt|General1-Slot2|Spider Silk|13071|20|0
Aldwyn_firiona-Inventory.txt|General2|Pouch of Quellious|17884|1|10
Aldwyn_firiona-Inventory.txt|General2-Slot1|Cloak of the Fire Snail|175168|1|0
Aldwyn_firiona-Inventory.txt|Bank1|Bank Chest|32602|1|8
Aldwyn_firiona-Inventory.txt|Bank1-Slot1|Velium Shard|29016|12|0
Aldwyn_firiona-Inventory.txt|Bank1-Slot2|Fine Cloak|12345|1|0
Aldwyn_firiona-Inventory.txt|SharedBank1|Tinkered Charm of Storage|99012|1|0
Brindle_firiona-Inventory.txt|Charm|Mystic's Charm of Resonance|175177|1|0
Brindle_firiona-Inventory.txt|Ear|Fractured Tourmaline Earring|175715|1|0
Brindle_firiona-Inventory.txt|Primary|Arcane Staff of Resonant Fracture|175968|1|6
Brindle_firiona-Inventory.txt|Back|Cloak of the Wandering Mage|20800|1|0
Brindle_firiona-Inventory.txt|General1|Embroidered Pack|32603|1|8
Brindle_firiona-Inventory.txt|General1-Slot1|Cloak of Flames|20763|1|0
Brindle_firiona-Inventory.txt|General1-Slot2|Bone Chips|9811|40|0
Brindle_firiona-Inventory.txt|Bank1|Spell Component Box|32604|1|8
Brindle_firiona-Inventory.txt|Bank1-Slot1|Mana Crystal|14511|8|0
Brindle_firiona-Inventory.txt|SharedBank2|Leather Satchel|9987|1|4
Corvus_firiona-WAR-Inventory.txt|Charm|Warrior's Heirloom Charm|173001|1|0
Corvus_firiona-WAR-Inventory.txt|Chest|Plate Breastplate of the Vanguard|148001|1|0
Corvus_firiona-WAR-Inventory.txt|Primary|Fine Steel Rapier|5504|1|0
Corvus_firiona-WAR-Inventory.txt|Shield|Shield of the Iron Bulwark|160011|1|0
Corvus_firiona-WAR-Inventory.txt|General1|Bag of Holding|32605|1|8
Corvus_firiona-WAR-Inventory.txt|General1-Slot1|Fine Cloak|12345|1|0
Corvus_firiona-WAR-Inventory.txt|Bank1|Strongbox|32606|1|8
Corvus_firiona-WAR-Inventory.txt|Bank1-Slot1|Cloak of Flames|20763|3|0
Dessa_bristle-Inventory.txt|Charm|Pendant of Quiet Waters|150220|1|0
Dessa_bristle-Inventory.txt|Head|Hood of the Healer's Grace|150221|1|0
Dessa_bristle-Inventory.txt|General1|Traveler's Pack|32607|1|8
Dessa_bristle-Inventory.txt|General1-Slot1|Cloak of Flames|20763|1|0
Dessa_bristle-Inventory.txt|General1-Slot2|Water Flask|9001|6|0
Dessa_bristle-Inventory.txt|Bank1|Bank Chest|32602|1|8
Dessa_bristle-Inventory.txt|Bank1-Slot1|Velium Shard|29016|4|0
Dessa_bristle-Inventory.txt|Bank3|Cloak Rack|32610|1|8
Dessa_bristle-Inventory.txt|Bank3-Slot1|Fine Cloak|12345|2|0
Eryn_bristle-Inventory.txt|Charm|Ranger's Trailmark|171100|1|0
Eryn_bristle-Inventory.txt|Primary|Longbow of the Verdant Hunt|171101|1|0
Eryn_bristle-Inventory.txt|General1|Quiver of Plenty|32608|1|8
Eryn_bristle-Inventory.txt|General1-Slot1|Arrow Bundle|8801|200|0
Eryn_bristle-Inventory.txt|Bank1|Bank Chest|32602|1|8
Eryn_bristle-Inventory.txt|Bank1-Slot1|Spider Silk|13071|60|0
'@

$byFile = [ordered]@{}
foreach ($line in ($data -split "`r?`n")) {
    if (-not $line.Trim()) { continue }
    $p = $line.Split('|')
    if (-not $byFile.Contains($p[0])) { $byFile[$p[0]] = New-Object System.Collections.Generic.List[string] }
    $byFile[$p[0]].Add(($p[1..5] -join "`t"))
}

$keyRing = @{
    'Aldwyn_firiona-Inventory.txt'  = @("Mount`tPersonal Hemic Source`t163996`tSTAT", "Illusion`tAmulet of Necropotence`t11646", "Familiar`tCandlefolk Whistle`t153963")
    'Brindle_firiona-Inventory.txt' = @("Mount`tStriped Badger Whistle`t151225")
}

foreach ($file in $byFile.Keys) {
    $lines = @("Location`tName`tID`tCount`tSlots") + $byFile[$file]
    if ($keyRing.ContainsKey($file)) { $lines += "KeyRing`tName`tID`t"; $lines += $keyRing[$file] }
    [IO.File]::WriteAllLines((Join-Path $OutDir $file), $lines, $utf8)
}

$house = @(
    "RealEstateLocation`tRealEstateName`tItemName`tItemOwner`tStatus`tID`tCount",
    "Neighborhood`tWillow Bridge Woods, 102 Brimming Heights`tHermit's Hideaway`tAldwyn`tPlaced`t54999`t1",
    "Neighborhood`tWillow Bridge Woods, 102 Brimming Heights`tCloak of Flames Display Stand`tAldwyn`tPlaced`t52096`t1"
)
[IO.File]::WriteAllLines((Join-Path $OutDir 'Aldwyn_firiona-RealEstate.txt'), $house, $utf8)

Get-ChildItem $OutDir | Select-Object Name, Length
