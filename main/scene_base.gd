extends Node
class_name SceneBase

enum SceneType { COMBAT, CRAFTING, QUESTS, SHOP, BANK, BESTIARY, OTHER }

signal destroy_request(scene_to_destroy: SceneBase)
signal delayed_destroy(scene: SceneBase)
## Emitted by content scenes that want the Router to open another payload.
signal new_page_request(payload: StringName)

@export var activity_type: ActivityManager.ActivityType
@export var scene_type: SceneType

var cache_policy: Route.CachePolicy = Route.CachePolicy.KEEP_IF_PROCESSING
var is_pending_destruction: bool = false

var _is_node_processing: bool = false
## When true, CacheManager keeps this scene cached instead of freeing it
## (KEEP_IF_PROCESSING policy). Finishing processing requests delayed destroy.
var is_node_processing: bool:
	get:
		return _is_node_processing
	set(value):
		var was_processing := _is_node_processing
		_is_node_processing = value
		if was_processing and not _is_node_processing:
			request_delayed_destroy()


func initialize_dependencies(dependencies: Dictionary):
	pass


func autostart(_content_id: String):
	pass


func start_processing() -> void:
	is_node_processing = true


func finish_processing() -> void:
	is_node_processing = false


func request_destroy() -> void:
	destroy_request.emit(self)


func request_delayed_destroy() -> void:
	delayed_destroy.emit(self)


func hide_ui():
	for node in get_children():
		if node is Control:
			node.hide()


func show_ui():
	for node in get_children():
		if node is Control:
			node.show()
