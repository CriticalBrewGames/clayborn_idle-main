## Wires UI popup Save/Load/Options to IOGenerator and font scaling.
extends Node
class_name PopupIoPresenter

@onready var popup_base: PackedScene = preload("res://ui/features/popup/popup_ui.tscn")

@export var popup_ui: Control
@export var io_generator: IOGenerator
@export var font_scale_target: Node
@export var popup_layer: CanvasLayer

var _popups: Dictionary[StringName, PopupUi]

func setup(popup: Control, io: IOGenerator, font_target: Node = null) -> void:
	popup_ui = popup
	io_generator = io
	font_scale_target = font_target
	_connect()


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


func _ready() -> void:
	_connect()


func _connect() -> void:
	if popup_ui == null:
		return
	if popup_ui.has_signal("save_requested"):
		if not popup_ui.save_requested.is_connected(_on_popup_save):
			popup_ui.save_requested.connect(_on_popup_save)
	if popup_ui.has_signal("load_requested"):
		if not popup_ui.load_requested.is_connected(_on_popup_load):
			popup_ui.load_requested.connect(_on_popup_load)
	if popup_ui.has_signal("font_scale_changed") and font_scale_target:
		if not popup_ui.font_scale_changed.is_connected(_on_font_scale):
			popup_ui.font_scale_changed.connect(_on_font_scale)
	if io_generator and io_generator.has_signal("game_saved"):
		if not io_generator.game_saved.is_connected(_on_game_saved):
			io_generator.game_saved.connect(_on_game_saved)
	if popup_ui.has_signal("close_pressed"):
		if not popup_ui.close_pressed.is_connected(_on_close):
			popup_ui.close_pressed.connect(_on_close)


func open_mode(mode: String) -> void:
	if popup_ui == null:
		return
	popup_ui.visible = true
	match mode:
		"save":
			if io_generator:
				io_generator.save()
			if popup_ui.has_method("show_save"):
				popup_ui.show_save()
		"load":
			if popup_ui.has_method("show_load"):
				popup_ui.show_load()
		"options":
			if popup_ui.has_method("show_options"):
				popup_ui.show_options()


func _on_close() -> void:
	if popup_ui:
		popup_ui.visible = false


func _on_game_saved(save_json: String) -> void:
	if popup_ui and popup_ui.has_method("set_json_text"):
		popup_ui.set_json_text(save_json)


func _on_popup_save(_json_text: String) -> void:
	if io_generator:
		io_generator.save()


func _on_popup_load(json_text: String) -> void:
	if io_generator:
		io_generator.load_data(json_text)


func _on_font_scale(scale: float) -> void:
	if font_scale_target and font_scale_target.has_method("set_font_multiplier"):
		font_scale_target.set_font_multiplier(scale)
