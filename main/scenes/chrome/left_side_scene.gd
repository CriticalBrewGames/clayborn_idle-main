## Left column chrome (activity tracker + inventory HUD). Extends InjectableScene, not SceneBase.
## Packed with UI in left_side_chrome.tscn — typed $Side, no mount_ui / hunting.
extends InjectableScene
class_name LeftSideScene

var activity_manager: ActivityManager
var _activity_hud: ActivityHudPresenter

@onready var side: Control = $Side


func _ready() -> void:
	_fit_ui_to_host(side)
	super._ready()
	_wire_activity_hud()


func initialize_dependencies(dependencies: Dictionary) -> void:
	activity_manager = dependencies.get(&"activity_manager") as ActivityManager
	_wire_activity_hud()


func get_side_column() -> Control:
	return side


func get_inventory_hud() -> Control:
	return side.get_inventory_hud()


## This chrome root is a Control; fill the shell host, then stretch UI to self.
func _fit_ui_to_host(ui: Control) -> void:
	if ui == null:
		return
	fill_parent_rect()
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ui.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var host := get_parent() as Control
	if host and not host.resized.is_connected(_on_host_resized):
		host.resized.connect(_on_host_resized)


func _on_host_resized() -> void:
	fill_parent_rect()


func _wire_activity_hud() -> void:
	if activity_manager == null or side == null:
		return
	var tracker: Control = side.get_node_or_null("Activities") as Control
	if tracker == null:
		return
	if _activity_hud == null:
		_activity_hud = ActivityHudPresenter.new()
		_activity_hud.name = "ActivityHudPresenter"
		add_child(_activity_hud)
	_activity_hud.setup(activity_manager, tracker)
