## Bootstrapped chrome host: side bar + left HUD as SceneBases, Content/Cached for Router.
## Emits new_page_request / action_request like any SceneBase; popups use a short allowlist.
extends SceneBase
class_name GameShell

## Known stubs — acknowledge without opening missing_page.
const STUB_PAYLOADS := [
	&"achievements", &"wishlist", &"alchemy", &"woodcutting", &"crafting",
	&"aviation", &"thaumaturgy", &"stats", &"load", &"options",
]

@export var scene_factory: SceneFactory
@export var popup_io: PopupIoPresenter
@export var router: Router
@export var action_dispatcher: ActionDispatcher
@export var side_bar_route: Route
@export var left_side_route: Route

@onready var side_bar_host: Control = $SideBarHost
@onready var cached_host: Control = $Cached
@onready var content_host: Control = $Content
@onready var side_host: Control = $SideHost

var side_bar_scene: SideBarScene
var left_side_scene: LeftSideScene


func _ready() -> void:
	super._ready()
	_boot_chrome()
	_wire_outbound()


func initialize_dependencies(dependencies: Dictionary) -> void:
	if dependencies.has(&"router"):
		router = dependencies[&"router"] as Router
	_boot_chrome()
	_wire_outbound()


func get_side_bar() -> Control:
	if side_bar_scene:
		return side_bar_scene.get_side_bar()
	return null


func get_inventory_hud() -> Control:
	if left_side_scene:
		return left_side_scene.get_inventory_hud()
	return null


func update_skills(skills: Array) -> void:
	if side_bar_scene:
		side_bar_scene.update_skills(skills)


func _wire_outbound() -> void:
	if router != null and not new_page_request.is_connected(router.navigate):
		new_page_request.connect(router.navigate)
	if action_dispatcher != null and not action_request.is_connected(action_dispatcher.dispatch):
		action_request.connect(action_dispatcher.dispatch)


func _boot_chrome() -> void:
	if side_bar_scene != null and left_side_scene != null:
		return
	if scene_factory == null:
		push_warning("GameShell: SceneFactory missing; chrome not booted.")
		return

	if side_bar_scene == null and side_bar_route != null:
		var sb_result := scene_factory.create_scene(side_bar_route)
		if sb_result.is_err():
			push_error("GameShell: failed to create side bar chrome.")
			return
		side_bar_scene = sb_result.value() as SideBarScene
		side_bar_host.add_child(side_bar_scene)
		_fit_chrome_ui(side_bar_scene, side_bar_host)
		if not side_bar_scene.new_page_request.is_connected(_on_chrome_page_request):
			side_bar_scene.new_page_request.connect(_on_chrome_page_request)
		if not side_bar_scene.action_request.is_connected(_on_chrome_action_request):
			side_bar_scene.action_request.connect(_on_chrome_action_request)

	if left_side_scene == null and left_side_route != null:
		var ls_result := scene_factory.create_scene(left_side_route)
		if ls_result.is_err():
			push_error("GameShell: failed to create left side chrome.")
			return
		left_side_scene = ls_result.value() as LeftSideScene
		side_host.add_child(left_side_scene)
		_fit_chrome_ui(left_side_scene, side_host)
		if not left_side_scene.new_page_request.is_connected(_on_chrome_page_request):
			left_side_scene.new_page_request.connect(_on_chrome_page_request)
		if not left_side_scene.action_request.is_connected(_on_chrome_action_request):
			left_side_scene.action_request.connect(_on_chrome_action_request)


func _fit_chrome_ui(chrome: SceneBase, host: Control) -> void:
	## Reparent mounted UI Controls onto the host so HBox layout sizes them.
	if host == null or chrome == null:
		return
	var to_reparent: Array[Control] = []
	for child in chrome.get_children():
		if child is Control:
			to_reparent.append(child as Control)
	for ui in to_reparent:
		chrome.remove_child(ui)
		host.add_child(ui)
		ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		ui.offset_left = 0
		ui.offset_top = 0
		ui.offset_right = 0
		ui.offset_bottom = 0
		ui.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ui.size_flags_vertical = Control.SIZE_EXPAND_FILL


func _on_chrome_page_request(payload: StringName, content_id: String = "") -> void:
	if payload.is_empty():
		return

	var popup_desc := PopupLinks.get_resource(payload)
	if popup_desc != null:
		if popup_io:
			popup_io.open_describer(popup_desc)
		return

	if payload in STUB_PAYLOADS:
		push_warning("GameShell: payload '%s' has no playable scene yet (stub)" % payload)
		return

	new_page_request.emit(payload, content_id)


func _on_chrome_action_request(action: StringName, params: Dictionary = {}) -> void:
	action_request.emit(action, params)
