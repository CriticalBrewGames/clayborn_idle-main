class_name Router
extends Node

signal navigated(url: StringName)

@export var scene_factory: SceneFactory
@export var popup_presenter: PopupPresenter
@export var routes_group: ResourceGroup

var _by_id: Dictionary = {}  # StringName -> Route


func _ready() -> void:
	_load_routes()


func _load_routes() -> void:
	_by_id.clear()
	var group: ResourceGroup = routes_group
	if group == null:
		group = load("res://main/router/routes.tres") as ResourceGroup
	if group == null:
		push_error("Router: routes ResourceGroup missing")
		return

	var loaded: Array = []
	group.load_all_into(loaded)
	for item in loaded:
		if not (item is Route):
			push_warning("Router: skipping non-Route resource in routes group: %s" % item)
			continue
		var r: Route = item
		_by_id[r.id] = r
		for a in r.aliases:
			_by_id[a] = r


func get_route(payload: StringName) -> Route:
	return _by_id.get(payload) as Route


func has_route(payload: StringName) -> bool:
	return _by_id.has(payload)


func navigate(payload: StringName, content_id: String = "") -> void:
	var route: Route = _by_id.get(payload) as Route
	if route == null:
		push_warning("Router: unknown payload '%s'" % payload)
	
	if route.scene == null:
		push_warning("Router: route '%s' has no scene and default fallback missing" % route.id)
		return
	
	if scene_factory == null:
		push_warning("Router: SceneFactory missing for payload=%s" % payload)
		return
	
	navigated.emit(route.id)


func _navigate_to_scene(route, content_id: String = ""):
	scene_factory.open_scene(route, content_id)


func _navigate_to_popup(route):
	popup_presenter.match_resource(route)
