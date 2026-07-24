# QA Smoke Path — Clayborn Idle Main (archive feature parity wiring)

This checklist covers the gather → smith → equip → fight → loot → bank → quest → save loop after Phases 2–8 wiring.

## Prerequisites

- Submodules at restore tips: `assetlib` `bb54925`, `core` `eab7612`, `ui` `1dc3300`
- Do **not** run `./setup.sh` (it resets submodule SHAs)
- Open `res://main/main.tscn` as main scene

## Smoke path

1. **Boot**
   - Side bar, inventory panel, activity tracker, and popup host instantiate without script errors
   - Player bag (`PlayerInventory`) and equipment (`Equipments`) InventoryViews mount into the UI inventory panel

2. **Gather (mining)**
   - Click Mining on the side bar → `SceneFactory` opens mining presenter
   - Cards load from `assetlib/gameplay/groups/mining_group.tres`
   - Start a card → ActivityManager shows a crafting activity
   - On completion, ore appears in bag; XP updates on the side bar

3. **Smith**
   - Open Smithing → cards + combinator/discovery panels present
   - Discovery: place unfinished gear → Discover → finished item with rolled stats
   - Combinator: place two gear pieces → Combine → merged stats on output

4. **Equip**
   - Move gear into equipment slots
   - `MainInventories.item_added_to_player` → PlayerStatsManager + EffectManager update
   - Stat panel / effect icons reflect equipped mods

5. **Fight + loot**
   - Open Combat → select a monster
   - CombatHandler drives session; ActivityManager tracks combat
   - On enemy death: MonsterMilestones increments; DropCalculator rolls into `MobDrop`
   - DynamicInventoryStorage snapshots mob drop contents

6. **Bank**
   - Open Bank → `Bank` InventoryView registers with DynamicInventoryStorage
   - Move items bag ↔ bank; storage survives scene switch

7. **Quest**
   - Open Quest → quest cards from `quest_group.tres`
   - Start a quest → QuestSessionController / QuestKillTracker activity
   - Complete → QuestMilestones records completion

8. **Save / load / options**
   - Side bar utility / bottom buttons open popup Save / Load / Options
   - Save → IOGenerator gathers skills, inventories, bank, drops, quests, activities → JSON in popup
   - Load → applies inventories + milestones + skills; SceneFactory restarts activities
   - Options font slider → `main.set_font_multiplier`

## Known gaps (follow-ups)

- UI skill cards / combat HUD are thin Dictionary shells — polish visual binding and full CardController parity
- Skill tree host bridge persists via SkillTrees but does not yet aggregate node attributes into gathering bonuses
- Shop buy catalog pages not fully ported (sell gold calc is wired)
- CombatHandler entity scene graph may need a dedicated combat scene assembly if UI template lacks entity nodes
- Splash screen optional and not yet instanced
