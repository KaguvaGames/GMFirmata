# Build GMFirmata's demo for HTML5 with Igor and run its autotest in headless Edge, unattended (Windows).
#   powershell -ExecutionPolicy Bypass -File tools\web\run_web.ps1 [-Work C:\gmx\firmata\webwork] [-Project <folder of GMFirmata.yyp>] [-NoBuild]
# The page gets tools/web/mock_serial.js (a loopback Web Serial pair), and the
# log is <Work>\out\web_log.txt ("done pass=N fail=M" last).
param(
    [string]$Work = 'C:\gmx\firmata\webwork',
    [string]$Project = '',
    [int]$Seconds = 240,
    [switch]$NoBuild,
    [switch]$NoMock
)
$ErrorActionPreference = 'Continue'
$repo = (Resolve-Path "$PSScriptRoot\..\..").Path
if (-not $Project) { $Project = "$repo\source\GMFirmata_gml" }
$out = "$Work\out"; $site = "$Work\site"
New-Item -ItemType Directory -Force $Work, $out | Out-Null

if (-not $NoBuild) {
    $rtRoot = 'C:\ProgramData\GameMakerStudio2\Cache\runtimes'
    $rt = (Get-ChildItem $rtRoot -Directory -Filter 'runtime-*' | Sort-Object { [version]($_.Name -replace 'runtime-', '') } -Descending | Select-Object -First 1).FullName
    $igor = Join-Path $rt 'bin\igor\windows\x64\Igor.exe'
    $uf = Get-ChildItem "$env:APPDATA\GameMakerStudio2" -Directory | Where-Object { Test-Path (Join-Path $_.FullName 'licence.plist') } | Select-Object -First 1
    "runtime: $rt"
    $copy = "$Work\project"; $zip = "$Work\build\web.zip"
    Remove-Item -Recurse -Force "$Work\cache", "$Work\temp", "$Work\build", "$Work\html5game", $copy, $site -ErrorAction SilentlyContinue
    # Igor zips the whole folder the zip goes to: keep it apart from the cache
    New-Item -ItemType Directory -Force "$Work\build" | Out-Null
    robocopy $Project $copy /MIR /XF *.dll *.dylib *.so *.pdb /NFL /NDL /NJH /NJS /NP | Out-Null
    Push-Location $Work
    & $igor -j=4 "--project=$copy\GMFirmata.yyp" "--rp=$rt" "--uf=$($uf.FullName)" "--cache=$Work\cache" "--temp=$Work\temp" "--of=$zip" "--tf=$zip" -r=VM -- HTML5 zip *> "$out\igor_web.log"
    Pop-Location
    if (-not (Test-Path $zip)) { 'HTML5 COMPILE FAILED'; Select-String -Path "$out\igor_web.log" -Pattern 'error' | Select-Object -First 30 | ForEach-Object { $_.Line }; Get-Content "$out\igor_web.log" -Tail 25; exit 1 }
    'html5 build ok'
    Expand-Archive $zip -DestinationPath $site -Force
}
$index = Get-ChildItem $site -Recurse -Filter index.html | Select-Object -First 1
if (-not $index) { 'no index.html in the build'; exit 1 }
$root = $index.DirectoryName
Get-ChildItem $root -Recurse -Filter '*.js' | Where-Object { $_.Name -like 'GMFirmata*' -or $_.Name -like 'mock*' } | ForEach-Object { "  site: $($_.FullName.Substring($root.Length)) $($_.Length)" }
# The mock and the log forwarder go in before the game's own scripts
Copy-Item "$PSScriptRoot\mock_serial.js" "$root\mock_serial.js" -Force
$html = Get-Content $index.FullName -Raw
if ($html -notmatch 'mock_serial\.js') {
    $html = $html -replace '(?i)<head>', "<head>`r`n<script src=`"mock_serial.js`"></script>"
    Set-Content -Path $index.FullName -Value $html -Encoding utf8
}

# Server
$log = "$out\web_log.txt"
Remove-Item $log -ErrorAction SilentlyContinue
$ps = (Get-Command powershell).Source
$srv = Start-Process $ps -ArgumentList '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$PSScriptRoot\serve_test.ps1`"", '-Port', '18931', '-Root', "`"$root`"", '-Log', "`"$log`"" -PassThru -WindowStyle Hidden
Start-Sleep -Seconds 2

# Headless Edge with its own profile
$edge = 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe'
$prof = "$Work\edge_profile"
Remove-Item -Recurse -Force $prof -ErrorAction SilentlyContinue
$query = if ($NoMock) { 'firmata_autotest=1' } else { 'firmata_autotest=1&asio_mock_serial=1' }  # the HTML5 runner only reads name=value parameters
$url = "http://localhost:18931/index.html?$query"
"url: $url"
$browser = Start-Process $edge -ArgumentList '--headless=new', "--user-data-dir=`"$prof`"", '--no-first-run', '--autoplay-policy=no-user-gesture-required',
    '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--window-size=1280,720', '--enable-logging=stderr', '--v=0', $url -PassThru `
    -RedirectStandardError "$out\edge_stderr.txt" -RedirectStandardOutput "$out\edge_stdout.txt"

$t0 = Get-Date
while (((Get-Date) - $t0).TotalSeconds -lt $Seconds) {
    Start-Sleep -Seconds 2
    $done = $false
    try { $done = (Test-Path $log) -and (Select-String -Path $log -Pattern 'done pass=' -Quiet -ErrorAction Stop) } catch { }  # the server may be writing it
    if ($done) { break }
}
if (-not ((Test-Path $log) -and (Select-String -Path $log -Pattern 'done pass=' -Quiet))) { 'TIMEOUT (no "done" line)' }

Get-CimInstance Win32_Process -Filter "Name='msedge.exe'" | Where-Object { $_.CommandLine -like "*$prof*" } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
if ($srv -and -not $srv.HasExited) { Stop-Process -Id $srv.Id -Force -ErrorAction SilentlyContinue }
'---- web log'
if (Test-Path $log) { Get-Content $log | ForEach-Object { $_ -replace '^\[GMFirmata autotest\] ', '' } } else { '(empty)' }
'---- browser console (errors and GMFirmata lines)'
if (Test-Path "$out\edge_stderr.txt") { Select-String -Path "$out\edge_stderr.txt" -Pattern 'CONSOLE|Uncaught|ERROR' | Select-Object -First 40 | ForEach-Object { $_.Line } }
