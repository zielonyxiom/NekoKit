# ~ nekokit ~
#            z  z
#    /\_/\  z _____
#   ( -.- )__/     \   @Zielonyziomek
#    \_________)_)__)  NekoKit
#                      github.com/zielonyxiom/NekoKit
# ~ ~ ~
<#
  NekoKit setup for Windows.

  Look first, changes nothing:   powershell -ExecutionPolicy Bypass -File setup\setup-windows.ps1 -DryRun
  Install:                       powershell -ExecutionPolicy Bypass -File setup\setup-windows.ps1
  Everything without questions:  ... -Yes          Leave parts out: ... -Skip honcho,blender,repos

  It asks before each group. It never asks for passwords and never uploads anything.
#>
param(
    [switch]$DryRun,
    [switch]$Yes,
    [string[]]$Skip = @(),
    [string]$ToolsFolder = (Join-Path $HOME "RobloxTools")
)

$ErrorActionPreference = "Stop"
$kit = Split-Path -Parent $PSScriptRoot
$failed = New-Object System.Collections.Generic.List[string]
# "a,b" arrives as one text when the script is started with -File
$Skip = @($Skip | ForEach-Object { $_ -split "," } | ForEach-Object { $_.Trim().ToLower() } | Where-Object { $_ })

Write-Host @'

   /\_/\
  ( o.o )/    NekoKit setup
_/  >  <
'@ -ForegroundColor Cyan

function Have([string]$name) { return [bool](Get-Command $name -ErrorAction SilentlyContinue) }

function RefreshPath {
    if ($env:OS -ne "Windows_NT") { return }
    $machine = [Environment]::GetEnvironmentVariable("Path", "Machine")
    $user = [Environment]::GetEnvironmentVariable("Path", "User")
    $env:Path = "$machine;$user;$HOME\.rokit\bin"
}

function Run([string]$what, [scriptblock]$action) {
    if ($DryRun) { Write-Host "    would run: $what" -ForegroundColor DarkGray; return }
    Write-Host "    $what" -ForegroundColor Cyan
    try {
        $global:LASTEXITCODE = 0
        & $action
        if ($global:LASTEXITCODE -ne 0) { throw "exit code $global:LASTEXITCODE" }
    } catch {
        Write-Host "    did not work: $_" -ForegroundColor Yellow
        $failed.Add($what)
    }
}

function AskFor([string]$key, [string]$title, [string]$why) {
    if ($Skip -contains $key) { return $false }
    Write-Host ""
    Write-Host "== $title" -ForegroundColor Green
    Write-Host "   $why"
    if ($DryRun -or $Yes) { return $true }
    return ((Read-Host "   Install this? (y/n)") -match "^(y|yes)$")
}

function InstallApp([string]$command, [string]$id) {
    if (Have $command) { Write-Host "    $command is already here"; return }
    Run "winget install $id" { winget.exe install --id $id --exact --source winget --accept-package-agreements --accept-source-agreements }
    RefreshPath
}

if (-not $DryRun -and -not (Have "winget")) {
    Write-Host "winget is missing. Install 'App Installer' from the Microsoft Store, then start this again." -ForegroundColor Yellow
    exit 1
}

if (AskFor "base" "Basics" "git, Node.js, Python, FFmpeg. The kit and most tools need them.") {
    InstallApp "git" "Git.Git"
    InstallApp "node" "OpenJS.NodeJS.LTS"
    # Windows has a fake python.exe that only opens the Store, so ask for the version
    $python = $false
    if (Have "python") { try { $python = [bool]((& python --version 2>&1) -match "Python 3") } catch { $python = $false } }
    if ($python) { Write-Host "    python is already here" }
    else { Run "winget install Python.Python.3.12" { winget.exe install --id Python.Python.3.12 --exact --source winget --accept-package-agreements --accept-source-agreements }; RefreshPath }
    InstallApp "ffmpeg" "Gyan.FFmpeg"
    Run "python -m pip install Pillow numpy" { python -m pip install --quiet Pillow numpy }
}

if (AskFor "codex" "Codex" "The agent. Skipped if you have it.") {
    if (Have "codex") { Write-Host "    codex is already here" }
    else { Run "npm install -g @openai/codex" { npm install -g "@openai/codex" }; RefreshPath }
}

if (AskFor "rokit" "Rokit, Rojo and friends" "Rokit installs rojo, wally, stylua, selene, luau-lsp and lune in the versions your game asks for.") {
    if (Have "rokit") { Write-Host "    rokit is already here" }
    else {
        Run "Rokit installer from github.com/rojo-rbx/rokit" { Invoke-RestMethod "https://raw.githubusercontent.com/rojo-rbx/rokit/main/scripts/install.ps1" | Invoke-Expression }
        RefreshPath
    }
    Run "rokit install (in the kit's starter project)" { Push-Location (Join-Path $kit "base"); try { rokit install } finally { Pop-Location } }
    Run "rojo plugin install (Rojo's plugin for Studio)" { Push-Location (Join-Path $kit "base"); try { rojo plugin install } finally { Pop-Location } }
}

if (AskFor "studio" "Roblox Studio for Codex" "Roblox's official plugin source. You finish it inside Codex: /plugins, Roblox Studio, install, /new.") {
    Run "codex plugin marketplace add Roblox/roblox-studio-agent-plugin" { codex plugin marketplace add "Roblox/roblox-studio-agent-plugin" }
}

