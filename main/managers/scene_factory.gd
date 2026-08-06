@icon("res://assetlib/art/editor_icons/factory.svg")
extends Node
class_name SceneFactory

const DOMAIN: StringName = &"SceneFactory"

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

var _services: Dictionary[StringName, Node] = {}


func _ready() -> void:
	_services = {
		&"player_stat_manager": player_stat_manager,
		&"resource_manager": player_resource_manager,
		&"activity_manager": activity_manager,
		&"player_level_manager": player_level_manager,
		&"quest_milestones": quest_milestones,
		&"monster_milestones": monster_milestones,
		&"dynamic_inventory_storage": dynamic_inventory_storage,
		&"effect_queue": effect_queue,
		&"effect_manager": effect_manager,
		&"skill_trees": skill_trees,
	}


## Creates and initializes a scene for a given Route.
## Returns Result.ok(SceneBase) on success, or Result.err(AppError) on failure.
func create_scene(route: Route) -> Result:
	if route == null or route.scene == null:
		var err := AppError.new(
			DOMAIN,
			AppErrorCodes.SceneFactory.NULL_ROUTE,
			"Route or scene resource is missing.",
			{"route_id": route.id if route != null else &""},
			AppError.Severity.ERROR
		)
		ErrorBus.publish(err)
		return Result.err(err)

	# 1. Instantiate
	var new_ui_node := route.scene.instantiate() as SceneBase
	if new_ui_node == null or not is_instance_valid(new_ui_node):
		var err := AppError.new(
			DOMAIN,
			AppErrorCodes.SceneFactory.INSTANTIATION_FAILED,
			"Packed scene root node does not inherit from SceneBase.",
			{"route_id": route.id},
			AppError.Severity.ERROR
		)
		ErrorBus.publish(err)
		return Result.err(err)

	new_ui_node.cache_policy = route.cache_policy

	# 2. Inject Dependencies
	var inject_result := _inject_dependencies(new_ui_node, route)
	if inject_result.is_err():
		new_ui_node.free() # Clean up allocated node on DI failure
		return inject_result

	return Result.ok(new_ui_node)


func _inject_dependencies(new_ui_node: SceneBase, route: Route) -> Result:
	if not new_ui_node.has_method("initialize_dependencies"):
		return Result.ok()

	var dependencies_to_inject: Dictionary[StringName, Node] = {}
	for dep_key: StringName in route.deps:
		var res: Result = _resolve_dependency(dep_key)
		if res.is_err():
			return res
			
		dependencies_to_inject[dep_key] = res.value() as Node

	new_ui_node.initialize_dependencies(dependencies_to_inject)
	return Result.ok()


func _resolve_dependency(key: StringName) -> Result:
	if not _services.has(key):
		var err := AppError.new(
			DOMAIN,
			AppErrorCodes.SceneFactory.MISSING_DEPENDENCY_KEY,
			"SceneFactory asked to resolve unknown dependency key: '%s'." % key,
			{"requested_key": key},
			AppError.Severity.ERROR
		)
		ErrorBus.publish(err)
		return Result.err(err)

	var service: Node = _services.get(key)
	if service == null or not is_instance_valid(service):
		var err := AppError.new(
			DOMAIN,
			AppErrorCodes.SceneFactory.INVALID_DEPENDENCY_INSTANCE,
			"Dependency key '%s' resolved to a null or invalid Node instance." % key,
			{"requested_key": key},
			AppError.Severity.ERROR
		)
		ErrorBus.publish(err)
		return Result.err(err)

	return Result.ok(service)
