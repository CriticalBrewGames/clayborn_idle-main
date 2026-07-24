# Clayborn Idle Main - ultimate local setup
# 1) Init/update git submodules (optionally --remote for latest tips)
# 2) Sparse-checkout publishable folders (+ setup scripts)
# 3) Run each submodule's setup.ps1 (verifies layout / Main-mode no-ops for junctions)
#
# Usage:
#   .\setup.ps1              # init + sparse + child setups
#   .\setup.ps1 -PullLatest  # also submodule update --remote
#
# Requires Git. Junctions for standalone child repos are created when you clone
# those repos fully and run their setup.bat - Main itself does not need junctions
# because sparse mounts already yield res://core, res://ui, res://assetlib.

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

function Ensure-Sparse([string]$RelPath, [string[]]$Paths) {
    $abs = Join-Path $Root $RelPath
    if (-not (Test-Path (Join-Path $abs ".git")) -and -not (Test-Path (Join-Path $Root ".git\modules\$RelPath"))) {
        Write-Warning "Submodule missing: $RelPath - run from a cloned Main with submodules."
        return
    }
    Push-Location $abs
    try {
        git sparse-checkout init --cone 2>$null
        # Always include setup scripts so Main can invoke them
        $setArgs = $Paths + @("setup.ps1", "setup.bat")
        git sparse-checkout set @setArgs
        Write-Host "Sparse $RelPath => $($setArgs -join ', ')"
    } finally {
        Pop-Location
    }
}

function Invoke-ChildSetup([string]$RelPath) {
    $script = Join-Path $Root "$RelPath\setup.ps1"
    if (-not (Test-Path $script)) {
        Write-Warning "No setup.ps1 in $RelPath (sparse may have omitted it - re-run this script)."
        return
    }
    Write-Host "--- $RelPath setup ---"
    & powershell -NoProfile -ExecutionPolicy Bypass -File $script
    if ($LASTEXITCODE -ne 0) {
        Write-Error "Child setup failed: $RelPath"
    }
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

Write-Host "=== Child setups ==="
Invoke-ChildSetup "core"
Invoke-ChildSetup "ui"
Invoke-ChildSetup "assetlib"

# Main already composes Core + AssetLib in one project:
#   res://core/features/...
#   res://assetlib/art|gameplay/...
Write-Host ""
Write-Host "Main setup OK."
Write-Host "  Open: $Root\project.godot  (ClaybornIdleMain)"
Write-Host "  Core + UI + AssetLib are in the same Godot project (AssetLib can see Core types)."
Write-Host ""
Write-Host "Standalone authoring (optional):"
Write-Host "  Clone child repos fully, then run their setup.bat to recreate dev/ junctions."
Write-Host "  AssetLib standalone also links sibling Core for editor types."
