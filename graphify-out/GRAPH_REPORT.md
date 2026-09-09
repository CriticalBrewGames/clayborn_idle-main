# Graph Report - clayborn_idle-main  (2026-09-09)

## Corpus Check
- 1020 files · ~600,750 words
- Verdict: corpus is large enough that graph structure adds value.

## Summary
- 2233 nodes · 4013 edges · 34 communities detected
- Extraction: 84% EXTRACTED · 16% INFERRED · 0% AMBIGUOUS · INFERRED: 651 edges (avg confidence: 0.8)
- Token cost: 0 input · 0 output

## Community Hubs (Navigation)
- [[_COMMUNITY_Community 0|Community 0]]
- [[_COMMUNITY_Community 1|Community 1]]
- [[_COMMUNITY_Community 2|Community 2]]
- [[_COMMUNITY_Community 3|Community 3]]
- [[_COMMUNITY_Community 4|Community 4]]
- [[_COMMUNITY_Community 5|Community 5]]
- [[_COMMUNITY_Community 6|Community 6]]
- [[_COMMUNITY_Community 7|Community 7]]
- [[_COMMUNITY_Community 8|Community 8]]
- [[_COMMUNITY_Community 9|Community 9]]
- [[_COMMUNITY_Community 10|Community 10]]
- [[_COMMUNITY_Community 11|Community 11]]
- [[_COMMUNITY_Community 12|Community 12]]
- [[_COMMUNITY_Community 13|Community 13]]
- [[_COMMUNITY_Community 14|Community 14]]
- [[_COMMUNITY_Community 15|Community 15]]
- [[_COMMUNITY_Community 16|Community 16]]
- [[_COMMUNITY_Community 17|Community 17]]
- [[_COMMUNITY_Community 18|Community 18]]
- [[_COMMUNITY_Community 19|Community 19]]
- [[_COMMUNITY_Community 20|Community 20]]
- [[_COMMUNITY_Community 21|Community 21]]
- [[_COMMUNITY_Community 22|Community 22]]
- [[_COMMUNITY_Community 23|Community 23]]
- [[_COMMUNITY_Community 24|Community 24]]
- [[_COMMUNITY_Community 25|Community 25]]
- [[_COMMUNITY_Community 26|Community 26]]
- [[_COMMUNITY_Community 27|Community 27]]
- [[_COMMUNITY_Community 28|Community 28]]
- [[_COMMUNITY_Community 29|Community 29]]
- [[_COMMUNITY_Community 30|Community 30]]
- [[_COMMUNITY_Community 34|Community 34]]
- [[_COMMUNITY_Community 35|Community 35]]
- [[_COMMUNITY_Community 36|Community 36]]

## God Nodes (most connected - your core abstractions)
1. `ok()` - 29 edges
2. `is_err()` - 27 edges
3. `UIUpdaterBreakpoint` - 26 edges
4. `publish()` - 22 edges
5. `err()` - 18 edges
6. `clear()` - 16 edges
7. `check_inventory()` - 15 edges
8. `_assemble_from_describer()` - 14 edges
9. `set_stats()` - 14 edges
10. `setup()` - 14 edges

## Surprising Connections (you probably didn't know these)
- `_apply_strength_delta()` --calls--> `set_stats()`  [INFERRED]
  assetlib/gameplay/behaviors/strenght_potion.gd → ui/dev/ui/features/inventory/widgets/stat_panel/stat_panel.gd
- `on_tick()` --calls--> `take_damage()`  [INFERRED]
  assetlib/gameplay/behaviors/test.gd → main/managers/interfaces/i_entity_resource_manager.gd
- `resolve_for_target()` --calls--> `set_target_entity()`  [INFERRED]
  main/managers/effect_queue.gd → assetlib/gameplay/schemas/active_effect.gd
- `to_display_data()` --calls--> `get_card_name()`  [INFERRED]
  main/adapters/crafting_card_display_mapper.gd → core/dev/mocks/base_card_data.gd
- `_on_damage_dealt()` --calls--> `take_damage()`  [INFERRED]
  core/dev/core/features/combat/controllers/combat_handler.gd → main/managers/interfaces/i_entity_resource_manager.gd

## Communities

### Community 0 - "Community 0"
Cohesion: 0.02
Nodes (128): Button, Control, _animate(), setup(), DamageNumber, get_bank_items(), get_mob_drop_items(), set_bank_items() (+120 more)

### Community 1 - "Community 1"
Cohesion: 0.02
Nodes (79): _apply_dependencies(), _find_injected(), _on_bank_changed(), _ready(), set_bonus_processor(), _apply_dependencies(), _build_specials(), _ready() (+71 more)

### Community 2 - "Community 2"
Cohesion: 0.04
Nodes (7): get_card_name(), BaseCardData, initialize(), CraftingCardData, get_description(), initialize(), QuestCardData

