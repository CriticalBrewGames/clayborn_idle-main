# Clayborn Idle (Main)

Shipping Godot **4.7** project. Child packages live as **local clones or sibling links** under `core/`, `ui/`, and `assetlib/` (gitignored — not submodules).

| Mount | Publishable folders | `res://` |
|-------|---------------------|----------|
| `core/` | `features/` | `res://core/features/...` |
| `ui/` | `features/`, `singleton/`, `assets/` | `res://ui/...` |
| `assetlib/` | `art/`, `gameplay/` | `res://assetlib/...` |

**In Main, Core and AssetLib share one Godot project**, so AssetLib schemas can resolve Core types without extra links.

## Setup (required after clone)

```powershell
git clone https://github.com/CriticalBrewGames/clayborn_idle-main.git
cd clayborn_idle-main
.\setup.bat
```

Linux / macOS / CI:

```bash
git clone https://github.com/CriticalBrewGames/clayborn_idle-main.git
cd clayborn_idle-main
./setup.sh
```

Then open root **`project.godot`** (ClaybornIdleMain).

`setup.bat` / `setup.sh` will:

1. Use sibling repos when present (`../clayborn_idle-core`, etc.) or clone into `core/`, `ui/`, `assetlib/`
2. **`git fetch` + pull latest** on each child (always sync — no lock file)
3. Verify mounts exist under `core/`, `ui/`, `assetlib/`

Skip pull when offline: `./setup.sh --no-pull` or `.\setup.ps1 -NoPull`

Override paths: `CLAYBORN_CORE_PATH`, `CLAYBORN_UI_PATH`, `CLAYBORN_ASSETLIB_PATH`

## CI

GitHub Actions checks out Main only, runs `./setup.sh` (clone + pull + verify), then headless Godot import and lint.

## Standalone child authoring

Clone Core / UI / AssetLib repos separately and run **their** `setup.bat` to rebuild `dev/` junctions.  
For AssetLib alone, also link Core so `res://core/features` exists in the AssetLib editor.

## Child repos

- https://github.com/CriticalBrewGames/clayborn_idle-core
- https://github.com/CriticalBrewGames/clayborn_idle-ui
- https://github.com/CriticalBrewGames/clayborn_idle-assetlib

Re-run setup after pulling Main to refresh child repos to latest `main`.