if (AskFor "modelkit" "ModelKit (BlockForge)" "Picture to block model. Goes to $ToolsFolder\modelkit and is added to Codex as MCP server.") {
    $target = Join-Path $ToolsFolder "modelkit"
    if (Test-Path $target) { Write-Host "    $target is already here" }
    else {
        Run "git clone zielonyxiom/modelkit" { New-Item -ItemType Directory -Force $ToolsFolder | Out-Null; git clone --depth 1 "https://github.com/zielonyxiom/modelkit.git" $target }
    }
    Run "npm install (in modelkit)" { Push-Location $target; try { npm install } finally { Pop-Location } }
    $server = Join-Path (Join-Path $target "mcp") "mcp-server.js"
    # "--" is quoted on purpose: PowerShell swallows a bare -- when codex is an npm script
    Run "codex mcp add modelkit" { codex mcp add modelkit "--" node $server }
}

if (AskFor "prepkit" "PrepKit by nyaridev" "Pixel fix for icons, equal loudness for sounds. Goes to $ToolsFolder\prepkit.") {
    $target = Join-Path $ToolsFolder "prepkit"
    if (Test-Path $target) { Write-Host "    $target is already here" }
    else { Run "git clone nyaridev/prepkit" { New-Item -ItemType Directory -Force $ToolsFolder | Out-Null; git clone --quiet --depth 1 "https://github.com/nyaridev/prepkit.git" $target } }
    Write-Host "    the window version: https://github.com/nyaridev/prepkit/releases"
}

if (AskFor "skills" "Two companion skills" "roblox-dev-skill (current engine facts) and game-design-studio (deep design). Copied to $HOME\.agents\skills.") {
    $home2 = Join-Path (Join-Path $HOME ".agents") "skills"
    foreach ($pair in @(@("roblox-dev-skill", "MSayib/roblox-dev-skill"), @("game-design-studio", "SaifMHAlrefay/game-design-studio"))) {
        $name = $pair[0]; $repo = $pair[1]
        $target = Join-Path $home2 $name
        if (Test-Path $target) { Write-Host "    $name is already here"; continue }
        Run "skill $name from github.com/$repo" {
            $source = Join-Path (Join-Path $ToolsFolder "repos") $name
            if (-not (Test-Path $source)) { git clone --quiet --depth 1 "https://github.com/$repo.git" $source }
            $skill = Get-ChildItem -Path $source -Recurse -Filter "SKILL.md" | Select-Object -First 1
            if (-not $skill) { throw "no SKILL.md found" }
            New-Item -ItemType Directory -Force $target | Out-Null
            Copy-Item -Path (Join-Path $skill.DirectoryName "SKILL.md") -Destination $target
            $refs = Join-Path $skill.DirectoryName "references"
            if (Test-Path $refs) { Copy-Item -Path $refs -Destination $target -Recurse }
            $license = Join-Path $source "LICENSE"
            if (Test-Path $license) { Copy-Item -Path $license -Destination $target }
        }
    }
}

if (AskFor "research" "Research and browser" "bloxscout (live game data) and Playwright (lets Codex look at web pages), both as MCP servers through npx.") {
    Run "codex mcp add bloxscout" { codex mcp add bloxscout "--" cmd.exe /c npx -y bloxscout-mcp }
    Run "codex mcp add playwright" { codex mcp add playwright "--" cmd.exe /c npx -y "@playwright/mcp@latest" }
}

if (AskFor "icons" "Icon plugin" "icon-design, for matching icon sets. Finish it in /plugins.") {
    Run "codex plugin marketplace add Jaksenc/icon-design" { codex plugin marketplace add "Jaksenc/icon-design" }
}

if (AskFor "honcho" "Honcho memory" "Codex remembers between sessions. It sends your chats to Honcho's cloud, so never paste passwords or keys into a chat.") {
    Run "npm install -g @honcho-ai/codex-honcho" { npm install -g "@honcho-ai/codex-honcho" }
    RefreshPath
    Run "codex-honcho install" { codex-honcho install }
    Write-Host "    afterwards, sign in yourself:  codex-honcho login"
}

if (AskFor "blender" "Blender" "For models built by script and for renders. About 1 GB.") {
    InstallApp "blender" "BlenderFoundation.Blender"
}

if (AskFor "repos" "All other repositories" "Clones 64 repositories to $ToolsFolder\repos, to read and learn from. Your game doesn't need them.") {
    $clone = Join-Path $PSScriptRoot "clone-repos.ps1"
    if ($DryRun) { & $clone -Folder (Join-Path $ToolsFolder "repos") -DryRun }
    else { & $clone -Folder (Join-Path $ToolsFolder "repos") }
}

Write-Host ""
if ($failed.Count -gt 0) {
    Write-Host "Did not work:" -ForegroundColor Yellow
    foreach ($f in $failed) { Write-Host "  - $f" }
    Write-Host "Close this window, open a new one and start the script again. What is there already is skipped."
}
if ($failed.Count -eq 0) {
    Write-Host @'
 /\_/\
( ^.^ )   done
 > ^ <
'@ -ForegroundColor Cyan
}
Write-Host "Next: open a new terminal, then"
Write-Host "  .\gamekit.cmd doctor                       check the tools"
Write-Host "  .\gamekit.cmd new ""My Game"" ..\MyGame      new game"
Write-Host "  .\gamekit.cmd add ..\ExistingGame          add the rules to a game you have"
