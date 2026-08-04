extends Node
class_name IOGenerator


signal game_saved(save: String)

var save_data: Dictionary = {
	"player_level": {},
	"player_resources": {},
	"completed_quests": [],
	"monster_tracker": {},
	"player_inv": {},
	"drop_inv": {},
	"bank": {},
	"player_gears": {},
	"current_actvities": {},
	"save_timestamp": 0
}

@export var monster_milestons: MonsterMilestones
@export var quest_milestones: QuestMilestones
@export var player_skill_manager: PlayerSkillLevelManager
@export var player_resourse_manager: PlayerResourceManager
@export var activity_manager: ActivityManager
@export var scene_factory: SceneFactory
@export var router: Router
@export var dynamic_inventory_storage: DynamicInventoryStorage
@export var inventory: MainInventories

func _gather_skills():
	var _result: Dictionary = {}
	var skills: Array[Skill] = player_skill_manager.get_all_skill()
	for skill in skills:
		_result[skill.skill_id] = skill.dump()
	
	save_data["player_level"] = _result


func _gather_activitys():
	save_data["current_actvities"] = activity_manager.get_activitys()


func _gather_resources():
	save_data['player_resources'] = player_resourse_manager.get_current_values()


func _gather_monster_tracks():
	save_data['monster_tracker'] = monster_milestons.get_records()


func _gather_completed_quests():
	save_data["completed_quests"] = quest_milestones.get_completed_quests()


func _gather_items_from_bank():
	save_data["bank"] = dynamic_inventory_storage.get_bank_items()


func _gather_items_from_mob_drop():
	save_data["drop_inv"] = dynamic_inventory_storage.get_mob_drop_items()


func _gather_player_gears():
	save_data["player_gears"] = inventory.get_player_gears()


func _gather_player_inventory():
	save_data["player_inv"] = inventory.get_player_inventory()


func save():
	_gather_skills()
	_gather_activitys()
	_gather_resources()
	_gather_monster_tracks()
	_gather_completed_quests()
	_gather_items_from_bank()
	_gather_items_from_mob_drop()
	_gather_player_gears()
	_gather_player_inventory()

	
	# A few millisecond differenet is not the end of the world...Right?
	save_data["save_timestamp"] = int(floor(Time.get_unix_time_from_system()))
	
	var data = JSON.stringify(save_data)
	print(data)
	emit_signal("game_saved", data)


func load_data(json: String):
	var save_dict: Dictionary = {}
	if JSON.parse_string(json):
		save_dict = JSON.parse_string(json)
	else:
		return
	
	inventory.set_player_inventory(save_dict['player_inv'])
	if save_dict.has('player_gears'):
		inventory.set_player_gears(save_dict['player_gears'])
	dynamic_inventory_storage.set_bank_items(save_dict['bank'])
	if save_dict.has('drop_inv'):
		dynamic_inventory_storage.set_mob_drop_items(save_dict['drop_inv'])
	
	if save_dict['completed_quests'].size() > 0:
		var result_array: Array[String]
		var json_array: Array = save_dict['completed_quests']
		result_array.assign(json_array)
		quest_milestones.load_records(result_array)
	monster_milestons.load_records(save_dict['monster_tracker'])
	
	for skill_id in save_dict['player_level'].keys():
		var data = save_dict['player_level'][skill_id]
		player_skill_manager.load_skill_from_save(skill_id, data)
	
	# Purge all cached and active scenes before loading new ones to prevent crashes
	# when cacheable scenes are actively open during load
	if scene_factory and scene_factory.cache_manager:
		scene_factory.cache_manager.purge()

	for activity in save_dict['current_actvities'].keys():
		var content_id: String = save_dict['current_actvities'][activity]
		if router:
			router.navigate(StringName(activity), content_id)
		elif scene_factory:
			scene_factory.open_based_on_string(activity, content_id)
