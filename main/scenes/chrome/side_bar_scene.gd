## Skill / utility side bar chrome. Extends InjectableScene (DI + outbound), not SceneBase.
## Packed with UI in side_bar_chrome.tscn — typed $SideBar, no mount_ui / hunting.
extends InjectableScene
class_name SideBarScene

var player_level_manager: PlayerSkillLevelManager

@onready var side_bar: Control = $SideBar


func _ready() -> void:
	_fit_ui_to_host(side_bar)
	super._ready()
	_connect_skills()


func initialize_dependencies(dependencies: Dictionary) -> void:
	player_level_manager = dependencies.get(&"player_level_manager") as PlayerSkillLevelManager
	_connect_skills()


func get_side_bar() -> Control:
	return side_bar


## This chrome root is a Control; fill the shell host, then stretch UI to self.
func _fit_ui_to_host(ui: Control) -> void:
	if ui == null:
		return
	fill_parent_rect()
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ui.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var host := get_parent() as Control
	if host and not host.resized.is_connected(_on_host_resized):
		host.resized.connect(_on_host_resized)


func _on_host_resized() -> void:
	fill_parent_rect()


func update_skills(skills: Array) -> void:
	side_bar.apply_skills(skills)


func _connect_skills() -> void:
	if player_level_manager == null or side_bar == null:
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
	side_bar.apply_skill({
		"skill_id": skill_id,
		"xp": total_xp,
		"level": player_level_manager.get_skill_level(skill_id),
	})


func _on_skill_level(skill_id: String, level: int) -> void:
	side_bar.set_skill_level(skill_id, level)
