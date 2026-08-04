## Routes small string payloads from the UI side bar to Router / popups.
## UI only emits ids; this is where Main understands them.
extends Node
class_name SideBarNav

## Payloads handled as popups rather than content routes.
const POPUP_PAYLOADS := {
	"save": "save",
	"load": "load",
	"options": "options",
	"inventory": "inventory",
	"gear": "gear",
}

## Known stubs — acknowledge without opening missing_page.
const STUB_PAYLOADS := [
	"achievements", "wishlist", "alchemy", "woodcutting", "crafting",
	"aviation", "thaumaturgy", "stats",
]

@export var side_bar: Control
## Left side column (or the inventory HUD itself); quick buttons emit
## inventory/gear/stats payloads on small breakpoints.
@export var inventory_hud: Control
@export var router: Router
@export var popup_io: PopupIoPresenter


func setup(
	side_bar_node: Control,
	router_node: Router,
	popup: PopupIoPresenter = null,
) -> void:
	side_bar = side_bar_node
	router = router_node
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
		return

	if payload in STUB_PAYLOADS:
		push_warning("SideBarNav: payload '%s' has no playable scene yet (stub)" % payload)
		return

	if router == null:
		push_warning("SideBarNav: Router missing for payload=%s" % payload)
		return

	router.navigate(StringName(payload))
