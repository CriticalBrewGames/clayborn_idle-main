## Minimal inventory host stub so EffectManager / EffectQueue / IOGenerator can wire up.
## Full UI inventory from archive will replace this later.
extends Node
class_name MainInventories

signal item_added_to_player(item_stack: ItemStack)
signal item_removed_to_player(item_stack: ItemStack)
signal heal(heal_amount: int)
signal apply_effect(effect_id: String)

var _player_inventory: Array = []
var _player_gears: Array = []


func get_player_gears() -> Array:
	return _player_gears


func get_player_inventory() -> Array:
	return _player_inventory


func set_player_gears(player_gears: Array) -> void:
	_player_gears = player_gears


func set_player_inventory(player_inv: Array) -> void:
	_player_inventory = player_inv
