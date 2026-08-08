## Left column chrome (activity tracker + inventory HUD). Extends InjectableScene, not SceneBase.
## Packed with UI in left_side_chrome.tscn — typed $Side, no mount_ui / hunting.
extends InjectableScene
class_name LeftSideScene

var activity_manager: ActivityManager
var _activity_hud: ActivityHudPresenter

@onready var side: Control = $Side


func _ready() -> void:
	super._ready()
	_wire_activity_hud()


func initialize_dependencies(dependencies: Dictionary) -> void:
	activity_manager = dependencies.get(&"activity_manager") as ActivityManager
	_wire_activity_hud()


func get_side_column() -> Control:
	return side


func get_inventory_hud() -> Control:
	return side.get_inventory_hud()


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
