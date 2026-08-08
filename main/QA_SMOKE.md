# QA Smoke Path — Clayborn Idle Main

## Payload routing

UI side-bar / inventory HUD buttons emit small `StringName` payloads (`payload_pressed`). Chrome SceneBases forward them as `new_page_request`; Router is the front door.

| Payload | Action |
|---------|--------|
| mining / smithing / fishing / cooking / thief | `Router.navigate` → gathering/skill `Route` |
| attack / strength / defence / vitality / dexterity | combat route (aliases on `combat.tres`) |
| quest / shop / bank / bestiary | utility routes |
| sell | shop route alias |
| save / inventory / gear | popup routes (`RouteType.POPUP`) → PopupIo |
| load / options / achievements / wishlist / alchemy / woodcutting / crafting / aviation / thaumaturgy / stats | unknown / stub (Router warns) |
| unknown id | Router `UNKNOWN_PAYLOAD` warning |

Route table: `main/router/routes.tres` → `main/router/routes/*.tres`.

Chrome routes (`RouteType.CHROME`, always kept) — packed presenter+UI, scene-only:
- `side_bar.tres` → `side_bar_chrome.tscn` (`SideBarScene` + `$SideBar` UI)
- `left_side.tres` → `left_side_chrome.tscn` (`LeftSideScene` + `$Side` UI)

Content routes (`RouteType.SCENE`) — packed presenter+UI the same way:
- gathering skills → `placeholders/{mining,smithing,fishing,cooking,thief}_scene.tscn` (`GatheringSkillPresenter` + `$SkillTemplate`)
- combat / quest / bank / bestiary / shop → matching packed scenes with typed UI children

Boot: GameShell registers `SideBarHost` / `SideHost` with Router, then `navigate(&"side_bar")` and `navigate(&"left_side")`. Content pages still use CacheManager Content / Cached hosts under GameShell.

Flow: chrome / content `new_page_request` → `Router.navigate` → `SceneFactory.create_scene` (deps from `ServiceRegistry`) → CacheManager (SCENE) or chrome host (CHROME) or PopupIo (POPUP). `action_request` → `ActionDispatcher`.

Hierarchy (packed when the pair is stable):
```
Host Control (layout slot)
└── InjectableScene / SceneBase (Node: DI + signals + logic)
    ├── UI Control (known child, known API)
    └── InventoryInjector (optional: auto-fills WyvenboxTemplates via InventoryMap)
```
Chrome (`SideBarScene` / `LeftSideScene` / `GameShell`) extends `InjectableScene` directly. Content presenters extend `SceneBase`. Typed `$` paths push DTOs into UI; PayloadButtons talk to InjectableScene — no `_ui` hunting / `has_method` / `mount_ui` for fixed pairs. Presenters never call inventory inject APIs — `InventoryInjector` owns mounting.

Popups (packed): `route.scene` → `main/popups/packed/*_popup_chrome.tscn` =
`PopupUi` → `PopupScene` (`InjectableScene`) → content. Routes also carry `popup_describer` (title/size/name/content) for metadata and runtime-assembly fallback. `PopupIoPresenter` injects `route.deps` into the InjectableScene layer.

## Smoke path

1. Boot `main/main.tscn` — side bar + left HUD appear via chrome routes; inventory / activity / popup layer present
2. Click Mining payload → gathering presenter opens in Content; activity HUD progress advances while crafting
3. Navigate away while mining processes → scene stays in `GameShell/Cached` (`KEEP_IF_PROCESSING`); return restores the same instance
4. Click a combat skill → EnemyList shows monsters; Fight starts combat (HP bars / attack timers tick; Escape ends)
5. Combat style buttons (Attack/Strength/Defence/Agility) change stance; Drop button toggles MobDropHost loot panel
6. Shop → Buy category stock exchanges gold for items; Sell income/outcome grids filled by scene `InventoryInjector` + `InventoryMap` into WyvenboxTemplates
7. Bank → `BANK_INVENTORY_GRID` filled by packed `InventoryInjector` (presenter only registers with DynamicInventoryStorage)
8. Smithing specials → packed combinator/discovery panels; slot hosts are WyvenboxTemplates filled by `InventoryInjector`
9. Bestiary → entries from MonsterMilestones with live kill counts (`forrest_bug`, `cave_rat`, …)
10. Quest / save-load as before (load purges CacheManager then `Router.navigate(activity, content_id)`)
11. Inventory / gear / save payloads open packed popups with InjectableScene injection + Route.popup_describer metadata (player bag/gear re-hosted by MainInventories — not auto-instantiated)

## Known stubs / previews

- **Thaumaturgy**: packed placeholder exists; no route / cards group yet (payload stubbed)
- **Alchemy / woodcutting / achievements / wishlist / crafting / aviation**: warn-only stubs
- **Aviation UI**: present under `ui/features/aviation/` for preview only — no Main route

## Prerequisites

- Run `./setup.sh` (or `.\setup.bat`) so `core/`, `ui/`, `assetlib/` are cloned/linked and on latest `main`
- Run `git lfs pull` in AssetLib (at least `art/monsters/**`) so combat sprites are real binaries
