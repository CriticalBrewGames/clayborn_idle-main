## Opens UI popups from payload describers and announces their content nodes.
class_name PopupPresenter extends Node


signal popup_opened(popup_name: StringName, content: Control)
signal popup_closed(popup_name: StringName)

@onready var popup_base: PackedScene = preload("res://ui/features/popup/popup_ui.tscn")
@export var popup_layer: CanvasLayer

var _popups: Dictionary[StringName, PopupUi]


func match_resource(route: Route):
	var resource = route.popup_describer
	if resource.popup_name not in _popups.keys():
		var popup_instance = popup_base.instantiate()
		popup_layer.add_child(popup_instance)

		_popups.set(resource.popup_name, popup_instance)

		popup_instance.close_pressed.connect(_on_popup_close_pressed)

		popup_instance.inject_popup_describer(resource)
	else:
		var live_popup = _popups.get(resource.popup_name)
		live_popup.reset_popup(resource)

	popup_opened.emit(resource.popup_name, _popups[resource.popup_name].get_content())


func _on_popup_close_pressed(closed_popup: StringName) -> void:
	popup_closed.emit(closed_popup)
