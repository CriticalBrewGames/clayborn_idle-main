# Graph Report - clayborn_idle-main  (2026-09-10)

## Corpus Check
- 6 files · ~3,288 words
- Verdict: corpus is large enough that graph structure adds value.

## Summary
- 732 nodes · 1252 edges · 43 communities (24 shown, 18 thin omitted)
- Extraction: 83% EXTRACTED · 17% INFERRED · 0% AMBIGUOUS · INFERRED: 217 edges (avg confidence: 0.8)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `0684c682`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- main_inventories.gd
- route.gd
- BaseCardData
- gathering_skill_presenter.gd
- popup_ui.gd
- skill_tree_bridge.gd
- combat_presenter.gd
- effect_manager.gd
- is_err
- Panel
- activity_hud.gd
- cache_manager.gd
- AttributeTemplate
- quest_presenter.gd
- i_entity_resource_manager.gd
- io_generator.gd
- injectable_scene.gd
- dynamic_inventory_storage.gd
- BoxContainer
- main.tscn
- bestiary_presenter.gd
- item_miniature_view.gd
- player_stats_manager.gd
- Node
- inventory_map.gd
- setup.sh
- snippet.gd
- QA Smoke Path — Clayborn Idle Main
- setup.ps1
- RichTextLabel
- README.md
- AGENTS.md
- Button
- Camera2D
- ColorRect
- Label
- MarginContainer
- Node2D
- PanelContainer
- PayloadButton
- ProgressBar
- TextureRect

## God Nodes (most connected - your core abstractions)
1. `is_err()` - 25 edges
2. `ok()` - 24 edges
3. `publish()` - 22 edges
4. `err()` - 16 edges
5. `check_inventory()` - 15 edges
6. `_assemble_from_describer()` - 14 edges
7. `_open_packed()` - 12 edges
8. `_inject_deps()` - 12 edges
9. `_navigate_to_scene()` - 12 edges
10. `navigate()` - 11 edges

## Surprising Connections (you probably didn't know these)
- `_to_string()` --calls--> `publish()`  [INFERRED]
  main/error_handling/app_error.gd → main/error_handling/error_bus.gd
- `get_monster_kill_amount()` --calls--> `from_milestones()`  [INFERRED]
  main/managers/monster_milestones.gd → main/presenters/bestiary_adapter.gd
- `add_activity()` --calls--> `_on_combat_started()`  [INFERRED]
  main/managers/activity_manager.gd → main/presenters/combat_presenter.gd
- `end_activity()` --calls--> `cleanup()`  [INFERRED]
  main/managers/activity_manager.gd → main/managers/interfaces/i_activity_strategy.gd
- `end_activity()` --calls--> `swap()`  [INFERRED]
  main/managers/activity_manager.gd → main/managers/interfaces/i_activity_strategy.gd

## Import Cycles
- None detected.

## Communities (43 total, 18 thin omitted)

### Community 0 - "main_inventories.gd"
Cohesion: 0.09
Nodes (16): _connect_effect_manager(), _connect_popup_io(), _effect_to_dict(), _ensure_views(), get_player_gears(), get_player_inventory(), _on_effect_applied(), _on_stats_updated() (+8 more)

### Community 1 - "route.gd"
Cohesion: 0.06
Nodes (16): _apply_dependencies(), _build_specials(), _ready(), _auto_inject_all(), _collect_templates(), _publish(), _ready(), _unwrap_scene() (+8 more)

### Community 3 - "gathering_skill_presenter.gd"
Cohesion: 0.07
Nodes (36): _bind_skill_card_signals(), complete_card(), _mount_item_previews(), _on_locked(), _on_skill_card_pressed(), _on_unlocked(), refresh_display(), reset_card() (+28 more)

### Community 4 - "popup_ui.gd"
Cohesion: 0.06
Nodes (20): DragAndDrop, threshold_reached(signal), _update_gui_bp(), _first_control_child(), get_mounted_ui(), _ready(), apply_describer(), apply_window() (+12 more)

### Community 5 - "skill_tree_bridge.gd"
Cohesion: 0.31
Nodes (10): _collect_attribs_from_nodes(), on_level_up(), _on_node_activated(), _on_node_deactivated(), _persist_and_emit(), _refresh_points_from_skill(), _restore_tree(), setup() (+2 more)

### Community 6 - "combat_presenter.gd"
Cohesion: 0.06
Nodes (34): _apply_dependencies(), _find_injected(), _on_bank_changed(), _ready(), bind_bar(), _apply_dependencies(), autostart(), _build_hud_binding() (+26 more)

### Community 7 - "effect_manager.gd"
Cohesion: 0.08
Nodes (27): AppErrorCodes, _add_effect_from_item(), apply_effect(), apply_effect_by_name(), _on_effect_expire(), _on_inventory_apply_effect(), _ready(), _remove_effect_from_item() (+19 more)

### Community 8 - "is_err"
Cohesion: 0.07
Nodes (74): dispatch(), _load_actions(), _ready(), action_dispatched(signal), ActionDispatcher, _handle_fatal(), publish(), error_raised(signal) (+66 more)

### Community 10 - "activity_hud.gd"
Cohesion: 0.09
Nodes (30): _apply_combat_progress(), _bind_combat_hp(), _connect(), _on_activity_ended(), _on_activity_started(), _on_activity_updated(), _on_combat_hp(), _on_combat_resource_manager_changed() (+22 more)

