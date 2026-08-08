## Hosts Core combat runtime and wires the packed UI combat shell into a fight loop.
## Packed as InjectableScene → $CombatUi (see placeholders/combat_scene.tscn).
extends SceneBase
class_name CombatPresenter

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
var player_entity: CombatEntity
var enemy_entity: CombatEntity
var skill_level_controller: CombatSkillLevelController

var _ui: Control
var _combat_ui: Control
var _hud: CombatHudView
var _layout: CombatLayoutProfile
var _mob_drop_view: InventoryView
var _current_monster: MonsterEntry
var _player_timeout: CombatAttackTimeoutAdapter
var _enemy_timeout: CombatAttackTimeoutAdapter


func _ready() -> void:
	scene_type = SceneType.COMBAT
	activity_type = ActivityManager.ActivityType.COMBAT
	_ui = get_node_or_null("CombatUi") as Control
	_combat_ui = _ui.find_child("CombatUi", true, false) as Control if _ui else null
	if _combat_ui == null:
		_combat_ui = _ui
	_ensure_mob_drop_inventory()
	_build_hud_binding()
	_build_runtime()
	_wire_escape_button()
	_wire_drop_button()
	_apply_dependencies()


func _ensure_mob_drop_inventory() -> void:
	_mob_drop_view = _ui.find_child("MobDrop", true, false) as InventoryView
	if _mob_drop_view != null:
		return

	var host := InventoryInjector.find_template(_ui, "COMBAT_MOB_DROP")
	if host == null:
		host = _ui.find_child("MobDropHost", true, false) as Control

	if host and InventoryInjector.is_injectable_host(host):
		_mob_drop_view = InventoryInjector.inject_grid(host, 6, 4, "MobDrop")
	elif host:
		_mob_drop_view = InventoryInjector.inject_slot(host as Control, "MobDrop", 6, 4)
	else:
		_mob_drop_view = InventoryView.new()
		_mob_drop_view.name = "MobDrop"
		var grid := GridInventory.new()
		grid.width = 6
		grid.height = 4
		_mob_drop_view.inventory = grid
		add_child(_mob_drop_view)


func _build_hud_binding() -> void:
	_layout = CombatLayoutProfile.new()
	_layout.name = "CombatLayoutProfile"

	var player_container := _combat_ui.find_child("CharacterContainer", true, false) as Control
	var enemy_container := _combat_ui.find_child("CharacterContainer2", true, false) as Control
	var timers := _combat_ui.find_child("AttackTimersCollection", true, false)

	if player_container:
		_layout.player_container = player_container
		_layout.player_hp_bar = player_container.find_child("PlayerHp", true, false) as ProgressBar
		_layout.player_sprite = player_container.find_child("Sprite", true, false) as TextureRect
		_layout.player_panel = player_container.find_child("CharacterCard", true, false) as Control
	var style_widget := player_container.find_child("CombatStyleWidget", true, false) as Control if player_container else null
	var offensive_grid: Node = null
	var defensive_grid: Node = null
	if style_widget:
		offensive_grid = style_widget.find_child("Offensive", true, false)
		defensive_grid = style_widget.find_child("Defensive", true, false)
	if enemy_container:
		_layout.enemy_container = enemy_container
		_layout.enemy_hp_bar = enemy_container.find_child("PlayerHp", true, false) as ProgressBar
		_layout.enemy_sprite = enemy_container.find_child("Sprite", true, false) as TextureRect
		_layout.enemy_panel = enemy_container.find_child("CharacterCard", true, false) as Control
		_layout.enemy_name = enemy_container.find_child("EntityName", true, false) as Label
		# Hide enemy style widget — styles are player-only.
		var enemy_style := enemy_container.find_child("CombatStyleWidget", true, false) as Control
		if enemy_style:
			enemy_style.visible = false
		_layout.enemy_container.visible = false

	if timers:
		var player_timer := timers.find_child("PlayerAttackTimer", true, false)
		var enemy_timer := timers.find_child("EnemyAttackTimer", true, false)
		if player_timer:
			_layout.player_attack_bar = player_timer.find_child("PlayerAttackBar", true, false) as ExtendedProgressBar
		if enemy_timer:
			_layout.enemy_attack_bar = enemy_timer.find_child("PlayerAttackBar", true, false) as ExtendedProgressBar
			_layout.enemy_attack_type = enemy_timer.find_child("OffensiveType", true, false)

	_combat_ui.add_child(_layout)

	_hud = CombatHudView.new()
	_hud.name = "CombatHudView"
	_hud.bind_layout(_layout)
	_combat_ui.add_child(_hud)
	if _hud.has_method("bind_style_grids"):
		_hud.bind_style_grids(offensive_grid, defensive_grid)

	if _hud.has_signal("offensive_style_selected") and not _hud.offensive_style_selected.is_connected(_on_offensive_style):
		_hud.offensive_style_selected.connect(_on_offensive_style)
	if _hud.has_signal("defensive_style_selected") and not _hud.defensive_style_selected.is_connected(_on_defensive_style):
		_hud.defensive_style_selected.connect(_on_defensive_style)


