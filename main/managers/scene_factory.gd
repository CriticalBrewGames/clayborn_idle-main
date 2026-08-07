@icon("res://assetlib/art/editor_icons/factory.svg")
extends Node
class_name SceneFactory

const DOMAIN: StringName = &"SceneFactory"

@export var service_registry: ServiceRegistry

static func instatiation_error(id: StringName, path: String) -> Result:
	var err = AppError.new(
		DOMAIN,
		AppErrorCodes.SceneFactory.INSTANTIATION_FAILED,
		"Route presenter script did not produce an InjectableScene.",
		{"route_id": id, "presenter": path},
		AppError.Severity.ERROR
	)

	ErrorBus.publish(err)
	return Result.err(err)


## Creates and initializes a scene for a given Route.
## Returns Result.ok(InjectableScene) on success, or Result.err(AppError) on failure.
func create_scene(route: Route) -> Result:
	if route == null or route.scene == null:
		var err := AppError.new(
			DOMAIN,
			AppErrorCodes.SceneFactory.NULL_ROUTE,
			"Route or scene resource is missing.",
			{"route_id": route.id if route != null else &""},
			AppError.Severity.ERROR
		)
		ErrorBus.publish(err)
		return Result.err(err)

	var host: InjectableScene
	var presenter_path := ""
	if route.presenter != null:
		presenter_path = route.presenter.resource_path
		var inst_error: Result = instatiation_error(route.id, presenter_path)
		var instance = route.presenter.new()
		host = instance as InjectableScene

		if host == null or not is_instance_valid(host):
			if instance is Node:
				(instance as Node).free()
			return inst_error

		var ui := route.scene.instantiate()
		if ui == null or not is_instance_valid(ui):
			host.free()
			return inst_error

		if host.has_method("mount_ui"):
			host.mount_ui(ui)
		else:
			host.add_child(ui)
	else:
		var instance := route.scene.instantiate()
		host = instance as InjectableScene
		if host == null or not is_instance_valid(host):
			if instance is Node:
				(instance as Node).free()
			return instatiation_error(route.id, route.scene.resource_path)

	if host is SceneBase:
		(host as SceneBase).cache_policy = route.cache_policy

	var inject_result := inject_route_dependencies(host, route)
	if inject_result.is_err():
		host.free()
		return inject_result

	return Result.ok(host)


## Injects ServiceRegistry deps listed on the Route into an existing InjectableScene.
func inject_route_dependencies(host: InjectableScene, route: Route) -> Result:
	return _inject_dependencies(host, route)


func _inject_dependencies(node: InjectableScene, route: Route) -> Result:
	if not node.has_method("initialize_dependencies"):
		return Result.ok()

	var dependencies_to_inject: Dictionary[StringName, Node] = {}
	for dep_key: StringName in route.deps:
		var res: Result = _resolve_dependency(dep_key)
		if res.is_err():
			return res

		dependencies_to_inject[dep_key] = res.value() as Node

	node.initialize_dependencies(dependencies_to_inject)
	return Result.ok()


func _resolve_dependency(key: StringName) -> Result:
	if not service_registry.has_service(key):
		var err := AppError.new(
			DOMAIN,
			AppErrorCodes.SceneFactory.MISSING_DEPENDENCY_KEY,
			"SceneFactory asked to resolve unknown dependency key: '%s'." % key,
			{"requested_key": key},
			AppError.Severity.ERROR
		)
		ErrorBus.publish(err)
		return Result.err(err)

	var service: Node = service_registry.get_service(key)
	if service == null or not is_instance_valid(service):
		var err := AppError.new(
			DOMAIN,
			AppErrorCodes.SceneFactory.INVALID_DEPENDENCY_INSTANCE,
			"Dependency key '%s' resolved to a null or invalid Node instance." % key,
			{"requested_key": key},
			AppError.Severity.ERROR
		)
		ErrorBus.publish(err)
		return Result.err(err)

	return Result.ok(service)
