@icon("res://assetlib/art/editor_icons/resource_manager.svg")
extends Node
class_name IEntityResourceManager

signal hp_changed(current_hp: int, old_hp: int)
signal mana_changed(current_mana: int, max_mana: int)
signal rage_changed(current_rage: int, max_rage: int)
signal resource_depleted(resource_type: String)

signal max_hp_changed(new_value: int)

# Current values
var current_hp: int
var current_mana: int
var current_rage: int

# Max values
var max_hp: int
var max_mana: int
var max_rage: int

func change_max_hp(new_value: int):
	assert(false, "No change_max_hp implemented")


func initialize(stats: EntityStat):
	assert(false, "No initilizeation implemented")


func take_damage(amount: int) -> int:
	assert(false, "No damage method implemented")
	return 0

func heal(amount: int) -> int:
	assert(false, "No Heal method implemented")
	return 0


func get_current_values() -> Dictionary:
	assert(false, "No getter method implemented")
	return {}
