## Opens UI popups from payload describers and announces their content nodes.
extends Node
class_name PopupIoPresenter

## Emitted whenever a popup is (re)shown; `content` is the popup's content root.
signal popup_opened(popup_name: StringName, content: Control)
## Emitted when the user closes a popup. The popup is hidden, not freed.
signal popup_closed(popup_name: StringName)

@onready var popup_base: PackedScene = preload("res://ui/features/popup/popup_ui.tscn")

@export var io_generator: IOGenerator
@export var popup_layer: CanvasLayer

var _popups: Dictionary[StringName, PopupUi]


func match_resource(recived_payload: StringName):
	var resource: PopupDescriber = PopupLinks.get_resource(recived_payload)

	if resource:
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
