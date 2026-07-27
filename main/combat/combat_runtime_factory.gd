## Builds Core combat runtime (entities, state machine, handler, XP) for Main.
extends RefCounted
class_name CombatRuntimeFactory


static func _attach_entity_children(entity: CombatEntity) -> void:
	var defensive := DefensiveComponent.new()
	defensive.name = "DefensiveComponent"
	entity.add_child(defensive)

	var monitor := CombatStatMonitor.new()
	monitor.name = "CombatStatMonitor"
	entity.add_child(monitor)


static func create_runtime(host: Node, player_timeout: Node, enemy_timeout: Node) -> Dictionary:
	var player := PlayerEntity.new()
	player.name = "PlayerEntity"
	player.entity_type = CombatEntity.EntityType.PLAYER
	player.timeout_indicator = player_timeout
	_attach_entity_children(player)
	host.add_child(player)

	var enemy := EnemyEntity.new()
	enemy.name = "EnemyEntity"
	enemy.entity_type = CombatEntity.EntityType.ENEMY
	enemy.timeout_indicator = enemy_timeout
	_attach_entity_children(enemy)
	host.add_child(enemy)

	var state_machine := CombatStateMachine.new()
	state_machine.name = "CombatStateMachine"
	state_machine.player_entity = player
	state_machine.enemy_entity = enemy
	host.add_child(state_machine)

	var handler := CombatHandler.new()
	handler.name = "CombatHandler"
	handler.friendly_entity = player
	handler.enemy_entity = enemy
	handler.combat_state_machine = state_machine
	host.add_child(handler)

	var xp := CombatSkillLevelController.new()
	xp.name = "CombatSkillLevelController"
	host.add_child(xp)

	return {
		"player": player,
		"enemy": enemy,
		"state_machine": state_machine,
		"handler": handler,
		"xp": xp,
	}
