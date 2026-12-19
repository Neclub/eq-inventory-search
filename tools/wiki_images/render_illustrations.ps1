# Renders each illustrations\*.html page to wiki\images\<name>.png with headless Chrome (2x for sharp text).
# Usage: powershell -File tools\wiki_images\render_illustrations.ps1 [name ...]
param([string[]]$Only)
$root = Resolve-Path "$PSScriptRoot\..\.."
$chrome = 'C:\Program Files\Google\Chrome\Application\chrome.exe'
$out = Join-Path $root 'wiki\images'
New-Item -ItemType Directory -Force $out | Out-Null
$Only = $Only | ForEach-Object { $_ -split ',' }
foreach ($page in Get-ChildItem "$PSScriptRoot\illustrations\*.html") {
    $name = $page.BaseName
    if ($Only -and $Only -notcontains $name) { continue }
    # Page height comes from the <body style height>; read it so the window matches.
    $h = 600
    if ((Get-Content $page.FullName -Raw) -match 'body\s*\{\s*height:\s*(\d+)px') { $h = [int]$Matches[1] }
    $png = Join-Path $out "$name.png"
    Remove-Item $png -ErrorAction SilentlyContinue
    & $chrome --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=2 `
        --window-size=1200,$h --screenshot="$png" ("file:///" + ($page.FullName -replace '\\','/')) 2>$null | Out-Null
    if (Test-Path $png) { "ok   $name.png" } else { "FAIL $name.png" }
}

