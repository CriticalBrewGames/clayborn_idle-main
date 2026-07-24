extends IEntityResourceManager
class_name PlayerResourceManager

@export var player_stats_manager: PlayerStatsManager

func _ready() -> void:
	if player_stats_manager:
		initialize(player_stats_manager.stats)
		player_stats_manager.stats_updated.connect(_on_stats_updated)


func manual_load(stats_manager: PlayerStatsManager):
	initialize(stats_manager.stats)


func change_max_hp(new_value: int):
	max_hp = new_value
	current_hp = clampi(current_hp, 0, max_hp)
	max_hp_changed.emit(max_hp)


func _on_stats_updated(stats: EntityStat):
	var new_max_hp = stats.resources.get("hp", 100)
	if new_max_hp != max_hp:
		change_max_hp(new_max_hp)


func initialize(stats: EntityStat):
	max_hp = stats.resources.get("hp", 100)
	max_mana = stats.resources.get("mana", 0)
	max_rage = stats.resources.get("rage", 0)
	
	current_hp = max_hp
	current_mana = max_mana
	current_rage = max_rage
	
	load_current_values()


func take_damage(amount: int) -> int:
	var old_hp = current_hp
	var actual_damage = mini(amount, current_hp)
	current_hp = maxi(0, current_hp - amount)
	hp_changed.emit(current_hp, old_hp)
	
	if current_hp <= 0:
		resource_depleted.emit("hp")
	
	return current_hp


func heal(amount: int) -> int:
	var old_hp = current_hp
	current_hp = mini(max_hp, current_hp + amount)
	hp_changed.emit(current_hp, old_hp)
	
	return current_hp


func get_current_values() -> Dictionary:
	return {
		"current_hp": current_hp,
		"current_mana": current_mana,
		"current_rage": current_rage
	}


func load_current_values():
	return
