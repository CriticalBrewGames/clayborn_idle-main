class_name ServiceRegistry extends Node


const DOMAIN: StringName = &"ServiceRegistry"

@export_category("Services")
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
@export var router: Router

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
		&"router": router,
	}


func get_service(service_key: StringName) -> Node:
	return _services.get(service_key, null)


func has_service(service_key: StringName) -> bool:
	if not _services.has(service_key):
		return false
	var service: Node = _services[service_key]
	return service != null and is_instance_valid(service)


## Resolve a list of service keys into a dependency dictionary for InjectableScene.
func resolve_dependencies(keys: Array[StringName]) -> Result:
	var dependencies: Dictionary[StringName, Node] = {}
	for key: StringName in keys:
		if not has_service(key):
			var err := AppError.new(
				DOMAIN,
				AppErrorCodes.ServiceRegistry.UNKNOWN_KEY,
				"Unknown service key: '%s'." % key,
				{"requested_key": key},
				AppError.Severity.ERROR
			)
			ErrorBus.publish(err)
			return Result.err(err)

		var service: Node = get_service(key)
		if service == null or not is_instance_valid(service):
			var err := AppError.new(
				DOMAIN,
				AppErrorCodes.ServiceRegistry.INVALID_INSTANCE,
				"Service key '%s' resolved to a null or invalid Node." % key,
				{"requested_key": key},
				AppError.Severity.ERROR
			)
			ErrorBus.publish(err)
			return Result.err(err)

		dependencies[key] = service

	return Result.ok(dependencies)
