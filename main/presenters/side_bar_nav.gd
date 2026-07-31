## Routes small string payloads from the UI side bar to SceneFactory / popups.
## UI only emits ids; this is where Main understands them.
extends Node
class_name SideBarNav

## Combat skill payloads that open the shared combat scene.
const COMBAT_ALIASES := {
	"attack": "combat",
	"strength": "combat",
	"defence": "combat",
	"vitality": "combat",
	"dexterity": "combat",
}

## Payloads handled as popups rather than SceneFactory scenes.
const POPUP_PAYLOADS := {
	"save": "save",
	"load": "load",
	"options": "options",
	"inventory": "inventory",
	"gear": "gear",
}

@export var side_bar: Control
## Left side column (or the inventory HUD itself); quick buttons emit
## inventory/gear/stats payloads on small breakpoints.
@export var inventory_hud: Control
@export var scene_factory: SceneFactory
@export var popup_io: PopupIoPresenter


func setup(
	side_bar_node: Control,
	factory: SceneFactory,
	popup: PopupIoPresenter = null,
) -> void:
	side_bar = side_bar_node
	scene_factory = factory
	popup_io = popup
	_connect_side_bar()


func _ready() -> void:
	_connect_side_bar()
	_connect_inventory_hud()


func _connect_side_bar() -> void:
	if side_bar == null:
		return
	if side_bar.has_signal("payload_pressed"):
		if not side_bar.payload_pressed.is_connected(handle_payload):
			side_bar.payload_pressed.connect(handle_payload)


func _connect_inventory_hud() -> void:
	if inventory_hud == null:
		return
	var hud: Control = inventory_hud
	if hud.has_method("get_inventory_hud"):
		hud = hud.get_inventory_hud()
	if hud and hud.has_signal("payload_pressed"):
		if not hud.payload_pressed.is_connected(handle_payload):
			hud.payload_pressed.connect(handle_payload)


func handle_payload(payload: String) -> void:
	if payload.is_empty():
		return

	if POPUP_PAYLOADS.has(payload):
		if popup_io:
			popup_io.match_resource(POPUP_PAYLOADS[payload])
			#popup_io.open_mode(str(POPUP_PAYLOADS[payload]))
		return

	# Known stubs — acknowledge without crashing.
	if payload in ["achievements", "wishlist", "alchemy", "woodcutting", "crafting", "aviation", "thaumaturgy", "stats"]:
		push_warning("SideBarNav: payload '%s' has no playable scene yet (stub)" % payload)
		return

	var route := str(COMBAT_ALIASES.get(payload, payload))
	if scene_factory == null:
		push_warning("SideBarNav: SceneFactory missing for payload=%s" % payload)
		return
	if route in scene_factory.SCENE_MAPPING:
		scene_factory.open_based_on_string(route)
	else:
		push_warning("SideBarNav: no SceneFactory mapping for payload=%s (route=%s)" % [payload, route])
