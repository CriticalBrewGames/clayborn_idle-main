## Middle layer for popups: DI + outbound signals, hosts the popup content scene.
## Tree order: PopupUi (window) → PopupScene (this) → content PackedScene.
extends InjectableScene
class_name PopupScene

var _content: Control


func mount_ui(ui: Node) -> void:
	_content = ui as Control
	if ui == null:
		return
	add_child(ui)
	if _content:
		_content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_content.size_flags_vertical = Control.SIZE_EXPAND_FILL


func get_mounted_ui() -> Control:
	return _content
