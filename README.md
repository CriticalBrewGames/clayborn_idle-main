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

Linux / macOS / CI:

```bash
./setup.sh
# optional: ./setup.sh --pull-latest
```

Pull latest submodule tips (Windows):

```powershell
.\setup.ps1 -PullLatest
```

Then open root **`project.godot`** (ClaybornIdleMain).

`setup.bat` / `setup.sh` will:

1. `git submodule update --init`
2. Sparse-checkout each child (cone mode — folders only)
3. Verify mounts exist under `core/`, `ui/`, `assetlib/`

## CI

GitHub Actions (`.github/workflows/main_ci.yml`) checks out public submodules recursively, runs `./setup.sh` (sparse mounts), headless Godot import, then the vendored GDScript linter.

## CD (itch.io HTML5)

`.github/workflows/cd_itch.yml` exports a Godot **Web** build and publishes it with [butler](https://itch.io/docs/butler/) whenever:

| Trigger | Submodules used |
|---------|-----------------|
| Push to `main` | Pinned SHAs from this repo |
| `repository_dispatch` (`child-main-updated`) | `./setup.sh --pull-latest` |
| Manual `workflow_dispatch` | Optional “pull latest children” |

### One-time setup

1. Create the itch.io project page (HTML5 / “This file will be played in the browser”).
2. Generate an itch API key: https://itch.io/user/settings/api-keys
3. In **this** repo → Settings → Secrets and variables → Actions:
   - Secret **`BUTLER_API_KEY`** = that API key
   - Variable **`ITCH_USER`** (default `criticalbrew` if unset)
   - Variable **`ITCH_GAME`** (default `clayborn-idle` if unset)
   - Optional variable **`ITCH_CHANNEL`** (default `html5`)
4. Target becomes `ITCH_USER/ITCH_GAME:ITCH_CHANNEL` (e.g. `criticalbrew/clayborn-idle:html5`).

Web export settings live in tracked `export_presets.cfg` (preset name **`Web`** → `build/web/index.html`).

### Child repos → kick Main CD

Copy `.github/child-workflows/notify-main-cd.yml` into each child as `.github/workflows/notify-main-cd.yml`, then add child secret **`MAIN_REPO_DISPATCH_TOKEN`**: a PAT / fine-grained token that can dispatch workflows on `CriticalBrewGames/clayborn_idle-main`.

Children:

- https://github.com/CriticalBrewGames/clayborn_idle-core
- https://github.com/CriticalBrewGames/clayborn_idle-ui
- https://github.com/CriticalBrewGames/clayborn_idle-assetlib

## Standalone child authoring

Clone Core / UI / AssetLib repos separately and run **their** `setup.bat` to rebuild `dev/` junctions.  
For AssetLib alone, also clone Core as a sibling (or pass `-CorePath`) so `res://core/features` exists in the AssetLib editor.

## Child repos

- https://github.com/CriticalBrewGames/clayborn_idle-core
- https://github.com/CriticalBrewGames/clayborn_idle-ui
- https://github.com/CriticalBrewGames/clayborn_idle-assetlib

When a child updates, bump the submodule pointer in Main and commit (or use `.\setup.ps1 -PullLatest` then commit the new SHAs).
