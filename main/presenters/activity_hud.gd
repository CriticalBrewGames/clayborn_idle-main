## Adapts ActivityManager signals to the UI activity tracker.
## Drives crafting progress via a local timer (archive pattern) and combat HP via resource signals.
extends Node
class_name ActivityHudPresenter

@export var activity_manager: ActivityManager
@export var activity_tracker: Control

var _bound_strategy: IActivityStrategy
var _craft_elapsed: float = 0.0
var _craft_duration: float = 1.0
var _craft_type: String = ""
var _bound_hp_manager: Object


func setup(manager: ActivityManager, tracker: Control) -> void:
	activity_manager = manager
	activity_tracker = tracker
	_connect()


func _ready() -> void:
	_connect()
	set_process(false)


func _connect() -> void:
	if activity_manager == null or activity_tracker == null:
		return
	if not activity_manager.activity_started.is_connected(_on_activity_started):
		activity_manager.activity_started.connect(_on_activity_started)
	if not activity_manager.activity_ended.is_connected(_on_activity_ended):
		activity_manager.activity_ended.connect(_on_activity_ended)
	if activity_manager.has_signal("activity_updated") and not activity_manager.activity_updated.is_connected(_on_activity_updated):
		activity_manager.activity_updated.connect(_on_activity_updated)


func _process(delta: float) -> void:
	if _craft_type.is_empty() or activity_tracker == null:
		return
	_craft_elapsed = minf(_craft_elapsed + delta, _craft_duration)
	var progress := _craft_elapsed / maxf(_craft_duration, 0.001)
	if activity_tracker.has_method("update_progress"):
		activity_tracker.update_progress(_craft_type, progress)


func _on_activity_started(activity: IActivityStrategy) -> void:
	_unbind_current()
	_bound_strategy = activity
	if activity_tracker == null or not activity_tracker.has_method("set_activity"):
		return

	var data: Dictionary = activity.get_data() if activity.has_method("get_data") else {}
	var type_name := _type_name(activity)
	activity_tracker.set_activity(type_name, str(data.get("name", type_name)), 0.0)
	if data.get("sprite") is Texture2D and activity_tracker.has_method("set_activity_icon"):
		activity_tracker.set_activity_icon(type_name, data["sprite"])

	match activity.get_type():
		ActivityManager.ActivityType.CRAFTING:
			_craft_duration = float(data.get("time_to_complete", 1.0))
			_craft_elapsed = 0.0
			_craft_type = type_name
			set_process(true)
			if activity.has_signal("card_restarted") and not activity.card_restarted.is_connected(_on_craft_restarted):
				activity.card_restarted.connect(_on_craft_restarted)
			if activity.has_signal("time_updated") and not activity.time_updated.is_connected(_on_craft_time_updated):
				activity.time_updated.connect(_on_craft_time_updated)
		ActivityManager.ActivityType.COMBAT:
			var rm = data.get("resource_manager")
			_bind_combat_hp(rm, type_name)
			if activity.has_signal("resource_manager_changed") and not activity.resource_manager_changed.is_connected(_on_combat_resource_manager_changed):
				activity.resource_manager_changed.connect(_on_combat_resource_manager_changed)
		_:
			pass


func _on_combat_resource_manager_changed(new_rm: Object) -> void:
	if _bound_hp_manager and _bound_hp_manager.has_signal("hp_changed") and _bound_hp_manager.hp_changed.is_connected(_on_combat_hp):
		_bound_hp_manager.hp_changed.disconnect(_on_combat_hp)
	_bound_hp_manager = null
	if _bound_strategy == null:
		return
	_bind_combat_hp(new_rm, _type_name(_bound_strategy))


func _on_activity_ended(activity: IActivityStrategy, _reason) -> void:
	var type_name := _type_name(activity)
	if activity_tracker and activity_tracker.has_method("clear_activity"):
		activity_tracker.clear_activity(type_name)
	if _bound_strategy == activity:
		_unbind_current()


func _on_activity_updated(activity: IActivityStrategy) -> void:
	if activity == null or activity_tracker == null:
		return
	if activity.get_type() != ActivityManager.ActivityType.CRAFTING:
		return
	var data: Dictionary = activity.get_data() if activity.has_method("get_data") else {}
	_craft_duration = float(data.get("time_to_complete", _craft_duration))


func _on_craft_restarted() -> void:
	_craft_elapsed = 0.0
	if _bound_strategy and _bound_strategy.has_method("get_data"):
		_craft_duration = float(_bound_strategy.get_data().get("time_to_complete", _craft_duration))
	if activity_tracker and activity_tracker.has_method("update_progress") and not _craft_type.is_empty():
		activity_tracker.update_progress(_craft_type, 0.0)


func _on_craft_time_updated(new_time: float) -> void:
	_craft_duration = maxf(float(new_time), 0.001)


func _bind_combat_hp(rm: Object, type_name: String) -> void:
	_bound_hp_manager = rm
	if rm == null:
		return
	if rm.has_signal("hp_changed") and not rm.hp_changed.is_connected(_on_combat_hp):
		rm.hp_changed.connect(_on_combat_hp)
	var current_hp := int(rm.get("current_hp")) if "current_hp" in rm else 0
	var max_hp := int(rm.get("max_hp")) if "max_hp" in rm else 1
	_apply_combat_progress(type_name, current_hp, max_hp)


func _on_combat_hp(current_hp: int, _old_hp: int) -> void:
	if _bound_strategy == null:
		return
	var type_name := _type_name(_bound_strategy)
	var max_hp := 1
	if _bound_hp_manager and "max_hp" in _bound_hp_manager:
		max_hp = int(_bound_hp_manager.get("max_hp"))
	_apply_combat_progress(type_name, current_hp, max_hp)


func _apply_combat_progress(type_name: String, current_hp: int, max_hp: int) -> void:
	if activity_tracker == null or not activity_tracker.has_method("update_progress"):
		return
	activity_tracker.update_progress(type_name, float(current_hp) / maxf(float(max_hp), 1.0))


func _unbind_current() -> void:
	set_process(false)
	_craft_type = ""
	_craft_elapsed = 0.0
	if _bound_strategy:
		if _bound_strategy.has_signal("card_restarted") and _bound_strategy.card_restarted.is_connected(_on_craft_restarted):
			_bound_strategy.card_restarted.disconnect(_on_craft_restarted)
		if _bound_strategy.has_signal("time_updated") and _bound_strategy.time_updated.is_connected(_on_craft_time_updated):
			_bound_strategy.time_updated.disconnect(_on_craft_time_updated)
		if _bound_strategy.has_signal("resource_manager_changed") and _bound_strategy.resource_manager_changed.is_connected(_on_combat_resource_manager_changed):
			_bound_strategy.resource_manager_changed.disconnect(_on_combat_resource_manager_changed)
	if _bound_hp_manager and _bound_hp_manager.has_signal("hp_changed") and _bound_hp_manager.hp_changed.is_connected(_on_combat_hp):
		_bound_hp_manager.hp_changed.disconnect(_on_combat_hp)
	_bound_hp_manager = null
	_bound_strategy = null


func _type_name(activity: IActivityStrategy) -> String:
	if activity == null:
		return "NONE"
	var type_val = activity.get_type()
	var keys: Array = ActivityManager.ActivityType.keys()
	if typeof(type_val) == TYPE_INT and type_val >= 0 and type_val < keys.size():
		return str(keys[type_val])
	return str(type_val)
