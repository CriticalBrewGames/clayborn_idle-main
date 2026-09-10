class_name LazyCardSlot
extends Control

## Lightweight, fixed-size stand-in for a card. It gives GridContainer its final
## shape immediately while the real card resource and node tree stay unloaded.

const CARD_SIZE := Vector2(200, 370)

var resource_path: String
var hydrated: bool = false
var failed: bool = false


func setup(path: String) -> void:
	resource_path = path
	custom_minimum_size = CARD_SIZE
	size = CARD_SIZE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_redraw()


func get_card_id_hint() -> String:
	return resource_path.get_file().get_basename()


func mark_hydrated() -> void:
	hydrated = true
	queue_redraw()


func mark_failed() -> void:
	failed = true
	queue_redraw()


func _draw() -> void:
	if hydrated:
		return

	var background := Color("1b2d3b") if not failed else Color("3b2525")
	var inset := Color("193747") if not failed else Color("472b2b")
	draw_style_box(_placeholder_style(background), Rect2(Vector2.ZERO, size))
	draw_rect(Rect2(10, 14, size.x - 20, 40), inset, true)
	draw_rect(Rect2(10, 99, size.x - 20, 160), inset, true)
	draw_rect(Rect2(10, size.y - 70, size.x - 20, 45), inset, true)


func _placeholder_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.corner_radius_top_left = 8
	style.corner_radius_top_right = 8
	style.corner_radius_bottom_left = 8
	style.corner_radius_bottom_right = 8
	return style
