## Pushes skill Dictionaries into the UI side bar from PlayerSkillLevelManager.
extends Node
class_name SideBarSkillsPresenter

@export var side_bar: Control
@export var player_skill_manager: PlayerSkillLevelManager


func setup(side_bar_node: Control, skills: PlayerSkillLevelManager) -> void:
	side_bar = side_bar_node
	player_skill_manager = skills
	_connect_and_push()


func _ready() -> void:
	_connect_and_push()


func _connect_and_push() -> void:
	if player_skill_manager == null or side_bar == null:
		return
	_push_initial_skills()
	if not player_skill_manager.xp_added.is_connected(_on_skill_xp):
		player_skill_manager.xp_added.connect(_on_skill_xp)
	if not player_skill_manager.level_up.is_connected(_on_skill_level):
		player_skill_manager.level_up.connect(_on_skill_level)


func _push_initial_skills() -> void:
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
