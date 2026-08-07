class_name PopupIoPresenter extends Node


signal popup_opened(popup_name: StringName, content: Control)
signal popup_closed(popup_name: StringName)

const POPUP_SCENE := preload("res://main/popups/popup_scene.tscn")

@onready var popup_base: PackedScene = preload("res://ui/features/popup/popup_ui.tscn")
@export var popup_layer: CanvasLayer
@export var service_registry: ServiceRegistry

var _popups: Dictionary[StringName, PopupUi] = {}
var _injectables: Dictionary[StringName, InjectableScene] = {}


## Opens a popup from a Route. Builds: window → PopupScene (Injectable) → content.
## Returns the injectable so Router can bind outbound signals.
func match_resource(route: Route) -> InjectableScene:
	if route == null or route.popup_describer == null:
		push_warning("PopupIoPresenter: route missing popup_describer.")
		return null

	var describer: PopupDescriber = route.popup_describer
	var injectable: InjectableScene

	if describer.popup_name in _popups:
		var live_popup: PopupUi = _popups[describer.popup_name]
		live_popup.reset_popup(describer)
		injectable = _injectables.get(describer.popup_name)
		if injectable != null:
			_inject_deps(injectable, route.deps)
		popup_opened.emit(describer.popup_name, _content_control(injectable))
		return injectable

	var popup_instance: PopupUi = popup_base.instantiate() as PopupUi
	popup_layer.add_child(popup_instance)
	_popups[describer.popup_name] = popup_instance
	popup_instance.close_pressed.connect(_on_popup_close_pressed)

	popup_instance.apply_describer(describer)

	injectable = _create_injectable(route)
	var content := describer.content.instantiate()
	if injectable.has_method("mount_ui"):
		injectable.mount_ui(content)
	else:
		injectable.add_child(content)

	popup_instance.mount_content(injectable)
	_injectables[describer.popup_name] = injectable

	_inject_deps(injectable, route.deps)
	popup_opened.emit(describer.popup_name, _content_control(injectable))
	return injectable


func _create_injectable(route: Route) -> InjectableScene:
	if route.presenter != null:
		var instance = route.presenter.new()
		var typed := instance as InjectableScene
		if typed != null:
			return typed
		if instance is Node:
			(instance as Node).free()

	return POPUP_SCENE.instantiate() as InjectableScene


func _inject_deps(injectable: InjectableScene, deps: Array[StringName]) -> void:
	if injectable == null or service_registry == null:
		return
	if deps.is_empty():
		injectable.initialize_dependencies({})
		return

	var resolved := service_registry.resolve_dependencies(deps)
	if resolved.is_err():
		return
	injectable.initialize_dependencies(resolved.value() as Dictionary)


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
