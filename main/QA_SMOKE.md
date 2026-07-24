# QA Smoke Path — Clayborn Idle Main

## Payload routing

UI side-bar buttons emit small string payloads (`payload_pressed`). Main's `SideBarNav` maps them:

| Payload | Action |
|---------|--------|
| mining / smithing / fishing / cooking / thief / thaumaturgy | SceneFactory skill scene |
| attack / strength / defence / vitality / dexterity | combat scene |
| quest / shop / bank | utility scenes |
| save / load / options | PopupIo |
| achievements / bestiary / alchemy / woodcutting / wishlist | stubs (warn only) |

UI panels (SideBar, InventoryPanel, Activities, PopupUi) are **instanced directly** in `main.tscn` — no runtime Host mounting.

## Smoke path

1. Boot `main/main.tscn` — side bar / inventory / activity / popup present
2. Click Mining payload → gathering presenter opens in Content
3. Smith / equip / fight / bank / quest / save-load as before

## Prerequisites

- Submodule tips on `cursor/restore-archive-features-2e72`
- Do not run `./setup.sh` after bumping feature-branch gitlinks (it re-checks out recorded SHAs)
