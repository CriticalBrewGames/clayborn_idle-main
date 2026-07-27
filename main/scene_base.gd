extends Node
class_name SceneBase

enum SceneType { COMBAT, CRAFTING, QUESTS, SHOP, BANK, BESTIARY, OTHER }

signal destroy_request(scene_to_destroy: SceneBase)

@export var activity_type: ActivityManager.ActivityType
@export var scene_type: SceneType

## When true, UiManager keeps this scene cached (hidden) instead of freeing it.
var is_node_processing: bool = false


func initialize_dependencies(dependencies: Dictionary):
	pass


func autostart(_content_id: String):
	pass


func hide_ui():
	for node in get_children():
		if node is Control:
			node.hide()


func show_ui():
	for node in get_children():
		if node is Control:
			node.show()
