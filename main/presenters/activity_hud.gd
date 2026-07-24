## Adapts ActivityManager signals to the UI activity tracker.
extends Node
class_name ActivityHudPresenter

@export var activity_manager: ActivityManager
@export var activity_tracker: Control


func setup(manager: ActivityManager, tracker: Control) -> void:
	activity_manager = manager
	activity_tracker = tracker
	_connect()


func _ready() -> void:
	_connect()


func _connect() -> void:
	if activity_manager == null or activity_tracker == null:
		return
	if not activity_manager.activity_started.is_connected(_on_activity_started):
		activity_manager.activity_started.connect(_on_activity_started)
	if not activity_manager.activity_ended.is_connected(_on_activity_ended):
		activity_manager.activity_ended.connect(_on_activity_ended)


func _on_activity_started(activity: IActivityStrategy) -> void:
	if activity_tracker == null or not activity_tracker.has_method("set_activity"):
		return
	var data: Dictionary = activity.get_data() if activity.has_method("get_data") else {}
	var type_name := str(activity.get_type())
	activity_tracker.set_activity(type_name, str(data.get("name", type_name)), 0.0)
	if data.get("sprite") is Texture2D and activity_tracker.has_method("set_activity_icon"):
		activity_tracker.set_activity_icon(type_name, data["sprite"])


func _on_activity_ended(activity: IActivityStrategy, _reason) -> void:
	if activity_tracker and activity_tracker.has_method("clear_activity"):
		activity_tracker.clear_activity(str(activity.get_type()))
