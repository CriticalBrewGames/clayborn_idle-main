@icon("res://assetlib/art/editor_icons/effect_manager.svg")
extends Node
class_name EffectManager

signal effect_applied(active_effect: ActiveEffect)
signal effect_expired(active_effect: ActiveEffect)
signal effect_added
signal effect_removed

const EFFECT_GROUP = preload("res://assetlib/gameplay/groups/effect_group.tres")

@export var entity_wrapper: EntityWrapper
@export var main_inventories: MainInventories
@export var combat_entity: CombatEntity

var active_effects: Array[ActiveEffect]
var effect_container: Dictionary = {}
var player_resource_manager: IEntityResourceManager

func set_entity_wrapper(entity_wrapper: EntityWrapper):
	self.entity_wrapper = entity_wrapper


func set_combat_entity(entity: CombatEntity):
	self.combat_entity = entity
	# Connect all existing effects that don't have a source_entity yet
	for active_effect in active_effects:
		if active_effect.source_entity == null and combat_entity:
			active_effect.set_source_entity(combat_entity)


func set_player_resource_manager(resource_manager: IEntityResourceManager):
	player_resource_manager = resource_manager
	if not player_resource_manager.hp_changed.is_connected(_on_player_hp_changed):
		player_resource_manager.hp_changed.connect(_on_player_hp_changed)


func _on_player_hp_changed(current_hp: int, old_hp: int):
	# Only trigger on heal (current > old)
	if current_hp > old_hp:
		var heal_amount = current_hp - old_hp
		var heal_event = CombatEvent.new()
		heal_event.heal_amount = heal_amount
		heal_event.before_heal_hp = old_hp
		heal_event.source = CombatEntity.EntityType.PLAYER
		heal_event.target = CombatEntity.EntityType.PLAYER
		
		# Notify all active effects about the heal
		for active_effect in active_effects:
			if active_effect.behavior and active_effect.behavior.has_method("on_heal"):
				active_effect.behavior.on_heal(active_effect, heal_event)


func _ready() -> void:
	if main_inventories:
		main_inventories.item_added_to_player.connect(_add_effect_from_item)
		main_inventories.item_removed_to_player.connect(_remove_effect_from_item)
	
	# Connect to player resource manager for heal events
	if entity_wrapper and entity_wrapper.resource_manager:
		set_player_resource_manager(entity_wrapper.resource_manager)


func _process(delta: float) -> void:
	for active_effect in active_effects:
		active_effect.process(delta)


func _add_effect_from_item(item_stack: ItemStack):
	var effects: Array = EffectUtils.get_effects_from_item(item_stack)
	if effects:
		var item_name = item_stack.get_name()
		for effect in effects:
			if effect == "":
				continue
			var new_effect: ActiveEffect = apply_effect_by_name(effect, ActiveEffect.ZERO_TIME)
			if new_effect:
				if not effect_container.get(item_name):
					effect_container.set(item_stack.get_instance_id(), [new_effect])
				else:
					effect_container[item_name].append(new_effect)
				emit_signal("effect_added")


func _remove_effect_from_item(item_stack: ItemStack):
	var effects: Array = EffectUtils.get_effects_from_item(item_stack)
	if effects:
		for deferred_effect_owner in effect_container.keys():
			if deferred_effect_owner == item_stack.get_instance_id():
				var removable_effects = effect_container.get(item_stack.get_instance_id())
				for items_effect in removable_effects:
					_on_effect_expire(items_effect)
				effect_container.erase(deferred_effect_owner)
				emit_signal("effect_removed")


func apply_effect(new_effect: ActiveEffect):
	# Connect combat entity for damage signal callbacks
	if combat_entity:
		new_effect.set_source_entity(combat_entity)
	active_effects.append(new_effect)
	new_effect.effect_epxired.connect(_on_effect_expire)
	emit_signal("effect_applied", new_effect)


func apply_effect_by_name(effect_id: String, process_time, source: EntityWrapper = null) -> ActiveEffect:
	var cur_effect: Effect = EffectUtils.get_effect_by_id(effect_id)
	if cur_effect.self_applied:
		var new_active_effect = ActiveEffect.new(cur_effect, entity_wrapper, process_time, source)
		apply_effect(new_active_effect)
		return new_active_effect
	return null



func _on_effect_expire(effect_instance: ActiveEffect):
	emit_signal("effect_expired", effect_instance)
	active_effects.erase(effect_instance)


func _on_inventory_apply_effect(effect_id: String) -> void:
	apply_effect_by_name(effect_id, ActiveEffect.ZERO_TIME, null)
