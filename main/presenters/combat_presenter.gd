## Wires Core CombatHandler + UI combat HUD, drops into DynamicInventoryStorage.
extends SceneBase
class_name CombatPresenter

const COMBAT_UI := preload("res://ui/features/combat/combat_scene.tscn")

var player_stat_manager: PlayerStatsManager
var player_resource_manager: IEntityResourceManager
var activity_manager: ActivityManager
var player_level_manager: PlayerSkillLevelManager
var quest_milestones: QuestMilestones
var monster_milestones: MonsterMilestones
var dynamic_inventory_storage: DynamicInventoryStorage
var effect_queue: EffectQueue
var effect_manager: EffectManager

var combat_handler: CombatHandler
var _ui: Control
var _mob_drop_view: InventoryView
var _current_monster: MonsterEntry


func _ready() -> void:
	scene_type = SceneType.COMBAT
	activity_type = ActivityManager.ActivityType.COMBAT
	_ui = COMBAT_UI.instantiate()
	add_child(_ui)
	_ensure_mob_drop_inventory()
	_try_build_handler()


func _ensure_mob_drop_inventory() -> void:
	# Prefer an InventoryView already in the combat UI named MobDrop.
	_mob_drop_view = _ui.find_child("MobDrop", true, false) as InventoryView
	if _mob_drop_view == null:
		var host := _ui.find_child("MobDropHost", true, false) as Control
		_mob_drop_view = InventoryView.new()
		_mob_drop_view.name = "MobDrop"
		var grid := GridInventory.new()
		grid.width = 6
		grid.height = 4
		_mob_drop_view.inventory = grid
		if host:
			host.add_child(_mob_drop_view)
		else:
			add_child(_mob_drop_view)


func _try_build_handler() -> void:
	# CombatHandler needs CombatEntity children — prefer scene-provided nodes.
	combat_handler = _ui.find_child("CombatHandler", true, false) as CombatHandler
	if combat_handler == null:
		combat_handler = CombatHandler.new()
		combat_handler.name = "CombatHandler"
		add_child(combat_handler)

	if combat_handler.has_signal("combat_started") and not combat_handler.combat_started.is_connected(_on_combat_started):
		combat_handler.combat_started.connect(_on_combat_started)
	if combat_handler.has_signal("combat_ended") and not combat_handler.combat_ended.is_connected(_on_combat_ended):
		combat_handler.combat_ended.connect(_on_combat_ended)
	if combat_handler.has_signal("enemy_died") and not combat_handler.enemy_died.is_connected(_on_enemy_died):
		combat_handler.enemy_died.connect(_on_enemy_died)

	var hud := _ui.find_child("CombatHudView", true, false)
	if hud == null:
		hud = _ui.find_child("CombatHud", true, false)
	if combat_handler and hud:
		_wire_hud(hud)


func _wire_hud(hud: Node) -> void:
	if combat_handler.has_signal("combat_started") and hud.has_method("_on_enemy_selected"):
		pass  # Presenter routes via _on_combat_started → HUD helpers
	if hud.has_signal("offensive_style_selected") and not hud.offensive_style_selected.is_connected(_on_offensive_style):
		hud.offensive_style_selected.connect(_on_offensive_style)
	if hud.has_signal("defensive_style_selected") and not hud.defensive_style_selected.is_connected(_on_defensive_style):
		hud.defensive_style_selected.connect(_on_defensive_style)


func initialize_dependencies(dependencies: Dictionary) -> void:
	player_stat_manager = dependencies.get("player_stat_manager")
	player_resource_manager = dependencies.get("resource_manager")
	activity_manager = dependencies.get("activity_manager")
	player_level_manager = dependencies.get("player_level_manager")
	quest_milestones = dependencies.get("quest_milestones")
	monster_milestones = dependencies.get("monster_milestones")
	dynamic_inventory_storage = dependencies.get("dynamic_inventory_storage")
	effect_queue = dependencies.get("effect_queue")
	effect_manager = dependencies.get("effect_manager")

	if dynamic_inventory_storage and _mob_drop_view:
		dynamic_inventory_storage.parse_inventory(_mob_drop_view)

	if player_stat_manager and combat_handler and combat_handler.has_method("set_player_data"):
		combat_handler.set_player_data(player_stat_manager.get_stats())
		if not player_stat_manager.stats_updated.is_connected(_on_player_stats):
			player_stat_manager.stats_updated.connect(_on_player_stats)

	if effect_manager and combat_handler and combat_handler.friendly_entity:
		effect_manager.set_combat_entity(combat_handler.friendly_entity)

	_populate_enemy_list()


func autostart(monster_id: String) -> void:
	is_node_processing = true
	if monster_milestones == null:
		return
	var monster = monster_milestones.get_monster_by_id(monster_id) if monster_milestones.has_method("get_monster_by_id") else null
	if monster and combat_handler:
		_current_monster = monster
		combat_handler.set_monster_data(monster)