### Community 3 - "Community 3"
Cohesion: 0.02
Nodes (110): _bind_skill_card_signals(), complete_card(), get_card_data(), get_state_manager(), get_ui_manager(), _mount_item_previews(), _on_locked(), _on_skill_card_pressed() (+102 more)

### Community 4 - "Community 4"
Cohesion: 0.02
Nodes (37): _update_gui_bp(), _on_breakpoint_changed(), _ready(), _update_gui_bp(), _cleanup(), _exit_tree(), _ready(), get_group() (+29 more)

### Community 5 - "Community 5"
Cohesion: 0.03
Nodes (103): _aggregate_by_name(), append_attrib(), _deaggregate_by_name(), get_aggregated_attribs(), get_attribs(), remove_attrib(), attributes_changed(signal), ActiveAttributes (+95 more)

### Community 6 - "Community 6"
Cohesion: 0.03
Nodes (101): set_combat_state(), bind_bar(), _on_entity_died(), _on_entity_heal(), set_monster_data(), set_player_data(), combat_ended(signal), combat_started(signal) (+93 more)

### Community 7 - "Community 7"
Cohesion: 0.03
Nodes (77): expire(), _init(), _on_damage_dealt(), _on_damage_taken(), _on_heal(), process(), set_source_entity(), set_target_entity() (+69 more)

### Community 8 - "Community 8"
Cohesion: 0.05
Nodes (86): dispatch(), _load_actions(), _ready(), action_dispatched(signal), ActionDispatcher, _handle_fatal(), publish(), error_raised(signal) (+78 more)

### Community 9 - "Community 9"
Cohesion: 0.03
Nodes (51): bind_entry(), _bind_selected(), _ensure_wired(), _find_entry(), load_entries(), _on_enemy_selected(), _ready(), _refresh_bar() (+43 more)

### Community 10 - "Community 10"
Cohesion: 0.04
Nodes (63): _apply_display(), _apply_icon(), clear_activity(), set_activity(), set_activity_icon(), activity_cleared(signal), activity_set(signal), update_progress() (+55 more)

### Community 11 - "Community 11"
Cohesion: 0.04
Nodes (66): _ready(), _set_icon_content(), _apply_queued_update(), _ready(), _update_gui_dynamic(), _boot_chrome(), _chrome_scene(), get_inventory_hud() (+58 more)

### Community 12 - "Community 12"
Cohesion: 0.04
Nodes (26): AttributeTemplate, BestiaryMilestone, CardUnlockRequirements, CraftingMethods, DefensiveConfig, DeferredEffect, DropData, apply_bonus() (+18 more)

### Community 13 - "Community 13"
Cohesion: 0.04
Nodes (55): setup_locked_screen(), _award_xp(), _on_damage_taken(), CombatSkillLevelController, _on_discover_xp(), _get_level_progress(), _on_card_completed_xp(), _update_header() (+47 more)

### Community 14 - "Community 14"
Cohesion: 0.04
Nodes (28): _on_damage_dealt(), Effect, EffectBehaviorBase, _find_enemy_entity(), on_damage_dealt(), on_tick(), change_max_hp(), get_current_values() (+20 more)

### Community 15 - "Community 15"
Cohesion: 0.06
Nodes (31): calculate_level_from_xp(), get_total_xp_for_level(), get_xp_needed_for_next_level(), LevelMath, Skill, add_xp(), dump(), get_current_level() (+23 more)

### Community 16 - "Community 16"
Cohesion: 0.06
Nodes (41): BaseManager, populate(), _add_to_cache(), _connect_page_signals(), _disconnect_page_signals(), display_new_scene(), _find_cached_node(), _is_active_the_same_scene() (+33 more)

### Community 17 - "Community 17"
Cohesion: 0.05
Nodes (36): _connect_resource_manager_signals(), deal_damage(), get_stats(), _on_progressbar_timeout(), set_entity_resource_manager(), set_stats(), damage_dealt(signal), damage_taken(signal) (+28 more)

### Community 18 - "Community 18"
Cohesion: 0.06
Nodes (33): get_attack_timer_owner(), _ready(), _update_layout(), _get_fill_type_by_owner(), _update_gui_bp(), AttackTimerOwnerSelector, BoxContainer, stop_attack_progress() (+25 more)

### Community 19 - "Community 19"
Cohesion: 0.07
Nodes (34): close_popup(), _on_cancel_pressed(), _on_create_pressed(), _on_dimmer_input(), _on_name_changed(), open_popup(), _ready(), _refresh_create_enabled() (+26 more)

### Community 20 - "Community 20"
Cohesion: 0.06
Nodes (24): _init(), _to_string(), AppError, default_milestones(), from_milestones(), from_monster(), _style_label(), _apply_dependencies() (+16 more)

### Community 21 - "Community 21"
Cohesion: 0.11
Nodes (24): convert_resource_describer_to_item_stack(), extract_chances_from_describers(), populate_from_describers(), populate_inventory(), populate_miniature_container(), empty_inventory(signal), clear(), populate_from_describers() (+16 more)

