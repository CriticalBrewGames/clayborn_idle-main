@icon("res://assetlib/art/editor_icons/effect_queue.svg")
extends Node
class_name EffectQueue

signal effect_added
signal effect_removed

@export var main_inventories: MainInventories
@export var effect_source: EntityWrapper

var source_entity: CombatEntity
var target_entity: CombatEntity

var effect_container: Dictionary = {}

func _ready() -> void:
	if main_inventories:
		main_inventories.item_added_to_player.connect(add_effect)
		main_inventories.item_removed_to_player.connect(remove_effect)



func _get_resolved_effects() -> Array:
	var result: Array = []
	for effect_key in effect_container.keys():
		var effect = effect_container[effect_key]
		result.append_array(effect)
	return result


func add_effect(item_stack: ItemStack):
	var effects: Array = EffectUtils.get_effects_from_item(item_stack)
	if effects:
		var item_name = item_stack.get_name()
		for effect_id in effects:
			if effect_id == "":
				continue
			var new_effect = EffectUtils.get_effect_by_id(effect_id)
			if not new_effect.self_applied:
				var deffered_effect = DeferredEffect.new(new_effect, effect_source)
				if not effect_container.get(item_name):
					effect_container.set(item_name, [deffered_effect])
				else:
					effect_container[item_name].append(deffered_effect)
				emit_signal("effect_added")


func remove_effect(item_stack: ItemStack):
	var effects: Array = EffectUtils.get_effects_from_item(item_stack)
	if effects:
		var item_name = item_stack.get_name()
		for deferred_effect_owner in effect_container.keys():
			if deferred_effect_owner == item_name:
				effect_container.erase(deferred_effect_owner)
				emit_signal("effect_removed")


func resolve_for_target(target_wrapper: EntityWrapper, effect_manager: EffectManager):
	var deferred_effects = _get_resolved_effects()
	for deferred in deferred_effects:
		if target_wrapper != null:
			var active_effect = ActiveEffect.new(deferred.effect, target_wrapper, ActiveEffect.ZERO_TIME, deferred.source)
			active_effect.set_source_entity(source_entity)
			active_effect.set_target_entity(target_entity)
			if active_effect not in effect_manager.active_effects:
				effect_manager.apply_effect(active_effect)
