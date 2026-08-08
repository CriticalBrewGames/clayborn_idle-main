class_name PopupIoPresenter extends Node


signal popup_opened(popup_name: StringName, content: Control)
signal popup_closed(popup_name: StringName)

const DOMAIN: StringName = &"PopupIoPresenter"
const POPUP_SCENE := preload("res://main/popups/popup_scene.tscn")

@onready var popup_base: PackedScene = preload("res://main/popups/popup_ui.tscn")
@export var popup_layer: CanvasLayer
@export var service_registry: ServiceRegistry

var _popups: Dictionary[StringName, PopupUi] = {}
var _injectables: Dictionary[StringName, InjectableScene] = {}


## Opens a popup from a Route.
## Prefer packed `route.scene` (PopupUi → PopupScene → content). Describer + mount_ui
## remains only when shell/content are chosen at runtime.
## Returns Result.ok(InjectableScene) or Result.err(AppError).
func match_resource(route: Route) -> Result:
	if route == null:
		var err := AppError.new(
			DOMAIN,
			AppErrorCodes.PopupPresenter.MISSING_CONTENT,
			"Popup route is null.",
			{},
			AppError.Severity.ERROR
		)
		ErrorBus.publish(err)
		return Result.err(err)

	if popup_layer == null or not is_instance_valid(popup_layer):
		var err := AppError.new(
			DOMAIN,
			AppErrorCodes.PopupPresenter.MISSING_LAYER,
			"PopupIoPresenter.popup_layer is missing.",
			{"route_id": route.id},
			AppError.Severity.ERROR
		)
		ErrorBus.publish(err)
		return Result.err(err)

	if route.scene != null:
		return _open_packed(route)

	if route.popup_describer == null:
		var err := AppError.new(
			DOMAIN,
			AppErrorCodes.PopupPresenter.MISSING_DESCRIBER,
			"Popup route needs route.scene (packed) or popup_describer (runtime).",
			{"route_id": route.id},
			AppError.Severity.ERROR
		)
		ErrorBus.publish(err)
		return Result.err(err)

	return _open_from_describer(route)


func _open_packed(route: Route) -> Result:
	var popup_key := _packed_popup_key(route)
	if popup_key in _popups:
		return _reopen_packed(route, popup_key)

	var instance := route.scene.instantiate()
	var popup := instance as PopupUi
	if popup == null or not is_instance_valid(popup):
		if instance is Node:
			(instance as Node).free()
		var err := AppError.new(
			DOMAIN,
			AppErrorCodes.PopupPresenter.MISSING_CONTENT,
			"Packed popup scene for '%s' did not instantiate as PopupUi." % route.id,
			{"route_id": route.id, "scene": route.scene.resource_path},
			AppError.Severity.ERROR
		)
		ErrorBus.publish(err)
		return Result.err(err)

	if popup.popup_name.is_empty() and popup.scene_name.is_empty():
		popup.popup_name = route.id
	popup_key = popup.popup_name if not popup.popup_name.is_empty() else popup.scene_name

	var injectable := popup.get_injectable()
	if injectable == null:
		popup.free()
		var err := AppError.new(
			DOMAIN,
			AppErrorCodes.PopupPresenter.INJECTABLE_FAILED,
			"Packed popup '%s' is missing an InjectableScene under ContentHost." % popup_key,
			{"route_id": route.id, "popup_name": popup_key},
			AppError.Severity.ERROR
		)
		ErrorBus.publish(err)
		return Result.err(err)

	var inject_result := _inject_deps(injectable, route.deps)
	if inject_result.is_err():
		popup.free()
		return inject_result

	popup_layer.add_child(popup)
	popup.close_pressed.connect(_on_popup_close_pressed)
	if route.popup_describer != null:
		popup.apply_describer(route.popup_describer)
	_popups[popup_key] = popup
	_injectables[popup_key] = injectable

	popup_opened.emit(popup_key, popup.get_content())
	return Result.ok(injectable)


func _reopen_packed(route: Route, popup_key: StringName) -> Result:
	var injectable: InjectableScene = _injectables.get(popup_key)
	var live_popup: PopupUi = _popups.get(popup_key)
	if injectable == null or not is_instance_valid(injectable) \
			or live_popup == null or not is_instance_valid(live_popup):
		_popups.erase(popup_key)
		_injectables.erase(popup_key)
		return _open_packed(route)

	var inject_result := _inject_deps(injectable, route.deps)
	if inject_result.is_err():
		return inject_result

	live_popup.reset_popup(route.popup_describer)
	popup_opened.emit(popup_key, live_popup.get_content())
	return Result.ok(injectable)


func _packed_popup_key(route: Route) -> StringName:
	## Peek existing map by route id aliases used as popup_name in packed scenes.
	for key in [&"save_popup", &"inventory_popup", &"gear_popup", route.id]:
		if key in _popups:
			return key
	return route.id