### Community 22 - "Community 22"
Cohesion: 0.14
Nodes (22): get_stat(), modify_stat(), EntityStat, _connect(), _on_effect_applied_stats(), _on_effect_expired_stats(), _ready(), setup() (+14 more)

### Community 23 - "Community 23"
Cohesion: 0.13
Nodes (20): get_slot_host(), _on_discover_pressed(), _refresh_status(), set_slot_occupied(), set_status(), discover_pressed(signal), slot_changed(signal), status_message_changed(signal) (+12 more)

### Community 24 - "Community 24"
Cohesion: 0.24
Nodes (1): InventoryMap

### Community 25 - "Community 25"
Cohesion: 0.24
Nodes (5): cleanup(), kill_tracker_updated(signal), swap(), update_kill_count(), QuestStrategy

### Community 26 - "Community 26"
Cohesion: 0.22
Nodes (2): ActionDef, Snippet

### Community 27 - "Community 27"
Cohesion: 0.39
Nodes (6): get_current_breakpoint(), _init(), on_viewport_size_changed(), breakpoint_changed(signal), viewport_size_changed(signal), UIRules

### Community 28 - "Community 28"
Cohesion: 0.48
Nodes (5): Ensure-JunctionMount(), Ensure-Repo(), Resolve-RepoPath(), Test-GitRepo(), Update-Repo()

### Community 29 - "Community 29"
Cohesion: 0.6
Nodes (4): _format_attrib_names(), _refresh(), set_attributes(), RichTextLabel

### Community 30 - "Community 30"
Cohesion: 0.5
Nodes (1): New-Junction()

### Community 34 - "Community 34"
Cohesion: 1.0
Nodes (1): InventoryView

### Community 35 - "Community 35"
Cohesion: 1.0
Nodes (1): BreakpointsSchemas

### Community 36 - "Community 36"
Cohesion: 1.0
Nodes (1): ScaleRuleBook

## Knowledge Gaps
- **179 isolated node(s):** `ActiveEffect`, `effect_epxired(signal)`, `DefensiveConfig`, `DeferredEffect`, `Effect` (+174 more)
  These have ≤1 connection - possible missing edges or undocumented components.
- **Thin community `Community 24`** (11 nodes): `InventoryMap`, `inventory_map.gd`, `catalyst_input.tscn`, `gear_single_input.tscn`, `gear_single_output.tscn`, `live_grid_inventory.tscn`, `live_slot_inventory.tscn`, `player_equiptments.tscn`, `player_inventory.tscn`, `gear_slot_small.tres`, `gear_slot.tres`
  Too small to be a meaningful cluster - may be noise or needs more connections extracted.
- **Thin community `Community 26`** (9 nodes): `ActionDef`, `action_def.gd`, `heal.tres`, `snippet.gd`, `new_script.gd`, `Snippet`, `execute()`, `initialize_dependencies()`, `_require()`
  Too small to be a meaningful cluster - may be noise or needs more connections extracted.
- **Thin community `Community 30`** (4 nodes): `setup.ps1`, `New-Junction()`, `Resolve-CoreFeatures()`, `setup.ps1`
  Too small to be a meaningful cluster - may be noise or needs more connections extracted.
- **Thin community `Community 34`** (2 nodes): `InventoryView`, `inventory_view.gd`
  Too small to be a meaningful cluster - may be noise or needs more connections extracted.
- **Thin community `Community 35`** (2 nodes): `BreakpointsSchemas`, `breakpoints_schemas.gd`
  Too small to be a meaningful cluster - may be noise or needs more connections extracted.
- **Thin community `Community 36`** (2 nodes): `ScaleRuleBook`, `default_rulebook.gd`
  Too small to be a meaningful cluster - may be noise or needs more connections extracted.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `UIUpdaterBreakpoint` connect `Community 4` to `Community 0`, `Community 1`, `Community 18`, `Community 9`?**
  _High betweenness centrality (0.048) - this node is a cross-community bridge._
- **Why does `setup()` connect `Community 1` to `Community 0`, `Community 6`, `Community 11`, `Community 16`, `Community 19`?**
  _High betweenness centrality (0.030) - this node is a cross-community bridge._
- **Why does `set_stats()` connect `Community 0` to `Community 17`, `Community 6`?**
  _High betweenness centrality (0.025) - this node is a cross-community bridge._
- **Are the 27 inferred relationships involving `ok()` (e.g. with `add_results()` and `check_items_exist()`) actually correct?**
  _`ok()` has 27 INFERRED edges - model-reasoned connections that need verification._
- **Are the 25 inferred relationships involving `is_err()` (e.g. with `_can_card_start()` and `dispatch()`) actually correct?**
  _`is_err()` has 25 INFERRED edges - model-reasoned connections that need verification._
- **What connects `ActiveEffect`, `effect_epxired(signal)`, `DefensiveConfig` to the rest of the system?**
  _179 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Community 0` be split into smaller, more focused modules?**
  _Cohesion score 0.02 - nodes in this community are weakly interconnected._