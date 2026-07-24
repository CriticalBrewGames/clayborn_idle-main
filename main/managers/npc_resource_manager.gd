extends IEntityResourceManager
class_name NPCResourceManager


func initialize(stats: EntityStat):
	max_hp = stats.resources.get("hp", 100)
	max_mana = stats.resources.get("mana", 0)
	max_rage = stats.resources.get("rage", 0)
	
	current_hp = max_hp
	current_mana = max_mana
	current_rage = max_rage


func take_damage(damage: int) -> int:
	var old_hp = current_hp
	if damage <= 0:
		return current_hp
	
	current_hp = maxi(0, current_hp - damage)
	hp_changed.emit(current_hp, old_hp)
	
	return current_hp

func heal(amount: int) -> int:
	var old_hp = current_hp
	current_hp = mini(max_hp, current_hp + amount)
	var actual_healing = current_hp - old_hp
	hp_changed.emit(current_hp, old_hp)
	
	
	return actual_healing


func get_current_values() -> Dictionary:
	return {
		"current_hp": current_hp,
		"current_mana": current_mana,
		"current_rage": current_rage
	}
