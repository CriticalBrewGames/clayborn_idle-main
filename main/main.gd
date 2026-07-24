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
@onready var skill_trees: SkillTrees = $SkillTrees

@onready var side_bar_host: Control = $UI/HBox/SideBarHost
@onready var content_host: Control = $UI/HBox/VBox/ContentHost
@onready var inventory_host: Control = $UI/HBox/VBox/BottomRow/InventoryHost
@onready var activity_host: Control = $UI/HBox/VBox/BottomRow/ActivityHost
@onready var popup_host: Control = $PopupLayer/PopupHost

const SIDE_BAR_SCENE := preload("res://ui/features/side_bar/side_bar.tscn")
const ACTIVITY_SCENE := preload("res://ui/features/activity/activities.tscn")
const POPUP_SCENE := preload("res://ui/features/popup/popup_ui.tscn")

var side_bar: Control
var activity_tracker: Control
var popup_ui: Control

const SKILL_OPEN_ORDER := [
	"mining", "fishing", "cooking", "smithing", "thief",
	"combat", "attack", "strength", "defence", "vitality", "dexterity",
]


func _ready() -> void:
	# 1. Scale everything already in the scene
	scale_all_fonts(get_tree().root)

	# 2. Listen for ANY new node added to the game tree
	get_tree().node_added.connect(_on_node_added)

	_bootstrap_ui()
	_wire_managers()
	_wire_sidebar_skills()
	_wire_popup()
	_wire_inventory_signals()
	_wire_activity_tracker()
	_push_initial_skills()


func _bootstrap_ui() -> void:
	ui_manager.content_host = content_host

	side_bar = SIDE_BAR_SCENE.instantiate()
	side_bar_host.add_child(side_bar)
	side_bar.set_anchors_preset(Control.PRESET_FULL_RECT)
	side_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	side_bar.size_flags_vertical = Control.SIZE_EXPAND_FILL

	activity_tracker = ACTIVITY_SCENE.instantiate()
	activity_host.add_child(activity_tracker)
	activity_tracker.set_anchors_preset(Control.PRESET_FULL_RECT)

	popup_ui = POPUP_SCENE.instantiate()
	popup_host.add_child(popup_ui)
	popup_ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	popup_ui.visible = false


func _wire_managers() -> void:
	if inventory:
		inventory.inventory_host_path = inventory.get_path_to(inventory_host) if inventory_host else NodePath()
		# Prefer absolute path for reliability after tree build
		inventory.inventory_host_path = inventory_host.get_path() if inventory_host else NodePath()
		inventory.player_stat_manager = player_stats_manager
		inventory.player_resource_manager = player_resource_manager
		inventory.effect_manager = effect_manager


func _wire_sidebar_skills() -> void:
	if side_bar and side_bar.has_signal("skill_selected"):
		side_bar.skill_selected.connect(_on_skill_selected)
	_wire_utility_and_bottom_buttons()


func _wire_utility_and_bottom_buttons() -> void:
	# Utility / bottom buttons in side bar are chrome — bind by name heuristics.
	var buttons: Array = []
	_collect_buttons(side_bar, buttons)
	for btn in buttons:
		if not (btn is BaseButton):
			continue
		var label := str(btn.name).to_lower()
		var text := str(btn.text).to_lower() if "text" in btn else ""
		var key := label if label != "" else text
		if "save" in key or "save" in text:
			btn.pressed.connect(func(): _open_popup_mode("save"))
		elif "load" in key or "load" in text:
			btn.pressed.connect(func(): _open_popup_mode("load"))
		elif "option" in key or "option" in text:
			btn.pressed.connect(func(): _open_popup_mode("options"))
		elif "bank" in key or "bank" in text:
			btn.pressed.connect(func(): scene_factory.open_based_on_string("bank"))
		elif "quest" in key or "quest" in text:
			btn.pressed.connect(func(): scene_factory.open_based_on_string("quest"))
		elif "shop" in key or "shop" in text:
			btn.pressed.connect(func(): scene_factory.open_based_on_string("shop"))
		elif "combat" in key or "combat" in text:
			btn.pressed.connect(func(): scene_factory.open_based_on_string("combat"))


func _collect_buttons(node: Node, out: Array) -> void:
	if node is BaseButton:
		out.append(node)
	for child in node.get_children():
		_collect_buttons(child, out)


