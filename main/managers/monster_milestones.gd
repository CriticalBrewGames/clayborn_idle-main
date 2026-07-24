extends Node
class_name MonsterMilestones

signal track_updated(quest_id: String)

var _monsters: Array[MonsterEntry]
var _monster_tracker: Dictionary

var monster_resource_group: ResourceGroup = preload("res://assetlib/gameplay/groups/monster_group.tres")

func _ready() -> void:
	monster_resource_group.load_all_into(_monsters)


func monster_killed(monster: MonsterEntry) -> void:
	var id = monster.monster_data.monster_id
	_monster_tracker[id] = _monster_tracker.get(id, 0) + 1
	emit_signal("track_updated", id)


func get_monster_kill_amount(monster_id: String):
	return _monster_tracker.get(monster_id, 0)


func load_records(records: Dictionary) -> void:
	_monster_tracker = records


func get_records() -> Dictionary:
	return _monster_tracker


func get_monster_by_id(monster_id: String) -> MonsterEntry:
	for monster in _monsters:
		if monster.monster_data.monster_id == monster_id:
			return monster
	print("Monster not founded")
	return null


func get_all_monster() -> Array[MonsterEntry]:
	return _monsters
