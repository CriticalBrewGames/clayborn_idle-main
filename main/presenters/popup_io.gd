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


## Opens a popup from a Route. Builds: window → PopupScene (Injectable) → content.
## Injects deps before the injectable enters the tree (same order as SceneFactory).
## Returns Result.ok(InjectableScene) or Result.err(AppError).
func match_resource(route: Route) -> Result:
	if route == null or route.popup_describer == null:
		var err := AppError.new(
			DOMAIN,
			AppErrorCodes.PopupPresenter.MISSING_DESCRIBER,
			"Popup route is missing popup_describer.",
			{"route_id": route.id if route != null else &""},
			AppError.Severity.ERROR
		)
		ErrorBus.publish(err)
		return Result.err(err)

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

	if describer.popup_name in _popups:
		return _reopen_existing(route, describer)

	return _open_new(route, describer)


func _reopen_existing(route: Route, describer: PopupDescriber) -> Result:
	var injectable: InjectableScene = _injectables.get(describer.popup_name)
	if injectable == null or not is_instance_valid(injectable):
		_popups.erase(describer.popup_name)
		_injectables.erase(describer.popup_name)
		return _open_new(route, describer)

	var inject_result := _inject_deps(injectable, route.deps)
	if inject_result.is_err():
		return inject_result

	var live_popup: PopupUi = _popups[describer.popup_name]
	live_popup.reset_popup(describer)
	popup_opened.emit(describer.popup_name, _content_control(injectable))
	return Result.ok(injectable)


func _open_new(route: Route, describer: PopupDescriber) -> Result:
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

	popup_opened.emit(describer.popup_name, _content_control(injectable))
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


func _content_control(injectable: InjectableScene) -> Control:
	if injectable == null:
		return null
	if injectable.has_method("get_mounted_ui"):
		var mounted: Control = injectable.get_mounted_ui()
		if mounted != null:
			return mounted
	return injectable as Control


func _on_popup_close_pressed(closed_popup: StringName) -> void:
	popup_closed.emit(closed_popup)