func _on_skill_selected(skill_id: String) -> void:
	var mapped := skill_id
	if mapped == "attack" or mapped == "strength" or mapped == "defence" \
			or mapped == "vitality" or mapped == "dexterity":
		mapped = "combat"
	if mapped in scene_factory.SCENE_MAPPING:
		scene_factory.open_based_on_string(mapped)
	else:
		push_warning("No scene mapping for skill_id=%s" % skill_id)


func _wire_popup() -> void:
	if popup_ui == null:
		return
	if popup_ui.has_signal("save_requested"):
		popup_ui.save_requested.connect(_on_popup_save)
	if popup_ui.has_signal("load_requested"):
		popup_ui.load_requested.connect(_on_popup_load)
	if popup_ui.has_signal("font_scale_changed"):
		popup_ui.font_scale_changed.connect(set_font_multiplier)
	if io_generator and io_generator.has_signal("game_saved"):
		io_generator.game_saved.connect(_on_game_saved)


func _open_popup_mode(mode: String) -> void:
	if popup_ui == null:
		return
	popup_ui.visible = true
	match mode:
		"save":
			io_generator.save()
			if popup_ui.has_method("show_save"):
				popup_ui.show_save()
		"load":
			if popup_ui.has_method("show_load"):
				popup_ui.show_load()
		"options":
			if popup_ui.has_method("show_options"):
				popup_ui.show_options()


func _on_game_saved(save_json: String) -> void:
	if popup_ui and popup_ui.has_method("set_json_text"):
		popup_ui.set_json_text(save_json)


func _on_popup_save(_json_text: String) -> void:
	# Re-gather fresh save into the text box (UI may edit, but persistence is clipboard-style).
	io_generator.save()


func _on_popup_load(json_text: String) -> void:
	io_generator.load_data(json_text)


func _wire_inventory_signals() -> void:
	if inventory == null:
		return
	if not inventory.item_added_to_player.is_connected(player_stats_manager._on_equip_item_stack_added):
		inventory.item_added_to_player.connect(player_stats_manager._on_equip_item_stack_added)
	if not inventory.item_removed_to_player.is_connected(player_stats_manager._on_equip_item_stack_removed):
		inventory.item_removed_to_player.connect(player_stats_manager._on_equip_item_stack_removed)
	if inventory.has_signal("heal") and player_resource_manager.has_method("heal"):
		if not inventory.heal.is_connected(player_resource_manager.heal):
			inventory.heal.connect(player_resource_manager.heal)
	if inventory.has_signal("apply_effect"):
		if not inventory.apply_effect.is_connected(effect_manager._on_inventory_apply_effect):
			inventory.apply_effect.connect(effect_manager._on_inventory_apply_effect)
	# EffectManager → PlayerStatsManager (pass Effect definition)
	if not effect_manager.effect_applied.is_connected(_on_effect_applied_stats):
		effect_manager.effect_applied.connect(_on_effect_applied_stats)
	if not effect_manager.effect_expired.is_connected(_on_effect_expired_stats):
		effect_manager.effect_expired.connect(_on_effect_expired_stats)
	if player_skill_manager and not player_skill_manager.level_up.is_connected(player_stats_manager._on_level_up):
		player_skill_manager.level_up.connect(player_stats_manager._on_level_up)


func _on_effect_applied_stats(active_effect: ActiveEffect) -> void:
	if active_effect and active_effect.definition:
		player_stats_manager._on_effect_applied(active_effect.definition)


func _on_effect_expired_stats(active_effect: ActiveEffect) -> void:
	if active_effect and active_effect.definition:
		player_stats_manager._on_effect_expired(active_effect.definition)


func _wire_activity_tracker() -> void:
	if activity_manager == null or activity_tracker == null:
		return
	if not activity_manager.activity_started.is_connected(_on_activity_started):
		activity_manager.activity_started.connect(_on_activity_started)
	if not activity_manager.activity_ended.is_connected(_on_activity_ended):
		activity_manager.activity_ended.connect(_on_activity_ended)


func _on_activity_started(activity: IActivityStrategy) -> void:
	if activity_tracker == null or not activity_tracker.has_method("set_activity"):
		return
	var data: Dictionary = activity.get_data() if activity.has_method("get_data") else {}
	var type_name := str(activity.get_type())
	activity_tracker.set_activity(type_name, str(data.get("name", type_name)), 0.0)
	if data.get("sprite") is Texture2D and activity_tracker.has_method("set_activity_icon"):
		activity_tracker.set_activity_icon(type_name, data["sprite"])


