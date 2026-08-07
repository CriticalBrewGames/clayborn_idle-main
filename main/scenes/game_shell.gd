## Layout shell: hosts for chrome + content/cached.
## Registers chrome hosts with Router and boots side_bar / left_side via navigate.
extends InjectableScene
class_name GameShell

@export var router: Router

@onready var side_bar_host: Control = $SideBarHost
@onready var cached_host: Control = $Cached
@onready var content_host: Control = $Content
@onready var side_host: Control = $SideHost


func _ready() -> void:
	super._ready()
	_boot_chrome()


func initialize_dependencies(dependencies: Dictionary) -> void:
	if dependencies.has(&"router"):
		router = dependencies[&"router"] as Router
	_boot_chrome()


func get_side_bar() -> Control:
	var chrome := _chrome_scene(&"side_bar") as SideBarScene
	if chrome:
		return chrome.get_side_bar()
	return null


func get_inventory_hud() -> Control:
	var chrome := _chrome_scene(&"left_side") as LeftSideScene
	if chrome:
		return chrome.get_inventory_hud()
	return null


func update_skills(skills: Array) -> void:
	var chrome := _chrome_scene(&"side_bar") as SideBarScene
	if chrome:
		chrome.update_skills(skills)


func _boot_chrome() -> void:
	if router == null:
		push_warning("GameShell: Router missing; chrome routes not opened.")
		return

	router.register_chrome_host(&"side_bar", side_bar_host)
	router.register_chrome_host(&"left_side", side_host)

	var side_bar_result := router.navigate(&"side_bar")
	if side_bar_result.is_err():
		push_error("GameShell: failed to open side_bar chrome route.")

	var left_side_result := router.navigate(&"left_side")
	if left_side_result.is_err():
		push_error("GameShell: failed to open left_side chrome route.")


func _chrome_scene(route_id: StringName) -> InjectableScene:
	if side_bar_host == null or side_host == null:
		return null
	var host: Node = side_bar_host if route_id == &"side_bar" else side_host
	for child in host.get_children():
		if child is InjectableScene:
			return child as InjectableScene
	return null