func _populate_enemy_list() -> void:
	if monster_milestones == null or _ui == null:
		return
	var list := _ui.find_child("EnemyList", true, false)
	if list == null:
		return

	if list.has_method("populate"):
		var entries: Array = []
		for monster in monster_milestones.get_all_monster():
			if monster == null or not monster.load_as_content:
				continue
			var data = monster.monster_data
			if data == null:
				continue
			entries.append({
				"id": str(data.monster_id),
				"name": str(data.monster_name),
				"level": int(monster.level),
				"sprite": data.sprite if "sprite" in data else null,
				"locked": _is_monster_locked(monster),
			})
		entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return int(a.get("level", 0)) < int(b.get("level", 0))
		)
		list.populate(entries)

	if list.has_signal("enemy_selected") and not list.enemy_selected.is_connected(_on_enemy_selected):
		list.enemy_selected.connect(_on_enemy_selected)


func _is_monster_locked(monster: MonsterEntry) -> bool:
	## Unlock evaluation stays in Main; UI only receives a locked flag.
	if monster == null or monster.unlock_requirements == null:
		return false
	var reqs: CardUnlockRequirements = monster.unlock_requirements
	if player_level_manager:
		for skill_req in reqs.skill_lvls:
			if player_level_manager.get_skill_level(skill_req.skill_id) < skill_req.skill_lvl:
				return true
	if quest_milestones:
		var completed: Array = quest_milestones.get_completed_quests()
		for quest_id in reqs.quests_id:
			if quest_id not in completed:
				return true
	return false


func _on_enemy_selected(monster_id: String) -> void:
	if monster_milestones == null:
		return
	var monster_entry := monster_milestones.get_monster_by_id(monster_id)
	if monster_entry == null:
		return
	_current_monster = monster_entry
	if combat_handler:
		combat_handler.set_monster_data(monster_entry)


func _on_combat_started(monster_entry: MonsterEntry, entity: CombatEntity) -> void:
	is_node_processing = true
	_current_monster = monster_entry
	var hud := _find_hud()
	if hud and hud.has_method("set_enemy_display"):
		var tex: Texture2D = null
		if monster_entry.monster_data and "sprite" in monster_entry.monster_data:
			tex = monster_entry.monster_data.sprite
		hud.set_enemy_display(
			str(monster_entry.monster_data.monster_name) if monster_entry.monster_data else monster_entry.resource_name,
			tex,
			{},
			monster_entry.stats.damage_style if monster_entry.stats else 0,
			monster_entry.stats.defence_style if monster_entry.stats else 0
		)
	if hud and hud.has_method("set_enemy_hp") and entity:
		var stats = entity.get_stats() if entity.has_method("get_stats") else null
		var max_hp = stats.resources.get("hp", 0) if stats else 0
		hud.set_enemy_hp(max_hp, max_hp, true)

	if activity_manager:
		var stop_cmd := Callable(combat_handler, "stop_combat") if combat_handler else Callable()
		var combat_activity := CombatStrategy.new()
		combat_activity.initialize(
			{
				"stats": monster_entry.stats,
				"monster_data": monster_entry.monster_data,
				"entity_resource_manager": entity.entity_resource_manager if entity else null,
				"stop_command": stop_cmd,
			},
			"combat"
		)
		activity_manager.add_activity(combat_activity)


func _on_combat_ended() -> void:
	if activity_manager and activity_manager.has_typed_activity(ActivityManager.ActivityType.COMBAT):
		activity_manager.end_activity(ActivityManager.ActivityType.COMBAT)
	is_node_processing = false
	var hud := _find_hud()
	if hud and hud.has_method("hide_enemy"):
		hud.hide_enemy()
	emit_signal("destroy_request", self)


func _on_enemy_died() -> void:
	if monster_milestones and _current_monster:
		monster_milestones.monster_killed(_current_monster)
	_roll_drops()
	if dynamic_inventory_storage and _mob_drop_view:
		dynamic_inventory_storage.parse_inventory(_mob_drop_view)


func _roll_drops() -> void:
	if _current_monster == null or _mob_drop_view == null:
		return
	var table: Array = []
	if _current_monster.monster_data and "drop_table" in _current_monster.monster_data:
		table = _current_monster.monster_data.drop_table
	elif "drop_table" in _current_monster:
		table = _current_monster.drop_table
	if table.is_empty():
		return
	var drops: Array[ItemStack] = DropCalculator.drop_item(table)
	for stack in drops:
		_mob_drop_view.inventory.try_add_item(stack)


func _on_player_stats(stats: EntityStat) -> void:
	if combat_handler and combat_handler.has_method("set_player_data"):
		combat_handler.set_player_data(stats)


func _on_offensive_style(style: int) -> void:
	if player_stat_manager and player_stat_manager.stats:
		player_stat_manager.stats.damage_style = style
		player_stat_manager.stats_updated.emit(player_stat_manager.stats)


func _on_defensive_style(style: int) -> void:
	if player_stat_manager and player_stat_manager.stats:
		player_stat_manager.stats.defence_style = style
		player_stat_manager.stats_updated.emit(player_stat_manager.stats)


func _find_hud() -> Node:
	var hud := _ui.find_child("CombatHudView", true, false)
	if hud == null:
		hud = _ui.find_child("CombatHud", true, false)
	return hud
