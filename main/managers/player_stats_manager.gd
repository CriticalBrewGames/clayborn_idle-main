@icon("res://assetlib/art/editor_icons/stat_manager.svg")
extends Node
class_name PlayerStatsManager

signal stats_updated(stats:EntityStat)


@export var _base_stats: EntityStat
var stats: EntityStat

var level_bonuses: Dictionary = {}

var flat_gear_stats: Dictionary = {}
var percent_gear_stats: Dictionary = {}

var flat_effect_stats: Dictionary = {}
var percent_effect_stats: Dictionary = {}

var temp_stats: Dictionary = {}

var stats_flat := {}
var stats_multipliers := {}
var bonus_stats := {}

var stats_per_item := {}

var _player_name: String

var _equipments: Inventory = null

func _ready() -> void:
	if _base_stats:
		stats = _base_stats.duplicate()
	_init_stats()


func _init_stats():
	emit_signal("stats_updated", _base_stats)


func _fetch_stat_bonuses(stats: Dictionary) -> Array[Dictionary]:
	var flat_stats = {}
	var percent_stats = {}
	for key in stats.keys():
		if key is String and key.ends_with("_percent"):
			var stat_name: String = key.replace("_percent", "")
			var stat_value: Variant = stats.get(key, 0)
			percent_stats.set(stat_name, stat_value)
		else:
			var stat_value: Variant = stats.get(key, 0)
			flat_stats.set(key, stat_value)
	return [flat_stats, percent_stats]


func _stat_value_removal(base: Dictionary, reference: Dictionary) -> Dictionary:
	for key in reference.keys():
		if base.has(key):
			base[key] = base[key] - reference[key]
			if base[key] == 0:
				base.erase(key)
	return base


func _on_equip_item_stack_added(item_stack: ItemStack):
	if item_stack.item_type.slot_flags & ItemType.SlotFlags.E_MAINHAND:
		var item_tags: Array = item_stack.item_type.tags
		if item_tags.size() > 0:
			try_change_combat_stance(item_tags)
	var item_stats: Dictionary = item_stack.extra_properties.get(&"stats")
	var fetched_stats: Array[Dictionary] = _fetch_stat_bonuses(item_stats)
	# Add flat stats (accumulate values instead of merge which overwrites)
	for key in fetched_stats[0].keys():
		flat_gear_stats[key] = flat_gear_stats.get(key, 0) + fetched_stats[0][key]
	# Add percent stats (accumulate values instead of merge which overwrites)
	for key in fetched_stats[1].keys():
		percent_gear_stats[key] = percent_gear_stats.get(key, 0) + fetched_stats[1][key]
	update_stats()


func _on_equip_item_stack_removed(item_stack):
	var item_stats: Dictionary = item_stack.extra_properties[&"stats"]
	var stats: Array[Dictionary] = _fetch_stat_bonuses(item_stats)
	_stat_value_removal(flat_gear_stats, stats[0])
	_stat_value_removal(percent_gear_stats, stats[1])
	update_stats()


func _on_effect_applied(effect: Effect):
	var mods = effect.modifiers
	var stats: Array[Dictionary] = _fetch_stat_bonuses(mods)
	flat_effect_stats.merge(stats[0])
	percent_effect_stats.merge(stats[1])
	update_stats()


func _on_effect_expired(effect: Effect):
	var mods = effect.modifiers
	var stats: Array[Dictionary] = _fetch_stat_bonuses(mods)
	_stat_value_removal(flat_effect_stats, stats[0])
	_stat_value_removal(percent_effect_stats, stats[1])
	update_stats()


func _on_level_up(skill_id: String, level: int):
	match skill_id:
		"attack":
			bonus_stats["attack"] = level * 2 
		"strength":
			bonus_stats["strength"] = level * 2
		"vitality":
			bonus_stats["hp"] = level * 10
			bonus_stats["resistance"] = level * 10
		"defence":
			bonus_stats["armour"] = level * 10
		"dexterity":
			bonus_stats["evasion"] = level * 10

	for key in bonus_stats.keys():
		stats_flat[key] = bonus_stats[key] 
	
	update_stats()


func try_change_combat_stance(tags: Array):
	var is_weapon := false
	for tag in tags:
		if tag == "weapon":
			is_weapon = true
			break
	
	if not is_weapon:
		return
	
	for tag in tags:
		match tag:
			"melee":
				stats.damage_style = OffensiveComponent.DamageType.ATTACK
				stats.is_melee = true
				stats_updated.emit(stats)
				return
			"range":
				stats.damage_style = OffensiveComponent.DamageType.MARKSMAN
				stats.is_melee = false
				stats_updated.emit(stats)
				return
	
	# Default fallback if weapon but no melee/range tag specified
	stats.damage_style = OffensiveComponent.DamageType.ATTACK
	stats.is_melee = true
	stats_updated.emit(stats)


func update_stats():
	# Preserve combat style before duplicating base stats
	var current_damage_style = stats.damage_style if stats else _base_stats.damage_style
	var current_defence_style = stats.defence_style if stats else _base_stats.defence_style
	var current_is_melee = stats.is_melee if stats else _base_stats.is_melee
	
	stats = _base_stats.duplicate()
	
	# Restore combat style after duplicate
	stats.damage_style = current_damage_style
	stats.defence_style = current_defence_style
	stats.is_melee = current_is_melee
	
	for stat in flat_gear_stats.keys():
		var stat_bonus = flat_gear_stats.get(stat, 0)
		var target_stat = stats.get_stat(stat)
		stats.modify_stat(stat, target_stat + stat_bonus)
	
	for stat in percent_gear_stats.keys():
		var stat_bonus = percent_gear_stats.get(stat, 0)
		var target_stat = stats.get_stat(stat)
		if stat == "attack_speed":
			stats.modify_stat(stat, target_stat * (1.0 - stat_bonus))
		else:
			stats.modify_stat(stat, target_stat * (1.0 + stat_bonus))
	
	for stat in flat_effect_stats.keys():
		var stat_bonus = flat_effect_stats.get(stat, 0)
		var target_stat = stats.get_stat(stat)
		stats.modify_stat(stat, target_stat + stat_bonus)
	
	for stat in percent_effect_stats.keys():
		var stat_bonus = percent_effect_stats.get(stat, 0)
		var target_stat = stats.get_stat(stat)
		if stat == "attack_speed":
			stats.modify_stat(stat, target_stat * (1.0 - stat_bonus))
		else:
			stats.modify_stat(stat, target_stat * (1.0 + stat_bonus))
	
	# Apply level bonuses from stats_flat (vitality, strength, etc.)
	for stat in stats_flat.keys():
		var stat_bonus = stats_flat.get(stat, 0)
		var target_stat = stats.get_stat(stat)
		stats.modify_stat(stat, target_stat + stat_bonus)
	
	stats_updated.emit(stats)


func get_stats() -> EntityStat:
	return stats


func override_stats(new_stats: EntityStat):
	_base_stats = new_stats
	stats = _base_stats
