## Wires UI popup Save/Load/Options to IOGenerator and font scaling.
extends Node
class_name PopupIoPresenter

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
			
			popup_instance.close_pressed.connect(_remove_popup)
			
			popup_instance.inject_popup_describer(resource)
		else:
			var live_popup = _popups.get(resource.popup_name)
			live_popup.reset_popup(resource)
		


func _remove_popup(scene_to_delete: StringName):
	_popups.erase(scene_to_delete)
