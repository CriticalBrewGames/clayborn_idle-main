class_name Router
extends Node

signal navigated(route_id: StringName)

const DOMAIN: StringName = &"Router"


@export var scene_factory: SceneFactory
@export var cache_manager: CacheManager
@export var popup_presenter: PopupIoPresenter
@export var routes_group: ResourceGroup
@export var action_dispatcher: ActionDispatcher

var _by_id: Dictionary[StringName, Route] = {}
## Persistent chrome hosts keyed by route id (e.g. &"side_bar", &"left_side").
var _chrome_hosts: Dictionary[StringName, Node] = {}
var _chrome_scenes: Dictionary[StringName, InjectableScene] = {}


func _ready() -> void:
	_load_routes()


func _load_routes() -> void:
	_by_id.clear()
	var group: ResourceGroup = routes_group
	if group == null:
		group = load("res://main/router/routes.tres") as ResourceGroup

	if group == null:
		var err := AppError.new(
			DOMAIN,
			AppErrorCodes.Router.RESOURCE_GROUP_MISSING,
			"Routes ResourceGroup is missing from Router.",
			{},
			AppError.Severity.ERROR
		)
		ErrorBus.publish(err)
		return

	var loaded: Array = []
	group.load_all_into(loaded)
	for item in loaded:
		var route: Route = item as Route
		if route == null:
			var err := AppError.new(
				DOMAIN,
				AppErrorCodes.Router.UNKNOWN_PAYLOAD,
				"Skipping non-Route resource in routes group.",
				{"resource": item},
				AppError.Severity.INFO
			)
			ErrorBus.publish(err)
			continue

		_by_id[route.id] = route
		for alias in route.aliases:
			_by_id[alias] = route


func register_chrome_host(route_id: StringName, host: Node) -> void:
	_chrome_hosts[route_id] = host


func get_route(payload: StringName) -> Route:
	return _by_id.get(payload)


func has_route(payload: StringName) -> bool:
	return _by_id.has(payload)


## Main navigation entry point.
## Returns Result.ok(Route) on success, or Result.err(AppError) on failure.
func navigate(payload: StringName, content_id: String = "") -> Result:
	if payload.is_empty():
		var err := AppError.new(
			DOMAIN,
			AppErrorCodes.Router.EMPTY_PAYLOAD,
			"Cannot navigate with an empty payload.",
			{},
			AppError.Severity.WARNING
		)
		ErrorBus.publish(err)
		return Result.err(err)

	var route: Route = _by_id.get(payload)
	if route == null:
		var err := AppError.new(
			DOMAIN,
			AppErrorCodes.Router.UNKNOWN_PAYLOAD,
			"No route registered for payload: '%s'" % payload,
			{"requested_payload": payload},
			AppError.Severity.WARNING
		)
		ErrorBus.publish(err)
		return Result.err(err)

	var nav_result: Result
	if route.is_popup:
		nav_result = _navigate_to_popup(route)
	elif route.is_chrome:
		nav_result = _navigate_to_chrome(route)
	else:
		nav_result = _navigate_to_scene(route, content_id)

	if nav_result.is_err():
		return nav_result

	navigated.emit(route.id)
	return Result.ok(route)


func _navigate_to_scene(route: Route, content_id: String) -> Result:
	if route.scene == null:
		var err := AppError.new(
			DOMAIN,
			AppErrorCodes.Router.MISSING_SCENE_RESOURCE,
			"Route is missing a scene PackedScene resource.",
			{"route_id": route.id},
			AppError.Severity.ERROR
		)
		ErrorBus.publish(err)
		return Result.err(err)

	var scene: SceneBase

	if cache_manager.try_activate_cached(route.scene):
		scene = cache_manager.active_node
	else:
		var factory_result := scene_factory.create_scene(route)
		if factory_result.is_err():
			return factory_result

		scene = factory_result.value() as SceneBase
		_bind_outbound(scene)
		cache_manager.display_new_scene(scene)

	if content_id and scene.has_method("autostart"):
		scene.autostart(content_id)

	return Result.ok(scene)


func _navigate_to_chrome(route: Route) -> Result:
	if route.scene == null:
		var err := AppError.new(
			DOMAIN,
			AppErrorCodes.Router.MISSING_SCENE_RESOURCE,
			"Chrome route is missing a scene PackedScene resource.",
			{"route_id": route.id},
			AppError.Severity.ERROR
		)
		ErrorBus.publish(err)
		return Result.err(err)

	var existing: InjectableScene = _chrome_scenes.get(route.id)
	if existing != null and is_instance_valid(existing):
		return Result.ok(existing)

	var host: Node = _chrome_hosts.get(route.id)
	if host == null or not is_instance_valid(host):
		var err := AppError.new(
			DOMAIN,
			AppErrorCodes.Router.CHROME_HOST_MISSING,
			"No chrome host registered for route '%s'." % route.id,
			{"route_id": route.id},
			AppError.Severity.ERROR
		)
		ErrorBus.publish(err)
		return Result.err(err)

	var factory_result := scene_factory.create_scene(route)
	if factory_result.is_err():
		return factory_result

	var scene := factory_result.value() as InjectableScene
	_bind_outbound(scene)
	host.add_child(scene)
	scene.fill_parent_rect()
	_chrome_scenes[route.id] = scene
	return Result.ok(scene)


func _navigate_to_popup(route: Route) -> Result:
	if popup_presenter == null:
		var err := AppError.new(
			DOMAIN,
			AppErrorCodes.Router.POPUP_PRESENTER_MISSING,
			"PopupIoPresenter reference is missing on Router.",
			{"route_id": route.id},
			AppError.Severity.ERROR
		)
		ErrorBus.publish(err)
		return Result.err(err)

	var open_result := popup_presenter.match_resource(route)
	if open_result.is_err():
		return open_result

	var injectable := open_result.value() as InjectableScene
	if injectable != null:
		_bind_outbound(injectable)
	return Result.ok(route)


func _bind_outbound(scene: InjectableScene) -> void:
	if scene == null:
		return
	if not scene.new_page_request.is_connected(navigate):
		scene.new_page_request.connect(navigate)
	if action_dispatcher != null and not scene.action_request.is_connected(action_dispatcher.dispatch):
		scene.action_request.connect(action_dispatcher.dispatch)
