# Takes the real-app screenshots for the wiki using the app's built-in capture mode (EQ_CAPTURE).
# Needs a built app (build.bat) and the made-up sample files from make_sample_files.ps1.
# Usage: powershell -File tools\wiki_images\capture_screens.ps1
$root = Resolve-Path "$PSScriptRoot\..\.."
$exe = Join-Path $root 'build\app\EQOfflineInventory.exe'
$out = Join-Path $root 'wiki\images'
$sample = "$env:TEMP\eq_wiki_sample"

& "$PSScriptRoot\make_sample_files.ps1" -OutDir $sample | Out-Null
New-Item -ItemType Directory -Force $out | Out-Null

function Shot([string]$name, [hashtable]$vars) {
    $all = @{ EQ_CAPTURE = (Join-Path $out $name) }
    foreach ($k in $vars.Keys) { $all[$k] = $vars[$k] }
    foreach ($k in $all.Keys) { Set-Item -Path "Env:$k" -Value $all[$k] }
    Start-Process -FilePath $exe -Wait
    foreach ($k in $all.Keys) { Remove-Item -Path "Env:$k" -ErrorAction SilentlyContinue }
    if (Test-Path (Join-Path $out $name)) { "ok   $name" } else { "FAIL $name" }
}

Shot 'app-empty.png'          @{}
Shot 'app-overview.png'       @{ EQ_CAPTURE_FOLDER = $sample }
Shot 'app-search-cloak.png'   @{ EQ_CAPTURE_FOLDER = $sample; EQ_CAPTURE_FILTER = 'cloak' }
Shot 'app-search-id.png'      @{ EQ_CAPTURE_FOLDER = $sample; EQ_CAPTURE_ID = '5504' }
Shot 'app-no-matches.png'     @{ EQ_CAPTURE_FOLDER = $sample; EQ_CAPTURE_FILTER = 'dragon' }
Shot 'app-collapsed.png'      @{ EQ_CAPTURE_FOLDER = $sample; EQ_CAPTURE_COLLAPSED = '1' }
Shot 'app-only-one.png'       @{ EQ_CAPTURE_FOLDER = $sample; EQ_CAPTURE_ONLY = '0'; EQ_CAPTURE_FILTER = 'cloak' }
Shot 'app-copy-name.png'      @{ EQ_CAPTURE_FOLDER = $sample; EQ_CAPTURE_FILTER = 'cloak'; EQ_CAPTURE_COPY = 'Cloak of Flames' }
Shot 'app-help.png'           @{ EQ_CAPTURE_FOLDER = $sample; EQ_CAPTURE_HELP = '1' }
Shot 'app-theme-picker.png'   @{ EQ_CAPTURE_FOLDER = $sample; EQ_CAPTURE_PICKER = '1'; EQ_CAPTURE_FILTER = 'cloak' }
Shot 'app-help-themes.png'    @{ EQ_CAPTURE_FOLDER = $sample; EQ_CAPTURE_MENU = '1'; EQ_CAPTURE_FILTER = 'cloak' }

# The update card needs GitHub; EQ_UPDATE_TEST_VERSION makes the app act like an older version.
Shot 'app-update.png' @{ EQ_CAPTURE_FOLDER = $sample; EQ_CAPTURE_FILTER = 'cloak'; EQ_CAPTURE_UPDATE = '1'; EQ_UPDATE_TEST_VERSION = '1.0.0' }

$themes = 'Night Ledger','Ember Vault','Ash','Frost','Verdant','Royal','Dusk Rose','Parchment','Daylight','High Contrast'
foreach ($t in $themes) {
    $slug = ($t.ToLower() -replace ' ', '-')
    Shot "theme-$slug.png" @{ EQ_CAPTURE_FOLDER = $sample; EQ_CAPTURE_FILTER = 'cloak'; EQ_CAPTURE_THEME = $t } '1'
}


