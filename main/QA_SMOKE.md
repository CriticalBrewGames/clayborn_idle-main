# QA Smoke Path — Clayborn Idle Main

## Payload routing

UI side-bar buttons emit small string payloads (`payload_pressed`). Main's `SideBarNav` is the front door:

| Payload | Action |
|---------|--------|
| mining / smithing / fishing / cooking / thief | `Router.navigate` → gathering/skill `Route` |
| attack / strength / defence / vitality / dexterity | combat route (aliases on `combat.tres`) |
| quest / shop / bank / bestiary | utility routes |
| sell | shop route alias |
| save / load / options / inventory / gear | PopupIo (not routed through content Router) |
| achievements / wishlist / alchemy / woodcutting / crafting / aviation / thaumaturgy / stats | stubs (warn only) |
| unknown id | `missing_page` fallback route |

Route table: `main/router/routes.tres` (ResourceGroup) → `main/router/routes/*.tres`.
Flow: `SideBarNav` → `Router` → `SceneFactory.open_scene` → `CacheManager` (content / cached hosts).

UI panels (SideBar, InventoryPanel, Activities, PopupUi) are **instanced directly** in `main.tscn` — no runtime Host mounting.

## Smoke path

1. Boot `main/main.tscn` — side bar / inventory / activity / popup present
2. Click Mining payload → gathering presenter opens in Content; activity HUD progress advances while crafting
3. Navigate away while mining processes → scene stays in `UI/Cached` (`KEEP_IF_PROCESSING`); return restores the same instance
4. Click a combat skill → EnemyList shows monsters; Fight starts combat (HP bars / attack timers tick; Escape ends)
5. Combat style buttons (Attack/Strength/Defence/Agility) change stance; Drop button toggles MobDropHost loot panel
6. Shop → Buy category stock exchanges gold for items; Sell income/outcome grids inject via `InventoryInjector` + WyvenboxTemplate
7. Bank → `BANK_INVENTORY_GRID` template receives a grid InventoryView through the same injector
8. Smithing specials → combinator/discovery slots use `InventoryInjector.inject_slot` into UI `get_slot_host` panels
9. Bestiary → entries from MonsterMilestones with live kill counts (`forrest_bug`, `cave_rat`, …)
10. Quest / save-load as before (load purges CacheManager then `Router.navigate(activity, content_id)`)

## Known stubs / previews

- **Thaumaturgy**: no skill-bar button; payload stubbed (placeholder scene not registered as a route)
- **Alchemy / woodcutting / achievements / wishlist / crafting / aviation**: warn-only stubs
- **Aviation UI**: present under `ui/features/aviation/` for preview only — no Main route

## Prerequisites

- Initialize submodules (`./setup.sh`) so `core/`, `ui/`, `assetlib/` mounts resolve
- Run `git lfs pull` in AssetLib (at least `art/monsters/**`) so combat sprites are real binaries
- Do not run `./setup.sh` after bumping feature-branch gitlinks (it re-checks out recorded SHAs)
