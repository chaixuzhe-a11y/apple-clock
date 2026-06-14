# Apple Clock Launcher
# Opens the clock in a frameless browser window (Edge/Chrome app mode)

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$clockPath = Join-Path $scriptDir "clock.html"
$clockUrl = "file:///" + ($clockPath -replace '\\', '/') -replace ' ', '%20'

# Find available browser for app mode
$browsers = @()
$edgePaths = @(
    "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe",
    "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe",
    "${env:LOCALAPPDATA}\Microsoft\Edge\Application\msedge.exe"
)
$chromePaths = @(
    "$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
    "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe",
    "${env:LOCALAPPDATA}\Google\Chrome\Application\chrome.exe"
)

$browserPath = $null
foreach ($p in ($edgePaths + $chromePaths)) {
    if (Test-Path $p) {
        $browserPath = $p
        break
    }
}

if (-not $browserPath) {
    Write-Host "No supported browser found. Opening in default browser..."
    Start-Process $clockPath
    exit
}

# Get screen dimensions via .NET
Add-Type -AssemblyName System.Windows.Forms
$screen = [System.Windows.Forms.Screen]::PrimaryScreen.WorkingArea

$windowWidth = 500
$windowHeight = 420
$x = $screen.Width - $windowWidth - 20
$y = 40

# Launch in frameless app mode
$args = @(
    "--app=$clockUrl",
    "--window-size=$windowWidth,$windowHeight",
    "--window-position=$x,$y",
    "--no-first-run",
    "--no-default-browser-check",
    "--disable-extensions",
    "--disable-sync",
    "--disable-background-mode",
    "--disable-features=TranslateUI"
)

Start-Process -FilePath $browserPath -ArgumentList $args
Write-Host "Apple Clock started at position ($x, $y)"
