## Main SceneBase for the left column chrome (activity tracker + inventory HUD).
extends SceneBase
class_name LeftSideScene

var activity_manager: ActivityManager
var _ui: Control
var _activity_hud: ActivityHudPresenter


func mount_ui(ui: Node) -> void:
	_ui = ui as Control
	if _ui == null:
		return
	add_child(_ui)
	_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ui.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ui.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_wire_payloads()


func initialize_dependencies(dependencies: Dictionary) -> void:
	activity_manager = dependencies.get(&"activity_manager") as ActivityManager
	_wire_activity_hud()


func _ready() -> void:
	super._ready()
	_wire_payloads()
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
