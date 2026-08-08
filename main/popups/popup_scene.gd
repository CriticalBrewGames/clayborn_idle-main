## Middle layer for popups: DI + outbound signals, hosts the popup content scene.
## Tree order: PopupUi (window) → PopupScene (this) → content PackedScene.
## Prefer packing content as a child in the editor; mount_ui is for runtime pairing only.
extends InjectableScene
class_name PopupScene

var _content: Control


func _ready() -> void:
	if _content == null:
		_content = _first_control_child()
	super._ready()


## Runtime pairing only — skip when content is already a child in the packed scene.
func mount_ui(ui: Node) -> void:
	_content = ui as Control
	if ui == null:
		return
	if ui.get_parent() != self:
		add_child(ui)
	if _content:
		_content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_content.size_flags_vertical = Control.SIZE_EXPAND_FILL


func get_mounted_ui() -> Control:
	if _content == null or not is_instance_valid(_content):
		_content = _first_control_child()
	return _content


func _first_control_child() -> Control:
	for child in get_children():
		if child is Control:
			return child as Control
	return null
