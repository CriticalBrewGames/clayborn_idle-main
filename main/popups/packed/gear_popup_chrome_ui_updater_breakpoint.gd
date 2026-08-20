extends UIUpdaterBreakpoint

signal threshold_reached

@onready var popup_main = $".."
@onready var content = $"../ContentHost/PopupScene/GearPanel"

const MIN_POPUP_SIZE: Vector2 = Vector2(350, 440)
const MAX_POPUP_SIZE: Vector2 = Vector2(700, 480)

const MIN_CONTENT_SIZE: Vector2 = Vector2(320, 380)
const MAX_CONTENT_SIZE: Vector2 = Vector2(670, 540)

func _update_gui_bp(new_breakpoint: BreakpointsSchemas.Breakpoint) -> void:
	match new_breakpoint:
		BreakpointsSchemas.Breakpoint.SM:
			popup_main.custom_maximum_size = MIN_POPUP_SIZE
			content.custom_maximum_size = MIN_CONTENT_SIZE
		BreakpointsSchemas.Breakpoint.MD:
			popup_main.custom_maximum_size = MAX_POPUP_SIZE
			content.custom_maximum_size = MAX_CONTENT_SIZE
		BreakpointsSchemas.Breakpoint.XL:
			threshold_reached.emit()
