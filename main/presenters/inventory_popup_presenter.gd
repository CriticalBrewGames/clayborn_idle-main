## Routes inventory HUD quick-button payloads to the inventory popup (SM/MD).
## Syncs stats/HP into popup content; inventory injection is handled elsewhere.
extends Node
class_name InventoryPopupPresenter

@export var inventory_hud: Control
@export var inventory_popup: Control
@export var player_stats_manager: PlayerStatsManager
@export var player_resource_manager: PlayerResourceManager


func setup(
	hud: Control,
	popup: Control,
	stats: PlayerStatsManager = null,
	resources: PlayerResourceManager = null,
) -> void:
	inventory_hud = hud
	inventory_popup = popup
	player_stats_manager = stats
	player_resource_manager = resources
	_connect()


func _ready() -> void:
	_connect()


func _connect() -> void:
	if inventory_hud and inventory_hud.has_signal("payload_pressed"):
		if not inventory_hud.payload_pressed.is_connected(_on_hud_payload):
			inventory_hud.payload_pressed.connect(_on_hud_payload)
	if inventory_popup and inventory_popup.has_signal("close_pressed"):
		if not inventory_popup.close_pressed.is_connected(_on_popup_close):
			inventory_popup.close_pressed.connect(_on_popup_close)
	if player_stats_manager:
		if not player_stats_manager.stats_updated.is_connected(_on_stats_updated):
			player_stats_manager.stats_updated.connect(_on_stats_updated)
	if player_resource_manager:
		if not player_resource_manager.hp_changed.is_connected(_on_hp_changed):
			player_resource_manager.hp_changed.connect(_on_hp_changed)
		if player_resource_manager.has_signal("max_hp_changed") \
				and not player_resource_manager.max_hp_changed.is_connected(_on_max_hp_changed):
			player_resource_manager.max_hp_changed.connect(_on_max_hp_changed)


func _on_hud_payload(payload: String) -> void:
	if inventory_popup == null or not _is_popup_breakpoint():
		return
	_sync_popup_data()
	inventory_popup.visible = true
	match payload:
		"inventory":
			if inventory_popup.has_method("show_inventory"):
				inventory_popup.show_inventory()
		"gear":
			var include_stats := UiRules.current_breakpoint == BreakpointsSchemas.Breakpoint.MD
			if inventory_popup.has_method("show_gear"):
				inventory_popup.show_gear(include_stats)
		"stats":
			if inventory_popup.has_method("show_stats"):
				inventory_popup.show_stats()
		_:
			pass


func _on_popup_close() -> void:
	if inventory_popup:
		inventory_popup.visible = false


func _on_stats_updated(stats: EntityStat) -> void:
	_sync_stats_to_popup(stats)
	if inventory_hud and inventory_hud.has_method("set_stats"):
		inventory_hud.set_stats(_stats_to_dict(stats))


func _on_hp_changed(current_hp: int, _old_hp: int = 0) -> void:
	_sync_hp_to_popup(current_hp)


func _on_max_hp_changed(new_value: int) -> void:
	var current := player_resource_manager.current_hp if player_resource_manager else 0
	_sync_hp_to_popup(current, new_value)


func _sync_popup_data() -> void:
	if player_stats_manager:
		_sync_stats_to_popup(player_stats_manager.get_stats())
	if player_resource_manager:
		var max_hp := player_resource_manager.max_hp if "max_hp" in player_resource_manager else -1
		_sync_hp_to_popup(player_resource_manager.current_hp, max_hp)


func _sync_stats_to_popup(stats: EntityStat) -> void:
	if inventory_popup and inventory_popup.has_method("set_stats"):
		inventory_popup.set_stats(_stats_to_dict(stats))


func _sync_hp_to_popup(current: int, maximum: int = -1) -> void:
	if inventory_popup and inventory_popup.has_method("set_hp"):
		inventory_popup.set_hp(current, maximum)
	if inventory_hud and inventory_hud.has_method("set_hp"):
		inventory_hud.set_hp(current, maximum)


func _stats_to_dict(stats: EntityStat) -> Dictionary:
	if stats == null:
		return {}
	return {
		"resources": stats.resources.duplicate() if stats.resources else {},
		"defense": stats.defense.duplicate() if stats.defense else {},
		"damage": stats.damage.duplicate() if stats.damage else {},
		"utility": stats.utility.duplicate() if stats.utility else {},
	}


func _is_popup_breakpoint() -> bool:
	return UiRules.current_breakpoint == BreakpointsSchemas.Breakpoint.SM \
		or UiRules.current_breakpoint == BreakpointsSchemas.Breakpoint.MD
