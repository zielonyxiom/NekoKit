# ~ prepkit ~
#            z  z
#    /\_/\  z _____
#   ( -.- )__/     \   @Zielonyziomek
#    \_________)_)__)  Roblox Prepkit
#                      github.com/zielonyxiom/roblox-prepkit
# ~ ~ ~
<#
  Clones the repositories from repos.txt, to read and learn from.
    powershell -ExecutionPolicy Bypass -File setup\clone-repos.ps1 [-Folder C:\path] [-Groups code,skills] [-DryRun]
  Don't copy them into a game. A game takes single libraries through Wally, with their license.
#>
param(
    [string]$Folder = (Join-Path (Join-Path $HOME "RobloxTools") "repos"),
    [string[]]$Groups = @(),
    [switch]$DryRun
)
$Groups = @($Groups | ForEach-Object { $_ -split "," } | ForEach-Object { $_.Trim().ToLower() } | Where-Object { $_ })
$ok = 0; $bad = @()
if (-not $DryRun) { New-Item -ItemType Directory -Force $Folder | Out-Null }
foreach ($line in Get-Content (Join-Path $PSScriptRoot "repos.txt")) {
    if ($line.StartsWith("#") -or -not $line.Trim()) { continue }
    $name, $repo, $license, $group, $what = $line.Split("|")
    # modelkit has its own step in setup-windows.ps1
    if ($group -eq "tool" -and $Groups.Count -eq 0) { continue }
    if ($Groups.Count -gt 0 -and $Groups -notcontains $group) { continue }
    $target = Join-Path $Folder $name
    if (Test-Path $target) { Write-Host "    here: $name"; $ok++; continue }
    if ($DryRun) { Write-Host "    would clone: $repo ($license)" -ForegroundColor DarkGray; $ok++; continue }
    git clone --quiet --depth 1 "https://github.com/$repo.git" $target
    if ($LASTEXITCODE -eq 0) { Write-Host "    cloned: $name"; $ok++ } else { $bad += $repo }
}
Write-Host "    $ok repositories, $($bad.Count) failed $($bad -join ', ')"
