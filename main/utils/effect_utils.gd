# main/utils/effect_utils.gd
extends Object
class_name EffectUtils

const EFFECT_GROUP = preload("res://assetlib/gameplay/groups/effect_group.tres")

# Static cache of all effects (loaded once)
static var _effect_cache: Array[Effect] = []
static var _effect_cache_initialized: bool = false


# Initialize effect cache (call once at game start)
static func initialize_effect_cache():
	if not _effect_cache_initialized:
		EFFECT_GROUP.load_all_into(_effect_cache)
		_effect_cache_initialized = true


# Get effects from item (already exists, but keep it)
static func get_effects_from_item(item_stack: ItemStack) -> Array:
	var data = item_stack.extra_properties
	if data.has("effects"):
		return data.effects
	return []


# Static lookup by ID (useful for utilities)
static func get_effect_by_id(effect_id: String) -> Effect:
	initialize_effect_cache()
	for effect in _effect_cache:
		if effect.effect_id == effect_id:
			return effect
	return null


# Determine if effect should target self or enemy
static func determine_effect_target(effect_id: String) -> bool:
	var effect = get_effect_by_id(effect_id)
	if effect.self_applied:
		return true
	return false
