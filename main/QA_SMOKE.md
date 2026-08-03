# QA Smoke Path — Clayborn Idle Main

## Payload routing

UI side-bar buttons emit small string payloads (`payload_pressed`). Main's `SideBarNav` maps them:

| Payload | Action |
|---------|--------|
| mining / smithing / fishing / cooking / thief | SceneFactory gathering/skill scene |
| attack / strength / defence / vitality / dexterity | combat scene (enemy list populated from MonsterMilestones) |
| quest / shop / bank / bestiary | utility scenes |
| save / load / options | PopupIo |
| achievements / wishlist / alchemy / woodcutting / crafting / aviation / thaumaturgy | stubs (warn only) |

UI panels (SideBar, InventoryPanel, Activities, PopupUi) are **instanced directly** in `main.tscn` — no runtime Host mounting.

## Smoke path

1. Boot `main/main.tscn` — side bar / inventory / activity / popup present
2. Click Mining payload → gathering presenter opens in Content; activity HUD progress advances while crafting
3. Click a combat skill → EnemyList shows monsters; Fight starts combat (HP bars / attack timers tick; Escape ends)
4. Combat style buttons (Attack/Strength/Defence/Agility) change stance; Drop button toggles MobDropHost loot panel
5. Shop → Buy category stock exchanges gold for items; Sell income/outcome grids inject via `InventoryInjector` + WyvenboxTemplate
6. Bank → `BANK_INVENTORY_GRID` template receives a grid InventoryView through the same injector
7. Smithing specials → combinator/discovery slots use `InventoryInjector.inject_slot` into UI `get_slot_host` panels
8. Bestiary → entries from MonsterMilestones with live kill counts (`forrest_bug`, `cave_rat`, …)
9. Quest / save-load as before

## Known stubs / previews

- **Thaumaturgy**: no skill-bar button; payload stubbed (empty placeholder scene remains in SceneFactory)
- **Alchemy / woodcutting / achievements / wishlist / crafting / aviation**: warn-only stubs
- **Aviation UI**: present under `ui/features/aviation/` for preview only — no Main route

## Prerequisites

- Initialize submodules (`./setup.sh`) so `core/`, `ui/`, `assetlib/` mounts resolve
- Run `git lfs pull` in AssetLib (at least `art/monsters/**`) so combat sprites are real binaries
- Do not run `./setup.sh` after bumping feature-branch gitlinks (it re-checks out recorded SHAs)
