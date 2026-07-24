# Clayborn Idle Main - ultimate local setup
# 1) Init/update git submodules (optionally --remote for latest tips)
# 2) Sparse-checkout publishable folders only (cone mode = directories)
# 3) Verify Main mounts (res://core, res://ui, res://assetlib)
#
# Usage:
#   .\setup.ps1              # init + sparse + verify
#   .\setup.ps1 -PullLatest  # also submodule update --remote
#
# Child setup.bat scripts are for standalone clones of Core/UI/AssetLib.
# Main does not need them: sparse mounts already yield the correct res:// paths,
# and Core + AssetLib share this one Godot project (typed schemas resolve).

param(
    [switch]$PullLatest
)

$ErrorActionPreference = "Stop"
$Root = $PSScriptRoot
Set-Location $Root

function Assert-Git {
    if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
        Write-Error "git not found on PATH"
    }
}

function Ensure-Sparse([string]$RelPath, [string[]]$Dirs) {
    $abs = Join-Path $Root $RelPath
    $gitFile = Join-Path $abs ".git"
    $modDir = Join-Path $Root ".git\modules\$RelPath"
    if (-not (Test-Path $gitFile) -and -not (Test-Path $modDir)) {
        Write-Warning "Submodule missing: $RelPath - clone Main with --recurse-submodules."
        return
    }
    Push-Location $abs
    try {
        git sparse-checkout init --cone 2>$null | Out-Null
        # Cone mode only accepts directories (not setup.ps1 files)
        git sparse-checkout set @Dirs
        if ($LASTEXITCODE -ne 0) {
            Write-Error "sparse-checkout failed for $RelPath"
        }
        Write-Host "Sparse $RelPath => $($Dirs -join ', ')"
    } finally {
        Pop-Location
    }
}

function Assert-Dir([string]$Rel) {
    $p = Join-Path $Root $Rel
    if (-not (Test-Path $p)) {
        Write-Error "Missing mount after sparse-checkout: $Rel"
    }
    Write-Host "  OK $Rel"
}

Assert-Git

if (-not (Test-Path (Join-Path $Root ".gitmodules"))) {
    Write-Error "Not the Main repo root (missing .gitmodules): $Root"
}

Write-Host "=== Main submodule update ==="
git submodule sync --recursive
if ($PullLatest) {
    git submodule update --init --remote --recursive
} else {
    git submodule update --init --recursive
}

Write-Host "=== Sparse checkout ==="
Ensure-Sparse "core" @("features")
Ensure-Sparse "ui" @("features", "singleton", "assets")
Ensure-Sparse "assetlib" @("art", "gameplay")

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
Write-Host "  res://core/features  +  res://assetlib/...  share this project (AssetLib can see Core types)."
Write-Host ""
Write-Host "Standalone authoring: clone Core/UI/AssetLib fully and run their setup.bat"
Write-Host "  (recreates dev/ junctions; AssetLib also links sibling Core)."
