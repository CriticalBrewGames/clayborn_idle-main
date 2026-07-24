## Player bag + equipment host. Ports archive MainInventories onto UI panel + Wyvernbox views.
extends Node
class_name MainInventories

signal item_added_to_player(item_stack: ItemStack)
signal item_removed_to_player(item_stack: ItemStack)
signal heal(heal_amount: int)
signal apply_effect(effect_id: String)

const PANEL_SCENE := preload("res://ui/features/inventory/player_inventory_panel.tscn")
const BAG_SCENE := preload("res://addons/wyvernbox_prefabs/inventories/grid_inventory.tscn")
const EQUIP_SCENE := preload("res://addons/wyvernbox_prefabs/inventories/equipment_inventory.tscn")

@export var inventory_host_path: NodePath
@export var player_stat_manager: PlayerStatsManager:
	set(value):
		player_stat_manager = value
		if is_inside_tree():
			_wire_stats_and_hp()
@export var player_resource_manager: PlayerResourceManager:
	set(value):
		player_resource_manager = value
		if is_inside_tree():
			_wire_stats_and_hp()
@export var effect_manager: EffectManager:
	set(value):
		effect_manager = value
		_connect_effect_manager()
		if is_inside_tree():
			call_deferred("_sync_existing_effects")

var panel: Control
var player_inventory: InventoryView
var player_gear: InventoryView

var _effect_icon_map: Dictionary = {}
var _pending_bag: Array = []
var _pending_gear: Array = []


func _ready() -> void:
	_ensure_views()
	_mount_panel()
	_wire_stats_and_hp()
	_connect_effect_manager()
	call_deferred("_sync_existing_effects")
	call_deferred("_apply_pending_loads")


func _ensure_views() -> void:
	var item_scene: PackedScene = load("res://addons/wyvernbox_prefabs/item_stack_view.tscn") as PackedScene
	if player_inventory == null:
		player_inventory = BAG_SCENE.instantiate() as InventoryView
		player_inventory.name = "PlayerInventory"
		if player_inventory.inventory == null:
			var grid := GridInventory.new()
			grid.width = 9
			grid.height = 8
			player_inventory.inventory = grid
		if player_inventory.item_scene == null and item_scene:
			player_inventory.item_scene = item_scene
		add_child(player_inventory)
		# Keep views out of layout until mounted into panel hosts.
		player_inventory.visible = false

	if player_gear == null:
		player_gear = EQUIP_SCENE.instantiate() as InventoryView
		player_gear.name = "Equipments"
		if player_gear.item_scene == null and item_scene:
			player_gear.item_scene = item_scene
		add_child(player_gear)
		player_gear.visible = false

	if not player_gear.item_stack_added.is_connected(_on_equipments_item_stack_added):
		player_gear.item_stack_added.connect(_on_equipments_item_stack_added)
	if not player_gear.item_stack_removed.is_connected(_on_equipments_item_stack_removed):
		player_gear.item_stack_removed.connect(_on_equipments_item_stack_removed)


func _mount_panel() -> void:
	var host: Control = null
	if inventory_host_path:
		host = get_node_or_null(inventory_host_path) as Control
	if host == null:
		host = get_tree().root.find_child("InventoryHost", true, false) as Control
	if host == null:
		push_warning("MainInventories: InventoryHost not found")
		return

	panel = PANEL_SCENE.instantiate()
	host.add_child(panel)
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL

	player_inventory.visible = true
	player_gear.visible = true
	if panel.has_method("mount_bag_inventory"):
		panel.mount_bag_inventory(player_inventory)
	if panel.has_method("mount_equipment_inventory"):
		panel.mount_equipment_inventory(player_gear)

	if panel.has_signal("heal_requested") and not panel.heal_requested.is_connected(_on_heal):
		panel.heal_requested.connect(_on_heal)
	if panel.has_signal("apply_effect_requested") and not panel.apply_effect_requested.is_connected(_on_apply_effect):
		panel.apply_effect_requested.connect(_on_apply_effect)


