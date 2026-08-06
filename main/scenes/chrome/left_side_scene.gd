## Main SceneBase for the left column chrome (activity tracker + inventory HUD).
## Root of left_side_chrome.tscn is a Control (layout); this script extends SceneBase.
extends SceneBase
class_name LeftSideScene

var activity_manager: ActivityManager
var _ui: Control
var _activity_hud: ActivityHudPresenter


func _ready() -> void:
	_ui = get_node_or_null("Side") as Control
	if _ui == null:
		for child in get_children():
			if child is Control:
				_ui = child as Control
				break
	_wire_payloads()
	super._ready()
	_wire_activity_hud()


func initialize_dependencies(dependencies: Dictionary) -> void:
	activity_manager = dependencies.get(&"activity_manager") as ActivityManager
	_wire_activity_hud()


func get_side_column() -> Control:
	return _ui


func get_inventory_hud() -> Control:
	if _ui and _ui.has_method("get_inventory_hud"):
		return _ui.get_inventory_hud()
	return null


func _wire_payloads() -> void:
	if _ui == null:
		return
	var hud := get_inventory_hud()
	if hud and hud.has_signal("payload_pressed"):
		if not hud.payload_pressed.is_connected(_on_ui_payload):
			hud.payload_pressed.connect(_on_ui_payload)


func _on_ui_payload(payload: StringName) -> void:
	new_page_request.emit(payload, "")


func _wire_activity_hud() -> void:
	if activity_manager == null or _ui == null:
		return
	var tracker: Control = _ui.get_node_or_null("Activities") as Control
	if tracker == null:
		return
	if _activity_hud == null:
		_activity_hud = ActivityHudPresenter.new()
		_activity_hud.name = "ActivityHudPresenter"
		add_child(_activity_hud)
	_activity_hud.setup(activity_manager, tracker)
