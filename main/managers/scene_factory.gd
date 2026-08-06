@icon("res://assetlib/art/editor_icons/factory.svg")
extends Node
class_name SceneFactory


const REQUIRED_DEPENDENCIES: Dictionary = {
	SceneBase.SceneType.CRAFTING: ["player_level_manager", "activity_manager", "quest_milestones", "skill_trees"],
	SceneBase.SceneType.QUESTS: ["player_level_manager", "activity_manager", "quest_milestones", "monster_milestones"],
	SceneBase.SceneType.COMBAT: ["player_stat_manager",
								"resource_manager", "activity_manager", "player_level_manager",
								"quest_milestones", "monster_milestones", "dynamic_inventory_storage",
								"effect_queue", "effect_manager"],
	SceneBase.SceneType.BANK: ["dynamic_inventory_storage"],
	SceneBase.SceneType.BESTIARY: ["monster_milestones"],
}

@export var cache_manager: CacheManager
@export var router: Router
@export_category("Dependencies")
@export var player_level_manager: PlayerSkillLevelManager
@export var player_stat_manager: PlayerStatsManager
@export var player_resource_manager: IEntityResourceManager
@export var activity_manager: ActivityManager
@export var quest_milestones: QuestMilestones
@export var monster_milestones: MonsterMilestones
@export var dynamic_inventory_storage: DynamicInventoryStorage
@export var effect_queue: EffectQueue
@export var effect_manager: EffectManager
@export var skill_trees: SkillTrees


func _resolve_dependency(key: String) -> Node:
	match key:
		"player_stat_manager":
			return player_stat_manager
		"resource_manager":
			return player_resource_manager
		"activity_manager":
			return activity_manager
		"player_level_manager":
			return player_level_manager
		"quest_milestones":
			return quest_milestones
		"monster_milestones":
			return monster_milestones
		"dynamic_inventory_storage":
			return dynamic_inventory_storage
		"effect_queue":
			return effect_queue
		"effect_manager":
			return effect_manager
		"skill_trees":
			return skill_trees
		_:
			assert(false, "FATAL: SceneFactory asked to resolve unknown dependency key: %s" % key)
			return null


func open_scene(route: Route, content_id: String = "") -> SceneBase:
	if route == null or route.scene == null:
		push_warning("SceneFactory.open_scene: route or scene missing")
		return null
	if cache_manager == null:
		push_warning("SceneFactory: CacheManager missing")
		return null

	var new_ui_node: SceneBase = cache_manager.validate_scenes(route.scene, route.cache_policy)

	# null = already active or restored from cache (no re-inject)
	if new_ui_node == null or not is_instance_valid(new_ui_node):
		return null

	_inject_dependencies(new_ui_node, route)

	if new_ui_node.has_method("autostart") and content_id != "":
		new_ui_node.is_node_processing = true
		call_deferred("_autostart", new_ui_node, content_id)

	return new_ui_node


## Resolve a route id via Router (save/load reopen). Prefer Router.navigate when available.
func open_based_on_string(scene_id: String, content_id: String = "") -> void:
	if router:
		router.navigate(StringName(scene_id), content_id)
		return
	push_warning("SceneFactory.open_based_on_string: Router missing for id=%s" % scene_id)


func _inject_dependencies(new_ui_node: SceneBase, route: Route) -> void:
	if not new_ui_node.has_method("initialize_dependencies"):
		return

	var required_keys: Array = []
	if route.deps.size() > 0:
		for key in route.deps:
			required_keys.append(str(key))
	else:
		required_keys = REQUIRED_DEPENDENCIES.get(new_ui_node.scene_type, [])

	var dependencies_to_inject: Dictionary = {}
	for key in required_keys:
		var service_instance = _resolve_dependency(str(key))
		if service_instance == null or not is_instance_valid(service_instance):
			assert(false, "FATAL ERROR: Factory could not provide a valid service instance for key: %s." % key)
		dependencies_to_inject[str(key)] = service_instance
	new_ui_node.initialize_dependencies(dependencies_to_inject)


func _autostart(target_node: Node, content_id: String) -> void:
	if target_node and is_instance_valid(target_node) and target_node.has_method("autostart"):
		target_node.autostart(content_id)