func _open_from_describer(route: Route) -> Result:
	var describer: PopupDescriber = route.popup_describer
	if describer.content == null:
		var err := AppError.new(
			DOMAIN,
			AppErrorCodes.PopupPresenter.MISSING_CONTENT,
			"PopupDescriber '%s' has no content PackedScene." % describer.popup_name,
			{"popup_name": describer.popup_name, "route_id": route.id},
			AppError.Severity.ERROR
		)
		ErrorBus.publish(err)
		return Result.err(err)

	if describer.popup_name in _popups:
		return _reopen_describer(route, describer)

	return _assemble_from_describer(route, describer)


func _reopen_describer(route: Route, describer: PopupDescriber) -> Result:
	var injectable: InjectableScene = _injectables.get(describer.popup_name)
	if injectable == null or not is_instance_valid(injectable):
		_popups.erase(describer.popup_name)
		_injectables.erase(describer.popup_name)
		return _assemble_from_describer(route, describer)

	var inject_result := _inject_deps(injectable, route.deps)
	if inject_result.is_err():
		return inject_result

	var live_popup: PopupUi = _popups[describer.popup_name]
	live_popup.reset_popup(describer)
	popup_opened.emit(describer.popup_name, _content_control(injectable, live_popup))
	return Result.ok(injectable)


## Runtime assembly: window + injectable + content via mount_ui.
func _assemble_from_describer(route: Route, describer: PopupDescriber) -> Result:
	var injectable := _create_injectable(route)
	if injectable == null or not is_instance_valid(injectable):
		var err := AppError.new(
			DOMAIN,
			AppErrorCodes.PopupPresenter.INJECTABLE_FAILED,
			"Failed to create popup InjectableScene for '%s'." % route.id,
			{"route_id": route.id},
			AppError.Severity.ERROR
		)
		ErrorBus.publish(err)
		return Result.err(err)

	var content := describer.content.instantiate()
	if content == null or not is_instance_valid(content):
		injectable.free()
		var err := AppError.new(
			DOMAIN,
			AppErrorCodes.PopupPresenter.MISSING_CONTENT,
			"PopupDescriber '%s' content failed to instantiate." % describer.popup_name,
			{"popup_name": describer.popup_name, "route_id": route.id},
			AppError.Severity.ERROR
		)
		ErrorBus.publish(err)
		return Result.err(err)

	if injectable.has_method("mount_ui"):
		injectable.mount_ui(content)
	else:
		injectable.add_child(content)

	# Inject before entering the tree so _ready sees dependencies.
	var inject_result := _inject_deps(injectable, route.deps)
	if inject_result.is_err():
		injectable.free()
		return inject_result

	var popup_instance: PopupUi = popup_base.instantiate() as PopupUi
	popup_layer.add_child(popup_instance)
	_popups[describer.popup_name] = popup_instance
	popup_instance.close_pressed.connect(_on_popup_close_pressed)
	popup_instance.apply_describer(describer)
	popup_instance.mount_content(injectable)
	_injectables[describer.popup_name] = injectable

	popup_opened.emit(describer.popup_name, _content_control(injectable, popup_instance))
	return Result.ok(injectable)


func _create_injectable(route: Route) -> InjectableScene:
	if route.presenter != null:
		var instance = route.presenter.new()
		var typed := instance as InjectableScene
		if typed != null:
			return typed
		if instance is Node:
			(instance as Node).free()

	return POPUP_SCENE.instantiate() as InjectableScene


func _inject_deps(injectable: InjectableScene, deps: Array[StringName]) -> Result:
	if injectable == null:
		var err := AppError.new(
			DOMAIN,
			AppErrorCodes.PopupPresenter.INJECTABLE_FAILED,
			"Cannot inject dependencies into a null InjectableScene.",
			{},
			AppError.Severity.ERROR
		)
		ErrorBus.publish(err)
		return Result.err(err)

	if deps.is_empty():
		injectable.initialize_dependencies({})
		return Result.ok()

	if service_registry == null:
		var err := AppError.new(
			DOMAIN,
			AppErrorCodes.PopupPresenter.SERVICE_REGISTRY_MISSING,
			"PopupIoPresenter.service_registry is missing; cannot inject deps.",
			{"deps": deps},
			AppError.Severity.ERROR
		)
		ErrorBus.publish(err)
		return Result.err(err)

	var resolved := service_registry.resolve_dependencies(deps)
	if resolved.is_err():
		return resolved

	injectable.initialize_dependencies(resolved.value() as Dictionary)
	return Result.ok()


func _content_control(injectable: InjectableScene, popup: PopupUi = null) -> Control:
	if popup != null:
		var from_popup := popup.get_content()
		if from_popup != null:
			return from_popup
	if injectable == null:
		return null
	if injectable.has_method("get_mounted_ui"):
		return injectable.get_mounted_ui()
	for child in injectable.get_children():
		if child is Control:
			return child as Control
	return null


func _on_popup_close_pressed(closed_popup: StringName) -> void:
	popup_closed.emit(closed_popup)