func _on_activity_ended(activity: IActivityStrategy, _reason) -> void:
	if activity_tracker and activity_tracker.has_method("clear_activity"):
		activity_tracker.clear_activity(str(activity.get_type()))


func _push_initial_skills() -> void:
	if side_bar == null or player_skill_manager == null:
		return
	var skills: Array[Skill] = player_skill_manager.get_all_skill()
	var payload: Array = []
	for skill in skills:
		payload.append({
			"skill_id": skill.skill_id,
			"name": skill.skill_name,
			"level": player_skill_manager.get_skill_level(skill.skill_id),
			"xp": skill.current_xp,
			"icon": skill.skill_icon,
		})
	if side_bar.has_method("update_skills"):
		side_bar.update_skills(payload)
	if not player_skill_manager.xp_added.is_connected(_on_skill_xp):
		player_skill_manager.xp_added.connect(_on_skill_xp)
	if not player_skill_manager.level_up.is_connected(_on_skill_level):
		player_skill_manager.level_up.connect(_on_skill_level)


func _on_skill_xp(skill_id: String, total_xp: float) -> void:
	if side_bar and side_bar.has_method("update_skill"):
		side_bar.update_skill(skill_id, {
			"skill_id": skill_id,
			"xp": total_xp,
			"level": player_skill_manager.get_skill_level(skill_id),
		})


func _on_skill_level(skill_id: String, level: int) -> void:
	if side_bar and side_bar.has_method("set_skill_level"):
		side_bar.set_skill_level(skill_id, level)


func set_font_multiplier(new_multiplier: float) -> void:
	font_multiplier = new_multiplier
	# Re-scale all fonts with the new multiplier
	_rescale_all_fonts(get_tree().root)


func _rescale_all_fonts(node: Node) -> void:
	_rescale_single_node(node)
	for child in node.get_children():
		_rescale_all_fonts(child)


func _rescale_single_node(node: Node) -> void:
	if node is Label or node is Button or node is RichTextLabel or node is LineEdit or node is TextEdit:
		if not node.is_in_group("scalable_text"):
			return
		
		var font_size_keys: PackedStringArray = PackedStringArray()
		if node is RichTextLabel:
			font_size_keys = PackedStringArray([
				"normal_font_size",
				"bold_font_size",
				"italics_font_size",
				"bold_italics_font_size",
				"mono_font_size",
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
			
			var new_size := int(original_size * font_multiplier)
			node.add_theme_font_size_override(key, new_size)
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
					var new_label_settings = node.label_settings.duplicate()
					node.label_settings = new_label_settings
			
			if rescale_original_size > 0:
				node.label_settings.font_size = int(rescale_original_size * font_multiplier)
				node.set_meta("last_multiplier", font_multiplier)

func _on_node_added(node: Node):
	_scale_single_node.call_deferred(node)

func _scale_single_node(node: Node):
	if node is Label or node is Button or node is RichTextLabel or node is LineEdit or node is TextEdit:
		var font_size_keys: PackedStringArray = PackedStringArray()
		if node is RichTextLabel:
			font_size_keys = PackedStringArray([
				"normal_font_size",
				"bold_font_size",
				"italics_font_size",
				"bold_italics_font_size",
				"mono_font_size",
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

		if not node.has_meta("scaled"):
			for key in font_size_keys:
				var current_size: int = node.get_theme_font_size(key)
				if current_size <= 0:
					continue
				if not node.has_meta("original_font_size_" + key):
					node.set_meta("original_font_size_" + key, current_size)
				var new_size := int(current_size * font_multiplier)
				node.add_theme_font_size_override(key, new_size)
			
			if node is Label and node.label_settings != null:
				var original_size_key = "original_label_settings_font_size"
				var stored_original_size: int = 0
				if not node.has_meta(original_size_key):
					stored_original_size = node.label_settings.font_size
					node.set_meta(original_size_key, stored_original_size)
					var new_label_settings = node.label_settings.duplicate()
					node.label_settings = new_label_settings
				else:
					stored_original_size = node.get_meta(original_size_key)
				node.label_settings.font_size = int(stored_original_size * font_multiplier)
			
			node.set_meta("scaled", true)

func scale_all_fonts(node: Node):
	_scale_single_node(node)
	for child in node.get_children():
		scale_all_fonts(child)
