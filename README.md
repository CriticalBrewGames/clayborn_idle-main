# Clayborn Idle (Main)

Shipping Godot **4.7** project. Child packages are git submodules with sparse checkout (publishable folders only — no nested `project.godot` / tests / mocks).

| Mount | Sparse paths (directories only) | `res://` |
|-------|--------------------------------|----------|
| `core/` | `features/` | `res://core/features/...` |
| `ui/` | `features/`, `singleton/`, `assets/` | `res://ui/...` |
| `assetlib/` | `art/`, `gameplay/` | `res://assetlib/...` |

**In Main, Core and AssetLib share one Godot project**, so AssetLib schemas can resolve Core types without extra links (multi-module: AssetLib → Core editor dependency is satisfied here).

## Setup (required after clone)

```powershell
git clone --recurse-submodules https://github.com/CriticalBrewGames/clayborn_idle-main.git
cd clayborn_idle-main
.\setup.bat
```

Pull latest submodule tips:

```powershell
.\setup.ps1 -PullLatest
```

Then open root **`project.godot`** (ClaybornIdleMain).

`setup.bat` will:

1. `git submodule update --init`
2. Sparse-checkout each child (cone mode — folders only)
3. Verify mounts exist under `core/`, `ui/`, `assetlib/`

## Standalone child authoring

Clone Core / UI / AssetLib repos separately and run **their** `setup.bat` to rebuild `dev/` junctions.  
For AssetLib alone, also clone Core as a sibling (or pass `-CorePath`) so `res://core/features` exists in the AssetLib editor.

## Child repos

- https://github.com/CriticalBrewGames/clayborn_idle-core
- https://github.com/CriticalBrewGames/clayborn_idle-ui
- https://github.com/CriticalBrewGames/clayborn_idle-assetlib

When a child updates, bump the submodule pointer in Main and commit (or use `.\setup.ps1 -PullLatest` then commit the new SHAs).
