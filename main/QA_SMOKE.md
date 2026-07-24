# QA Smoke Path — Clayborn Idle Main (archive feature parity wiring)

This checklist covers the gather → smith → equip → fight → loot → bank → quest → save loop after Phases 0–8 wiring.

## Prerequisites

- Submodules on `cursor/restore-archive-features-2e72` tips (assetlib path rewrite, core Skill ownership + smithing helpers, UI binding surfaces)
- Prefer `git submodule update` to recorded gitlinks; do **not** run `./setup.sh` after pointing at feature-branch tips (it re-checks out parent-recorded SHAs unless gitlinks are committed first)
- Sparse-checkout: `assetlib` → `art gameplay`, `core` → `features`, `ui` → `features singleton assets`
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
   - Discovery: place unfinished gear → Discover → finished item with rolled stats (`SmithingSpecials` in Core)
   - Combinator: place two gear pieces → Combine → merged stats on output

4. **Equip**
   - Move gear into equipment slots
   - `MainInventories.item_added_to_player` → PlayerStatsManager + EffectManager update
   - Stat panel / effect icons reflect equipped mods

5. **Fight + loot**
   - Open Combat (or Attack/Strength/Defence/Vitality/Dexterity) → select a monster
   - CombatHandler drives session; ActivityManager tracks combat
   - On enemy death: MonsterMilestones increments; DropCalculator rolls into `MobDrop`
   - DynamicInventoryStorage snapshots mob drop contents

6. **Bank / Shop**
   - Open Bank → `Bank` InventoryView registers with DynamicInventoryStorage
   - Open Shop → sell calc + buy stock host (`Shop` InventoryView)

7. **Quest**
   - Open Quest → quest cards from `quest_group.tres`
   - Start a quest → QuestSessionController / QuestKillTracker activity
   - Complete → QuestMilestones records completion

8. **Save / load / options**
   - Side bar utility / bottom buttons open popup Save / Load / Options
   - Save → IOGenerator gathers skills, inventories, bank, drops, quests, activities → JSON in popup
   - Load → applies inventories + milestones + skills; SceneFactory restarts activities
   - Options font slider → `main.set_font_multiplier`

9. **Skill trees / Thaumaturgy**
   - From a gathering skill, open skill tree host → spend points; attributes feed gathering bonuses
   - Thaumaturgy opens via SceneFactory mapping (spell content still thin vs archive)

## Known follow-ups

- Full CardController visual parity for skill/quest cards
- Shop buy catalog population (stock host exists; priced catalog pages not fully ported)
- Dedicated combat entity scene assembly if HUD template lacks entity nodes
- Splash screen optional and not instanced
- Alchemy / Woodcutting / Achievements remain archive stubs (out of parity scope)
