## Main-owned popup window chrome. Holds title/close/drag and hosts packed InjectableScene content.
## Stable popups bake PopupScene + content under ContentHost in the editor (no mount_ui).
class_name PopupUi extends Control

signal close_pressed(scene_name: StringName)

@export var popup_name: StringName:
	set(value):
		popup_name = value
		scene_name = value

@onready var title_label: Label = $TilePanel/Label
@onready var close_button: Button = $TilePanel/Button
@onready var content_host: Control = $ContentHost

## Legacy alias used by close signal / MainInventories popup keys.
var scene_name: StringName
var _content: Control


func _ready() -> void:
	if not popup_name.is_empty():
		scene_name = popup_name
	elif not scene_name.is_empty():
		popup_name = scene_name
	close_button.pressed.connect(_close_request)


func _close_request() -> void:
	visible = false
	close_pressed.emit(scene_name)


## Window chrome only (title / size / position). Prefer baking these into the packed scene.
func apply_describer(describer: PopupDescriber) -> void:
	popup_name = describer.popup_name
	_setup_visuals(
		describer.size,
		describer.position,
		describer.popup_title
	)


## Apply window chrome when opening a packed popup without a describer.
func apply_window(title: String, window_size: Vector2, window_position: Vector2) -> void:
	_setup_visuals(window_size, window_position, title)


## Mount an already-built content node (runtime pairing only).
func mount_content(node: Node) -> void:
	if node == null:
		return
	var host := _content_host()
	if host == null:
		return
	host.add_child(node)
	if node is Control:
		var control := node as Control
		control.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		control.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_content = null


## Re-show an already built popup; the live content instance is kept.
func reset_popup(describer: PopupDescriber = null) -> void:
	if describer != null:
		popup_name = describer.popup_name
		_setup_visuals(
			describer.size,
			describer.position,
			describer.popup_title
		)
	visible = true


func get_content() -> Control:
	if _content != null and is_instance_valid(_content):
		return _content
	_content = _resolve_content()
	return _content


## Safe before _ready — PopupIo resolves the injectable after instantiate().
func get_injectable() -> InjectableScene:
	var host := _content_host()
	if host == null:
		return null
	for child in host.get_children():
		if child is InjectableScene:
			return child as InjectableScene
	return null


func _content_host() -> Control:
	if content_host != null:
		return content_host
	return get_node_or_null("ContentHost") as Control


func _title_label() -> Label:
	if title_label != null:
		return title_label
	return get_node_or_null("TilePanel/Label") as Label


func _resolve_content() -> Control:
	var injectable := get_injectable()
	if injectable != null and injectable.has_method("get_mounted_ui"):
		var mounted: Control = injectable.get_mounted_ui()
		if mounted != null:
			return mounted
	if injectable != null:
		for child in injectable.get_children():
			if child is Control:
				return child as Control
	var host := _content_host()
	if host != null:
		for child in host.get_children():
			if child is Control and not (child is InjectableScene):
				return child as Control
	return null


func _setup_visuals(window_size: Vector2, window_position: Vector2, title: String) -> void:
	self.size = window_size
	self.position = window_position
	var label := _title_label()
	if label and not title.is_empty():
		label.text = title