func _wire_stats_and_hp() -> void:
	if player_stat_manager and panel and panel.has_method("set_stats"):
		if not player_stat_manager.stats_updated.is_connected(_on_stats_updated):
			player_stat_manager.stats_updated.connect(_on_stats_updated)
		_on_stats_updated(player_stat_manager.get_stats())

	if player_resource_manager and panel:
		if not player_resource_manager.hp_changed.is_connected(_on_hp_changed):
			player_resource_manager.hp_changed.connect(_on_hp_changed)
		if player_resource_manager.has_signal("max_hp_changed") \
				and not player_resource_manager.max_hp_changed.is_connected(_on_max_hp_changed):
			player_resource_manager.max_hp_changed.connect(_on_max_hp_changed)
		if panel.has_method("set_hp"):
			panel.set_hp(
				player_resource_manager.current_hp,
				player_resource_manager.max_hp if "max_hp" in player_resource_manager else -1
			)


func _connect_effect_manager() -> void:
	if not effect_manager:
		return
	if not effect_manager.effect_applied.is_connected(_on_effect_applied):
		effect_manager.effect_applied.connect(_on_effect_applied)
	if not effect_manager.effect_expired.is_connected(_on_effect_expired):
		effect_manager.effect_expired.connect(_on_effect_expired)


func _sync_existing_effects() -> void:
	if not effect_manager or not panel:
		return
	for active_effect in effect_manager.active_effects:
		if not _effect_icon_map.has(active_effect):
			_on_effect_applied(active_effect)


func _apply_pending_loads() -> void:
	if _pending_bag.size() > 0 and player_inventory and player_inventory.inventory:
		player_inventory.inventory.load_from_array(_pending_bag)
		_pending_bag.clear()
	if _pending_gear.size() > 0 and player_gear and player_gear.inventory:
		player_gear.inventory.load_from_array(_pending_gear)
		_pending_gear.clear()


func _on_equipments_item_stack_added(item_stack: ItemStack) -> void:
	emit_signal("item_added_to_player", item_stack)


func _on_equipments_item_stack_removed(item_stack: ItemStack) -> void:
	emit_signal("item_removed_to_player", item_stack)


func _on_heal(heal_amount: int) -> void:
	emit_signal("heal", heal_amount)


func _on_apply_effect(effect_id: String) -> void:
	emit_signal("apply_effect", effect_id)


func get_player_gears() -> Array:
	if player_gear and player_gear.inventory:
		return player_gear.inventory.to_array()
	return []


func get_player_inventory() -> Array:
	if player_inventory and player_inventory.inventory:
		return player_inventory.inventory.to_array()
	return []


func set_player_gears(player_gears: Array) -> void:
	if player_gear and player_gear.inventory:
		player_gear.inventory.load_from_array(player_gears)
	else:
		_pending_gear = player_gears


func set_player_inventory(player_inv: Array) -> void:
	if player_inventory and player_inventory.inventory:
		player_inventory.inventory.load_from_array(player_inv)
	else:
		_pending_bag = player_inv


func _on_stats_updated(stats: EntityStat) -> void:
	if panel == null or not panel.has_method("set_stats"):
		return
	# UI expects nested Dictionary — dump EntityStat fields when available.
	var data: Dictionary = {}
	if stats:
		data = {
			"resources": stats.resources.duplicate() if stats.resources else {},
			"defense": stats.defense.duplicate() if stats.defense else {},
			"damage": stats.damage.duplicate() if stats.damage else {},
			"utility": stats.utility.duplicate() if stats.utility else {},
		}
	panel.set_stats(data)


func _on_hp_changed(current_hp: int, _old_hp: int = 0) -> void:
	if panel and panel.has_method("set_hp"):
		panel.set_hp(current_hp)


func _on_max_hp_changed(new_value: int) -> void:
	if panel and panel.has_method("set_hp"):
		var current := player_resource_manager.current_hp if player_resource_manager else 0
		panel.set_hp(current, new_value)


func _on_effect_applied(active_effect: ActiveEffect) -> void:
	if panel == null:
		return
	var data := _effect_to_dict(active_effect)
	panel.add_effect_icon(active_effect, data)
	_effect_icon_map[active_effect] = true


func _on_effect_expired(active_effect: ActiveEffect) -> void:
	if panel == null:
		return
	panel.remove_effect_icon(active_effect)
	_effect_icon_map.erase(active_effect)


func _effect_to_dict(active_effect: ActiveEffect) -> Dictionary:
	var def = active_effect.definition
	return {
		"icon": def.effect_icon if def else null,
		"progress": active_effect.remaining_time,
		"progress_max": def.duration if def else 0.0,
		"stack": str(active_effect.stack_count) if active_effect.stack_count > 1 else "",
	}