func _build_runtime() -> void:
	_player_timeout = CombatAttackTimeoutAdapter.new()
	_player_timeout.name = "PlayerAttackTimeout"
	add_child(_player_timeout)
	_player_timeout.bind_bar(_layout.player_attack_bar if _layout else null)

	_enemy_timeout = CombatAttackTimeoutAdapter.new()
	_enemy_timeout.name = "EnemyAttackTimeout"
	add_child(_enemy_timeout)
	_enemy_timeout.bind_bar(_layout.enemy_attack_bar if _layout else null)

	var runtime := CombatRuntimeFactory.create_runtime(self, _player_timeout, _enemy_timeout)
	player_entity = runtime["player"]
	enemy_entity = runtime["enemy"]
	combat_handler = runtime["handler"]
	skill_level_controller = runtime["xp"]

	combat_handler.combat_started.connect(_on_combat_started)
	combat_handler.combat_ended.connect(_on_combat_ended)
	combat_handler.enemy_died.connect(_on_enemy_died)

	player_entity.damage_taken.connect(_on_entity_damage_taken)
	enemy_entity.damage_taken.connect(_on_entity_damage_taken)
	player_entity.heal.connect(_on_entity_heal)
	enemy_entity.heal.connect(_on_entity_heal)
	player_entity.stats_changed.connect(_on_entity_stats_changed)
	enemy_entity.stats_changed.connect(_on_entity_stats_changed)

	if enemy_entity.has_signal("enemy_reseted"):
		enemy_entity.enemy_reseted.connect(_on_enemy_reseted)


func _wire_escape_button() -> void:
	var escape := _ui.find_child("EscapeButton", true, false) as BaseButton
	if escape and not escape.pressed.is_connected(_on_escape_pressed):
		escape.pressed.connect(_on_escape_pressed)


func _wire_drop_button() -> void:
	var drop := _ui.find_child("DropButton", true, false) as BaseButton
	if drop and not drop.pressed.is_connected(_on_drop_pressed):
		drop.pressed.connect(_on_drop_pressed)


func initialize_dependencies(dependencies: Dictionary) -> void:
	## Called before entering the tree; store only. Wiring runs from _ready via _apply_dependencies.
	player_stat_manager = dependencies.get("player_stat_manager")
	player_resource_manager = dependencies.get("resource_manager")
	activity_manager = dependencies.get("activity_manager")
	player_level_manager = dependencies.get("player_level_manager")
	quest_milestones = dependencies.get("quest_milestones")
	monster_milestones = dependencies.get("monster_milestones")
	dynamic_inventory_storage = dependencies.get("dynamic_inventory_storage")
	effect_queue = dependencies.get("effect_queue")
	effect_manager = dependencies.get("effect_manager")


