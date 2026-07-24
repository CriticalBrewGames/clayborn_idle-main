# Clayborn Idle (Main)

Shipping Godot **4.7** project. Child packages are git submodules with sparse checkout so Main only receives publishable folders (no nested `project.godot`, tests, or mocks).

| Mount | Sparse paths | `res://` |
|-------|--------------|----------|
| `core/` | `features/` | `res://core/features/...` |
| `ui/` | `features/`, `singleton/`, `assets/` | `res://ui/features/...` |
| `assetlib/` | `art/`, `gameplay/` | `res://assetlib/art/...` |

## Clone

```powershell
git clone --recurse-submodules https://github.com/CriticalBrewGames/clayborn_idle-main.git
cd clayborn_idle-main
git submodule foreach git sparse-checkout init --cone
cd core; git sparse-checkout set features; cd ..
cd ui; git sparse-checkout set features singleton assets; cd ..
cd assetlib; git sparse-checkout set art gameplay; cd ..
```

Open root `project.godot` (ClaybornIdleMain) in Godot 4.7.

## Child repos

- https://github.com/CriticalBrewGames/clayborn_idle-core
- https://github.com/CriticalBrewGames/clayborn_idle-ui
- https://github.com/CriticalBrewGames/clayborn_idle-assetlib

When a child repo updates, bump the submodule pointer in Main and commit.
