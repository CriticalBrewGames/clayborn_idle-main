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

const SCENE_MAPPING: Dictionary = {
	"mining": "res://main/scenes/placeholders/mining_scene.tscn",
	"fishing": "res://main/scenes/placeholders/fishing_scene.tscn",
	"cooking": "res://main/scenes/placeholders/cooking_scene.tscn",
	"thief": "res://main/scenes/placeholders/thief_scene.tscn",
	"smithing": "res://main/scenes/placeholders/smithing_scene.tscn",
	"thaumaturgy": "res://main/scenes/placeholders/thaumaturgy_scene.tscn",
	"combat": "res://main/scenes/placeholders/combat_scene.tscn",
	"attack": "res://main/scenes/placeholders/combat_scene.tscn",
	"strength": "res://main/scenes/placeholders/combat_scene.tscn",
	"defence": "res://main/scenes/placeholders/combat_scene.tscn",
	"vitality": "res://main/scenes/placeholders/combat_scene.tscn",
	"dexterity": "res://main/scenes/placeholders/combat_scene.tscn",
	"quest": "res://main/scenes/placeholders/quest_scene.tscn",
	"bank": "res://main/scenes/placeholders/bank_scene.tscn",
	"shop": "res://main/scenes/shop_scene.tscn",
	"sell": "res://main/scenes/shop_scene.tscn",
	"bestiary": "res://main/scenes/placeholders/bestiary_scene.tscn",
}

@export var ui_manager: UiManager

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

func open_based_on_string(scene_id: String, content_id: String = ""):
	var scene = load(SCENE_MAPPING[scene_id])
	var new_node = open_ui(scene)
	if new_node.has_method("autostart"):
		if content_id != "":
			new_node.is_node_processing = true
			call_deferred("_autostart", new_node, content_id)


func _autostart(target_node: Node, content_id: String):
	target_node.autostart(content_id)


func open_ui(scene_to_load: PackedScene) -> Node:
	var new_ui_node: SceneBase = ui_manager.validate_scenes(scene_to_load)
	
	if not new_ui_node or not is_instance_valid(new_ui_node):
		return null
	
	if new_ui_node.has_method("initialize_dependencies"):
		var required_keys: Array = REQUIRED_DEPENDENCIES.get(new_ui_node.scene_type, [])

		var dependencies_to_inject: Dictionary = {}
		
		for key in required_keys:
			var service_instance = _resolve_dependency(key)
			
			if service_instance == null or not is_instance_valid(service_instance):
				assert(false, "FATAL ERROR: Factory could not provide a valid service instance for key: %s." % key)
			
			
			dependencies_to_inject[key] = service_instance
		new_ui_node.initialize_dependencies(dependencies_to_inject)
		
	return new_ui_node