func _apply_dependencies() -> void:
	if dynamic_inventory_storage and _mob_drop_view:
		dynamic_inventory_storage.parse_inventory(_mob_drop_view)

	if skill_level_controller and player_level_manager:
		skill_level_controller.initialize(player_level_manager)
		if player_entity and not player_entity.damage_taken.is_connected(skill_level_controller._on_damage_taken):
			player_entity.damage_taken.connect(skill_level_controller._on_damage_taken)
		if enemy_entity and not enemy_entity.damage_taken.is_connected(skill_level_controller._on_damage_taken):
			enemy_entity.damage_taken.connect(skill_level_controller._on_damage_taken)

	if player_entity and player_resource_manager:
		player_entity.set_entity_resource_manager(player_resource_manager, false)

	if player_stat_manager and combat_handler:
		var stats: EntityStat = player_stat_manager.get_stats()
		combat_handler.set_player_data(stats)
		if player_entity:
			player_entity.set_combat_style(stats.damage_style, stats.defence_style)
		if _hud and _hud.has_method("select_styles"):
			_hud.select_styles(int(stats.damage_style), int(stats.defence_style))
		if not player_stat_manager.stats_updated.is_connected(_on_player_stats):
			player_stat_manager.stats_updated.connect(_on_player_stats)
		_sync_player_hud(stats, true)

	if effect_manager and player_entity:
		effect_manager.set_combat_entity(player_entity)
	if effect_queue and enemy_entity and enemy_entity.has_method("set_effect_queue"):
		effect_queue.source_entity = player_entity
		enemy_entity.set_effect_queue(effect_queue)

	_populate_enemy_list()


func autostart(monster_id: String) -> void:
	is_node_processing = true
	if monster_milestones == null or combat_handler == null:
		return
	var monster = monster_milestones.get_monster_by_id(monster_id)
	if monster:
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
	if monster_milestones == null or combat_handler == null:
		return
	var monster_entry := monster_milestones.get_monster_by_id(monster_id)
	if monster_entry == null:
		return
	_current_monster = monster_entry
	combat_handler.set_monster_data(monster_entry)


func _on_combat_started(monster_entry: MonsterEntry, entity: CombatEntity) -> void:
	is_node_processing = true
	_current_monster = monster_entry

	if _hud and _hud.has_method("set_enemy_display") and monster_entry.monster_data:
		var tex: Texture2D = monster_entry.monster_data.sprite if "sprite" in monster_entry.monster_data else null
		var atk_style := 0
		var def_style := 0
		if monster_entry.stats:
			atk_style = int(monster_entry.stats.damage_style)
			def_style = int(monster_entry.stats.defence_style)
		_hud.set_enemy_display(
			str(monster_entry.monster_data.monster_name),
			tex,
			{},
			atk_style,
			def_style
		)

	if _hud and entity and entity.entity_resource_manager:
		var max_hp := int(entity.entity_resource_manager.max_hp)
		var cur_hp := int(entity.entity_resource_manager.current_hp)
		_hud.set_enemy_hp(cur_hp, max_hp, true)

	if activity_manager:
		var stop_cmd := Callable(combat_handler, "stop_combat")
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
	if _hud and _hud.has_method("hide_enemy"):
		_hud.hide_enemy()
	emit_signal("destroy_request", self)


func _on_enemy_died() -> void:
	if monster_milestones and _current_monster:
		monster_milestones.monster_killed(_current_monster)
	_roll_drops()
	if dynamic_inventory_storage and _mob_drop_view:
		dynamic_inventory_storage.parse_inventory(_mob_drop_view)


func _on_enemy_reseted(resource_manager: IEntityResourceManager) -> void:
	## Idle loop continues after a kill; refresh HUD + activity resource manager.
	if _hud and resource_manager:
		_hud.set_enemy_hp(int(resource_manager.current_hp), int(resource_manager.max_hp), true)
	if activity_manager and activity_manager.has_typed_activity(ActivityManager.ActivityType.COMBAT):
		var act = activity_manager.has_typed_activity(ActivityManager.ActivityType.COMBAT)
		if act and act.has_method("set_new_manager"):
			act.set_new_manager(resource_manager)


