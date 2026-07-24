extends Node
class_name UiScaleController


func _ready() -> void:
	UiControllerService.controllers.append(self)

func default_style():
	assert(false, "No default style implmenation for this componenet")


func compact_style():
	assert(false, "No compact style implmenation for this componenet")
