## Wires MainInventories signals to stats / resources / effects.
extends Node
class_name InventoryWiringPresenter

@export var inventory: MainInventories
@export var player_stats_manager: PlayerStatsManager
@export var player_resource_manager: PlayerResourceManager
@export var effect_manager: EffectManager
@export var player_skill_manager: PlayerSkillLevelManager


func setup(
	inv: MainInventories,
	stats: PlayerStatsManager,
	resources: PlayerResourceManager,
	effects: EffectManager,
	skills: PlayerSkillLevelManager = null,
) -> void:
	inventory = inv
	player_stats_manager = stats
	player_resource_manager = resources
	effect_manager = effects
	player_skill_manager = skills
	_connect()


func _ready() -> void:
	_connect()


func _connect() -> void:
	if inventory == null:
		return
	if player_stats_manager:
		if not inventory.item_added_to_player.is_connected(player_stats_manager._on_equip_item_stack_added):
			inventory.item_added_to_player.connect(player_stats_manager._on_equip_item_stack_added)
		if not inventory.item_removed_to_player.is_connected(player_stats_manager._on_equip_item_stack_removed):
			inventory.item_removed_to_player.connect(player_stats_manager._on_equip_item_stack_removed)
	if inventory.has_signal("heal") and player_resource_manager and player_resource_manager.has_method("heal"):
		if not inventory.heal.is_connected(player_resource_manager.heal):
			inventory.heal.connect(player_resource_manager.heal)
	if inventory.has_signal("apply_effect") and effect_manager:
		if not inventory.apply_effect.is_connected(effect_manager._on_inventory_apply_effect):
			inventory.apply_effect.connect(effect_manager._on_inventory_apply_effect)
	if effect_manager and player_stats_manager:
		if not effect_manager.effect_applied.is_connected(_on_effect_applied_stats):
			effect_manager.effect_applied.connect(_on_effect_applied_stats)
		if not effect_manager.effect_expired.is_connected(_on_effect_expired_stats):
			effect_manager.effect_expired.connect(_on_effect_expired_stats)
	if player_skill_manager and player_stats_manager:
		if not player_skill_manager.level_up.is_connected(player_stats_manager._on_level_up):
			player_skill_manager.level_up.connect(player_stats_manager._on_level_up)


func _on_effect_applied_stats(active_effect: ActiveEffect) -> void:
	if active_effect and active_effect.definition and player_stats_manager:
		player_stats_manager._on_effect_applied(active_effect.definition)


func _on_effect_expired_stats(active_effect: ActiveEffect) -> void:
	if active_effect and active_effect.definition and player_stats_manager:
		player_stats_manager._on_effect_expired(active_effect.definition)
