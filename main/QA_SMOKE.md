# QA Smoke Path — Clayborn Idle Main

## Payload routing

UI side-bar / inventory HUD buttons emit small `StringName` payloads (`payload_pressed`). Main's **GameShell** is the chrome front door:

| Payload | Action |
|---------|--------|
| mining / smithing / fishing / cooking / thief | `Router.navigate` → gathering/skill `Route` |
| attack / strength / defence / vitality / dexterity | combat route (aliases on `combat.tres`) |
| quest / shop / bank / bestiary | utility routes |
| sell | shop route alias |
| save / inventory / gear | PopupIo via `PopupLinks` allowlist on GameShell |
| load / options / achievements / wishlist / alchemy / woodcutting / crafting / aviation / thaumaturgy / stats | stubs (warn only) |
| unknown id | Router `UNKNOWN_PAYLOAD` warning |

Route table: `main/router/routes.tres` (ResourceGroup) → `main/router/routes/*.tres` (content only).

Chrome routes (not in the navigate table): `main/scenes/chrome/side_bar_route.tres`, `left_side_route.tres` — used by `SceneFactory.create_scene` when GameShell boots.

Flow: `GameShell` → `Router.navigate` / `ActionDispatcher.dispatch` → `SceneFactory.create_scene` → `CacheManager` (Content / Cached hosts under GameShell).

`ServiceRegistry` supplies deps for SceneFactory and ActionDispatcher. Content scenes emit `new_page_request` / `action_request`; Router binds both on create.

## Smoke path

1. Boot `main/main.tscn` — GameShell boots side bar + left HUD; inventory / activity / popup layer present
2. Click Mining payload → gathering presenter opens in Content; activity HUD progress advances while crafting
3. Navigate away while mining processes → scene stays in `GameShell/Cached` (`KEEP_IF_PROCESSING`); return restores the same instance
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

- Run `./setup.sh` (or `.\setup.bat`) so `core/`, `ui/`, `assetlib/` are cloned/linked and on latest `main`
- Run `git lfs pull` in AssetLib (at least `art/monsters/**`) so combat sprites are real binaries
