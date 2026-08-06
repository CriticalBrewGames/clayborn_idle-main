## Main SceneBase for the skill / utility side bar chrome.
## Mounts the UI packed scene and pushes skill state from player_level_manager.
extends SceneBase
class_name SideBarScene

var player_level_manager: PlayerSkillLevelManager
var _ui: Control


func mount_ui(ui: Node) -> void:
	_ui = ui as Control
	if _ui == null:
		return
	add_child(_ui)
	_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ui.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ui.size_flags_vertical = Control.SIZE_EXPAND_FILL
	if _ui.has_signal("payload_pressed"):
		if not _ui.payload_pressed.is_connected(_on_ui_payload):
			_ui.payload_pressed.connect(_on_ui_payload)


func initialize_dependencies(dependencies: Dictionary) -> void:
	player_level_manager = dependencies.get(&"player_level_manager") as PlayerSkillLevelManager
	_connect_skills()


func _ready() -> void:
	super._ready()
	_connect_skills()


func get_side_bar() -> Control:
	return _ui


func update_skills(skills: Array) -> void:
	if _ui and _ui.has_method("update_skills"):
		_ui.update_skills(skills)


func _on_ui_payload(payload: StringName) -> void:
	new_page_request.emit(payload, "")


func _connect_skills() -> void:
	if player_level_manager == null or _ui == null:
		return
	_push_initial_skills()
	if not player_level_manager.xp_added.is_connected(_on_skill_xp):
		player_level_manager.xp_added.connect(_on_skill_xp)
	if not player_level_manager.level_up.is_connected(_on_skill_level):
		player_level_manager.level_up.connect(_on_skill_level)


func _push_initial_skills() -> void:
	var skills: Array[Skill] = player_level_manager.get_all_skill()
	var payload: Array = []
	for skill in skills:
		payload.append({
			"skill_id": skill.skill_id,
			"name": skill.skill_name,
			"level": player_level_manager.get_skill_level(skill.skill_id),
			"xp": skill.current_xp,
			"icon": skill.skill_icon,
		})
	update_skills(payload)


func _on_skill_xp(skill_id: String, total_xp: float) -> void:
	if _ui and _ui.has_method("update_skill"):
		_ui.update_skill(skill_id, {
			"skill_id": skill_id,
			"xp": total_xp,
			"level": player_level_manager.get_skill_level(skill_id),
		})


func _on_skill_level(skill_id: String, level: int) -> void:
	if _ui and _ui.has_method("set_skill_level"):
		_ui.set_skill_level(skill_id, level)