func _roll_drops() -> void:
	if _current_monster == null or _mob_drop_view == null or _mob_drop_view.inventory == null:
		return
	## local_drop_chance of 0 means "always attempt table" (legacy empty default).
	if _current_monster.local_drop_chance > 0.0 and randf() > _current_monster.local_drop_chance:
		return
	var table: Array[DropData] = _current_monster.drop_table
	if table.is_empty():
		return
	var drops: Array[ItemStack] = DropCalculator.drop_item(table)
	for stack in drops:
		_mob_drop_view.inventory.try_add_item(stack)


func _on_entity_damage_taken(combat_event: CombatEvent) -> void:
	if _hud == null or combat_event == null:
		return
	var is_player := combat_event.target == CombatEntity.EntityType.PLAYER
	if combat_event.is_evaded:
		_hud.show_damage(is_player, 0, true, false)
		return
	_hud.show_damage(is_player, int(combat_event.mitigated_amount), false, bool(combat_event.was_crit))


func _on_entity_heal(combat_event: CombatEvent) -> void:
	if _hud == null or combat_event == null:
		return
	var is_player := combat_event.target == CombatEntity.EntityType.PLAYER
	_hud.show_heal(is_player, int(combat_event.heal_amount))


func _on_entity_stats_changed(entity: CombatEntity, is_init: bool) -> void:
	if _hud == null or entity == null or entity.get_stats() == null:
		return
	var stats: EntityStat = entity.get_stats()
	var max_hp := int(stats.resources.get("hp", 0))
	var attack_speed := float(stats.utility.get("attack_speed", 1.0))
	var current_hp := max_hp
	if entity.entity_resource_manager:
		current_hp = int(entity.entity_resource_manager.current_hp)
	match entity.entity_type:
		CombatEntity.EntityType.PLAYER:
			_hud.set_player_hp(current_hp, max_hp, not is_init)
			_hud.set_player_attack_speed(attack_speed)
		CombatEntity.EntityType.ENEMY:
			_hud.set_enemy_hp(current_hp, max_hp, not is_init)
			_hud.set_enemy_attack_speed(attack_speed)


func _sync_player_hud(stats: EntityStat, reset: bool) -> void:
	if _hud == null or stats == null:
		return
	var max_hp := int(stats.resources.get("hp", 100))
	var cur := max_hp
	if player_resource_manager:
		cur = int(player_resource_manager.current_hp)
		max_hp = int(player_resource_manager.max_hp)
	_hud.set_player_hp(cur, max_hp, reset)
	_hud.set_player_attack_speed(float(stats.utility.get("attack_speed", 1.0)))


func _on_player_stats(stats: EntityStat) -> void:
	if combat_handler and combat_handler.has_method("set_player_data"):
		combat_handler.set_player_data(stats)
	if player_entity:
		player_entity.set_combat_style(stats.damage_style, stats.defence_style)
	_sync_player_hud(stats, false)


func _on_offensive_style(style: int) -> void:
	if player_stat_manager and player_stat_manager.stats:
		player_stat_manager.stats.damage_style = style
		player_stat_manager.stats_updated.emit(player_stat_manager.stats)
	if player_entity:
		player_entity.set_combat_style(style, player_entity.defensive_style)


func _on_defensive_style(style: int) -> void:
	if player_stat_manager and player_stat_manager.stats:
		player_stat_manager.stats.defence_style = style
		player_stat_manager.stats_updated.emit(player_stat_manager.stats)
	if player_entity:
		player_entity.set_combat_style(player_entity.offensive_style, style)


func _on_escape_pressed() -> void:
	if combat_handler:
		combat_handler.stop_combat()


func _on_drop_pressed() -> void:
	var host := _ui.find_child("MobDropHost", true, false) as Control
	if host == null:
		return
	host.visible = not host.visible
