## Thin Main bootstrap. Scene places UI panels directly; presenters own wiring.
extends Node

@export var font_multiplier: float = 1.0

@onready var io_generator: IOGenerator = $IOGenerator
@onready var ui_manager: UiManager = $UiManager
@onready var scene_factory: SceneFactory = $SceneFactory
@onready var player_skill_manager: PlayerSkillLevelManager = $PlayerSkillLevelManager
@onready var player_stats_manager: PlayerStatsManager = $PlayerStatsManager
@onready var player_resource_manager: PlayerResourceManager = $PlayerResourceManager
@onready var effect_manager: EffectManager = $EffectManager
@onready var activity_manager: ActivityManager = $ActivityManager
@onready var inventory: MainInventories = $Inventory

@onready var side_bar: Control = $UI/HBox/SideBar
@onready var content: Control = $UI/HBox/VBox/Content
@onready var inventory_panel: Control = $UI/HBox/VBox/BottomRow/InventoryPanel
@onready var activity_tracker: Control = $UI/HBox/VBox/BottomRow/Activities
@onready var popup_ui: Control = $PopupLayer/PopupUi
@onready var inventory_popup_ui: Control = $PopupLayer/InventoryPopupUi

@onready var side_bar_nav: SideBarNav = $Presenters/SideBarNav
@onready var side_bar_skills: SideBarSkillsPresenter = $Presenters/SideBarSkills
@onready var activity_hud: ActivityHudPresenter = $Presenters/ActivityHud
@onready var popup_io: PopupIoPresenter = $Presenters/PopupIo
@onready var inventory_wiring: InventoryWiringPresenter = $Presenters/InventoryWiring
@onready var inventory_popup: InventoryPopupPresenter = $Presenters/InventoryPopup


func _ready() -> void:
	scale_all_fonts(get_tree().root)
	get_tree().node_added.connect(_on_node_added)

	ui_manager.content_host = content

	popup_io.setup(popup_ui, io_generator, self)
	side_bar_nav.setup(side_bar, scene_factory, popup_io)
	side_bar_skills.setup(side_bar, player_skill_manager)
	activity_hud.setup(activity_manager, activity_tracker)
	inventory_wiring.setup(
		inventory,
		player_stats_manager,
		player_resource_manager,
		effect_manager,
		player_skill_manager,
	)
	inventory_popup.setup(
		inventory_panel,
		inventory_popup_ui,
		player_stats_manager,
		player_resource_manager,
	)

	if popup_ui:
		popup_ui.visible = false
	if inventory_popup_ui:
		inventory_popup_ui.visible = false


func set_font_multiplier(new_multiplier: float) -> void:
	font_multiplier = new_multiplier
	_rescale_all_fonts(get_tree().root)


func _rescale_all_fonts(node: Node) -> void:
	_rescale_single_node(node)
	for child in node.get_children():
		_rescale_all_fonts(child)


func _rescale_single_node(node: Node) -> void:
	if not (node is Label or node is Button or node is RichTextLabel or node is LineEdit or node is TextEdit):
		return
	if not node.is_in_group("scalable_text"):
		return

	var font_size_keys: PackedStringArray = PackedStringArray()
	if node is RichTextLabel:
		font_size_keys = PackedStringArray([
			"normal_font_size", "bold_font_size", "italics_font_size",
			"bold_italics_font_size", "mono_font_size",
		])
	else:
		font_size_keys = PackedStringArray(["font_size"])

	for key in font_size_keys:
		var original_size: int = 0
		if node.has_meta("original_font_size_" + key):
			original_size = node.get_meta("original_font_size_" + key)
		else:
			var current_size: int = node.get_theme_font_size(key)
			if current_size <= 0:
				continue
			if node.has_theme_font_size_override(key):
				var old_multiplier = node.get_meta("last_multiplier") if node.has_meta("last_multiplier") else 1.0
				if old_multiplier > 0 and old_multiplier != 1.0:
					original_size = int(current_size / old_multiplier)
				else:
					original_size = current_size
			else:
				original_size = current_size
			node.set_meta("original_font_size_" + key, original_size)

		if original_size <= 0:
			continue
		node.add_theme_font_size_override(key, int(original_size * font_multiplier))
		node.set_meta("last_multiplier", font_multiplier)

	if node is Label and node.label_settings != null:
		var original_size_key = "original_label_settings_font_size"
		var rescale_original_size: int = 0
		if node.has_meta(original_size_key):
			rescale_original_size = node.get_meta(original_size_key)
		else:
			var current_size = node.label_settings.font_size
			var old_multiplier = node.get_meta("last_multiplier") if node.has_meta("last_multiplier") else 1.0
			if old_multiplier > 0 and old_multiplier != 1.0:
				rescale_original_size = int(current_size / old_multiplier)
			else:
				rescale_original_size = current_size
			node.set_meta(original_size_key, rescale_original_size)
			if node.label_settings.resource_path.is_empty() or node.label_settings.resource_path.begins_with("uid://"):
				node.label_settings = node.label_settings.duplicate()
		if rescale_original_size > 0:
			node.label_settings.font_size = int(rescale_original_size * font_multiplier)
			node.set_meta("last_multiplier", font_multiplier)


func _on_node_added(node: Node) -> void:
	_scale_single_node.call_deferred(node)


func _scale_single_node(node: Node) -> void:
	if not (node is Label or node is Button or node is RichTextLabel or node is LineEdit or node is TextEdit):
		return
	var font_size_keys: PackedStringArray = PackedStringArray()
	if node is RichTextLabel:
		font_size_keys = PackedStringArray([
			"normal_font_size", "bold_font_size", "italics_font_size",
			"bold_italics_font_size", "mono_font_size",
		])
	else:
		font_size_keys = PackedStringArray(["font_size"])

	if not node.is_in_group("scalable_text"):
		var smallest_size := 0
		for key in font_size_keys:
			var s: int = node.get_theme_font_size(key)
			if s > 0 and (smallest_size == 0 or s < smallest_size):
				smallest_size = s
		if node is Label and node.label_settings != null:
			var label_size: int = node.label_settings.font_size
			if label_size > 0 and (smallest_size == 0 or label_size < smallest_size):
				smallest_size = label_size
		if smallest_size > 0 and smallest_size < 20:
			node.add_to_group("scalable_text")

	if not node.is_in_group("scalable_text"):
		return
	if node.has_meta("scaled"):
		return

	for key in font_size_keys:
		var current_size: int = node.get_theme_font_size(key)
		if current_size <= 0:
			continue
		if not node.has_meta("original_font_size_" + key):
			node.set_meta("original_font_size_" + key, current_size)
		node.add_theme_font_size_override(key, int(current_size * font_multiplier))

	if node is Label and node.label_settings != null:
		var original_size_key = "original_label_settings_font_size"
		var stored_original_size: int = 0
		if not node.has_meta(original_size_key):
			stored_original_size = node.label_settings.font_size
			node.set_meta(original_size_key, stored_original_size)
			node.label_settings = node.label_settings.duplicate()
		else:
			stored_original_size = node.get_meta(original_size_key)
		node.label_settings.font_size = int(stored_original_size * font_multiplier)

	node.set_meta("scaled", true)


func scale_all_fonts(node: Node) -> void:
	_scale_single_node(node)
	for child in node.get_children():
		scale_all_fonts(child)
