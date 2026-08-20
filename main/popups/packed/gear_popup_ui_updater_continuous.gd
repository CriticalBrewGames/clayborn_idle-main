extends UIUpdaterContinuous

@onready var popup: Control = $".."

func _update_gui_dynamic(viewport_size: Vector2) -> void:
	var rect := popup.get_rect()
	popup.position = Vector2(
		clampf(popup.position.x, 0.0, maxf(0.0, viewport_size.x - rect.size.x)),
		clampf(popup.position.y, 0.0, maxf(0.0, viewport_size.y - rect.size.y))
	)
