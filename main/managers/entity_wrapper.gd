@icon("res://assetlib/art/editor_icons/wrapper.svg")
extends Node
class_name EntityWrapper

@export var skill_level_manager: Node
@export var stat_manager: Node
@export var resource_manager: IEntityResourceManager


func set_skill_level_manager(skill_level_manager):
	self.skill_level_manager = skill_level_manager


func set_stat_manager(stat_manager):
	self.stat_manager = stat_manager


func set_resource_manager(resource_manager):
	self.resource_manager = resource_manager


func free_all():
	if skill_level_manager:
		skill_level_manager.queue_free()
	if stat_manager:
		stat_manager.queue_free()
	if resource_manager:
		resource_manager.queue_free()
