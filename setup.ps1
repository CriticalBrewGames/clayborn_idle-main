# Clayborn Idle Main — local child repo mounts (no git submodules).
# Clones or junctions Core / UI / AssetLib, always fetches latest, verifies res:// mounts.
#
# Usage:
#   .\setup.ps1           # clone/link + pull latest + verify
#   .\setup.ps1 -NoPull   # skip git pull
#
# Optional env: CLAYBORN_CORE_PATH, CLAYBORN_UI_PATH, CLAYBORN_ASSETLIB_PATH
# Sibling repos (..\clayborn_idle-core etc.) are preferred when present.

param(
    [switch]$NoPull
)

$ErrorActionPreference = "Stop"
$Root = $PSScriptRoot
Set-Location $Root

$RepoDefs = @(
    @{ Mount = "core";     Url = "https://github.com/CriticalBrewGames/clayborn_idle-core.git";     Sibling = "clayborn_idle-core";     Env = "CLAYBORN_CORE_PATH" },
    @{ Mount = "ui";       Url = "https://github.com/CriticalBrewGames/clayborn_idle-ui.git";       Sibling = "clayborn_idle-ui";       Env = "CLAYBORN_UI_PATH" },
    @{ Mount = "assetlib"; Url = "https://github.com/CriticalBrewGames/clayborn_idle-assetlib.git"; Sibling = "clayborn_idle-assetlib"; Env = "CLAYBORN_ASSETLIB_PATH" }
)

function Test-GitRepo([string]$Path) {
    if (-not (Test-Path $Path)) { return $false }
    return (Test-Path (Join-Path $Path ".git")) -or ((Get-Item $Path -Force).Attributes -band [IO.FileAttributes]::ReparsePoint)
}

function Update-Repo([string]$RepoPath) {
    Write-Host "  Updating $(Split-Path $RepoPath -Leaf) ..."
    Push-Location $RepoPath
    try {
        git fetch origin
        $branch = git symbolic-ref -q --short HEAD 2>$null
        if (-not $branch) {
            git checkout -B main origin/main 2>$null
            $branch = "main"
        }
        git pull --ff-only origin $branch
        if ($LASTEXITCODE -ne 0) {
            git pull --ff-only
        }
    } finally {
        Pop-Location
    }
}

function Resolve-RepoPath($Def) {
    $mountPath = Join-Path $Root $Def.Mount
    $siblingPath = Join-Path (Split-Path $Root -Parent) $Def.Sibling
    $external = [Environment]::GetEnvironmentVariable($Def.Env)

    if ($external -and (Test-GitRepo $external)) { return $external }
    if (Test-GitRepo $siblingPath) { return (Resolve-Path $siblingPath).Path }
    if (Test-GitRepo $mountPath) { return (Resolve-Path $mountPath).Path }
    return $null
}

function Ensure-JunctionMount([string]$MountPath, [string]$RepoPath) {
    if ($RepoPath -eq $MountPath) { return }

    $target = (Resolve-Path $RepoPath).Path
    if (Test-Path $MountPath) {
        $item = Get-Item $MountPath -Force
        if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) {
            $existing = $item.Target
            if ($existing -eq $target -or $existing -eq "$target\") { return }
            cmd /c "rmdir `"$MountPath`""
        } elseif ((Get-ChildItem $MountPath -Force | Measure-Object).Count -eq 0) {
            Remove-Item $MountPath -Force
        } else {
            Write-Warning "$MountPath exists and is not a junction; using in-place."
            return
        }
    }

    cmd /c "mklink /J `"$MountPath`" `"$target`""
    if ($LASTEXITCODE -ne 0) {
        Write-Error "mklink failed for $MountPath. Enable Developer Mode or run as Administrator."
    }
    Write-Host "  Junction $MountPath -> $target"
}

function Ensure-Repo($Def) {
    $mountPath = Join-Path $Root $Def.Mount
    $repoPath = Resolve-RepoPath $Def

    if (-not $repoPath) {
        Write-Host "=== Cloning $($Def.Mount) ==="
        git clone $Def.Url $mountPath
        if ($LASTEXITCODE -ne 0) { Write-Error "git clone failed for $($Def.Mount)" }
        $repoPath = (Resolve-Path $mountPath).Path
    } elseif (-not $NoPull) {
        Write-Host "=== Pull latest: $($Def.Mount) ==="
        Update-Repo $repoPath
    } else {
        Write-Host "=== Using existing: $($Def.Mount) (-NoPull) ==="
    }

    Ensure-JunctionMount $mountPath $repoPath
}

function Assert-Dir([string]$Rel) {
    $p = Join-Path $Root $Rel
    if (-not (Test-Path $p)) {
        Write-Error "Missing mount: $Rel"
    }
    Write-Host "  OK $Rel"
}

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Write-Error "git not found on PATH"
}

foreach ($def in $RepoDefs) {
    Ensure-Repo $def
}

Write-Host "=== Verify Main mounts ==="
Assert-Dir "core\features"
Assert-Dir "ui\features"
Assert-Dir "ui\singleton"
Assert-Dir "ui\assets"
Assert-Dir "assetlib\art"
Assert-Dir "assetlib\gameplay"

Write-Host ""
Write-Host "Main setup OK."
Write-Host "  Open: $Root\project.godot  (ClaybornIdleMain)"
Write-Host "  Child repos: local clones or sibling junctions; re-run setup to sync latest."
Write-Host ""
Write-Host "Standalone authoring: clone Core/UI/AssetLib and run their setup.bat (dev/ junctions)."