### Community 11 - "cache_manager.gd"
Cohesion: 0.06
Nodes (42): _add_to_cache(), _connect_page_signals(), _disconnect_page_signals(), display_new_scene(), _find_cached_node(), _is_active_the_same_scene(), _on_delayed_destroy_request(), _on_immediate_destroy_request() (+34 more)

### Community 13 - "quest_presenter.gd"
Cohesion: 0.07
Nodes (18): get_card_data(), autostart(), _apply_dependencies(), autostart(), _build_core(), initialize_dependencies(), _load_cards(), _on_kill_display_needed() (+10 more)

### Community 14 - "i_entity_resource_manager.gd"
Cohesion: 0.08
Nodes (15): get_current_values(), hp_changed(signal), mana_changed(signal), max_hp_changed(signal), rage_changed(signal), resource_depleted(signal), IEntityResourceManager, NPCResourceManager (+7 more)

### Community 15 - "io_generator.gd"
Cohesion: 0.27
Nodes (12): _gather_activitys(), _gather_completed_quests(), _gather_items_from_bank(), _gather_items_from_mob_drop(), _gather_monster_tracks(), _gather_player_gears(), _gather_player_inventory(), _gather_resources() (+4 more)

### Community 16 - "injectable_scene.gd"
Cohesion: 0.27
Nodes (9): Control, _on_payload_button_action(), _on_payload_button_request(), _ready(), send_action(), send_request(), action_request(signal), new_page_request(signal) (+1 more)

### Community 17 - "dynamic_inventory_storage.gd"
Cohesion: 0.22
Nodes (10): get_bank_items(), get_mob_drop_items(), set_bank_items(), set_mob_drop_items(), set_mob_drops_items(), DynamicInventoryStorage, load_data(), set_player_gears() (+2 more)

### Community 19 - "main.tscn"
Cohesion: 0.22
Nodes (4): get_monster_kill_amount(), get_records(), track_updated(signal), MonsterMilestones

### Community 20 - "bestiary_presenter.gd"
Cohesion: 0.09
Nodes (21): _to_string(), AppError, default_milestones(), from_milestones(), from_monster(), _style_label(), _apply_dependencies(), _on_track_updated() (+13 more)

### Community 21 - "item_miniature_view.gd"
Cohesion: 0.11
Nodes (25): convert_resource_describer_to_item_stack(), extract_chances_from_describers(), populate_from_describers(), populate_inventory(), populate_miniature_container(), empty_inventory(signal), HBoxContainer, clear() (+17 more)

### Community 22 - "player_stats_manager.gd"
Cohesion: 0.17
Nodes (19): _connect(), _on_effect_applied_stats(), _on_effect_expired_stats(), _ready(), setup(), InventoryWiringPresenter, _fetch_stat_bonuses(), _init_stats() (+11 more)

### Community 23 - "Node"
Cohesion: 0.06
Nodes (23): BaseManager, _relay_timeout(), timeout(signal), CombatAttackTimeoutAdapter, EntityWrapper, Node, _on_income_changed(), _recalculate_price() (+15 more)

### Community 25 - "setup.sh"
Cohesion: 0.46
Nodes (7): ensure_symlink_mount(), is_git_repo(), pull_latest(), resolve_repo_path(), setup.sh script, assert_dir(), ensure_repo()

### Community 27 - "QA Smoke Path — Clayborn Idle Main"
Cohesion: 0.33
Nodes (5): Known stubs / previews, Payload routing, Prerequisites, QA Smoke Path — Clayborn Idle Main, Smoke path

### Community 28 - "setup.ps1"
Cohesion: 0.48
Nodes (5): Ensure-JunctionMount(), Ensure-Repo(), Resolve-RepoPath(), Test-GitRepo(), Update-Repo()

### Community 30 - "README.md"
Cohesion: 0.40
Nodes (4): Child repos, CI, Setup (required after clone), Standalone child authoring

## Knowledge Gaps
- **90 isolated node(s):** `graphify`, `Setup (required after clone)`, `CI`, `Standalone child authoring`, `Child repos` (+85 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 219 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **18 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `fill_parent_rect()` connect `cache_manager.gd` to `injectable_scene.gd`, `is_err`, `quest_presenter.gd`?**
  _High betweenness centrality (0.040) - this node is a cross-community bridge._
- **Why does `_navigate_to_scene()` connect `is_err` to `cache_manager.gd`, `quest_presenter.gd`?**
  _High betweenness centrality (0.038) - this node is a cross-community bridge._
- **Why does `_navigate_to_chrome()` connect `is_err` to `cache_manager.gd`?**
  _High betweenness centrality (0.032) - this node is a cross-community bridge._
- **Are the 24 inferred relationships involving `is_err()` (e.g. with `add_results()` and `check_items_exist()`) actually correct?**
  _`is_err()` has 24 INFERRED edges - model-reasoned connections that need verification._
- **Are the 23 inferred relationships involving `ok()` (e.g. with `check_and_consume_resources()` and `check_and_remove_items()`) actually correct?**
  _`ok()` has 23 INFERRED edges - model-reasoned connections that need verification._
- **Are the 19 inferred relationships involving `publish()` (e.g. with `dispatch()` and `_load_actions()`) actually correct?**
  _`publish()` has 19 INFERRED edges - model-reasoned connections that need verification._
- **Are the 15 inferred relationships involving `err()` (e.g. with `dispatch()` and `_fail()`) actually correct?**
  _`err()` has 15 INFERRED edges - model-reasoned connections that need verification._