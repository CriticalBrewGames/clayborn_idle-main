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
## Prefer packed `route.scene` (InjectableScene root + UI child already composed).
## `route.presenter` + mount_ui is only for runtime shell/content pairing.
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
		# Runtime pairing: presenter script + separate UI PackedScene.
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
		# Stable pair: packed scene is already InjectableScene + UI child.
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
	if host == null or route == null:
		return Result.ok()
	if route.deps.is_empty():
		host.initialize_dependencies({})
		return Result.ok()

	if service_registry == null:
		var err := AppError.new(
			DOMAIN,
			AppErrorCodes.SceneFactory.EXPORT_DEPENDENCY_MISSING,
			"SceneFactory.service_registry is missing; cannot inject deps.",
			{"route_id": route.id},
			AppError.Severity.ERROR
		)
		ErrorBus.publish(err)
		return Result.err(err)

	var resolved := service_registry.resolve_dependencies(route.deps)
	if resolved.is_err():
		return resolved

	host.initialize_dependencies(resolved.value() as Dictionary)
	return Result.ok()
