@icon("res://assetlib/art/editor_icons/ui_manager.svg")
extends BaseManager
class_name CacheManager

signal new_scene_added(node: SceneBase)
signal scene_deleted(node: SceneBase)
signal scene_cached(node: SceneBase)

const DOMAIN: StringName = &"CacheManager"

@export var content_host: Node
@export var cached_host: Node

var cached_nodes: Array[SceneBase] = []
var active_node: SceneBase


func try_activate_cached(packed_scene: PackedScene) -> bool:
	if packed_scene == null:
		return false
	
	if _is_active_the_same_scene(packed_scene):
		return true
	
	var cached_instance := _find_cached_node(packed_scene)
	if cached_instance != null:
		_switch_to_cached_scene(cached_instance)
		return true
	
	return false


## Registers and displays a freshly instantiated scene node.
func display_new_scene(new_scene: SceneBase) -> void:
	_release_active_node()
	
	active_node = new_scene
	_connect_page_signals(active_node)
	
	var target_parent := content_host if content_host else self
	target_parent.add_child(active_node)
	active_node.fill_parent_rect()
	
	new_scene_added.emit(active_node)



func _release_active_node() -> void:
	if active_node == null:
		return

	var scene := active_node
	active_node = null

	if scene.is_pending_destruction:
		_disconnect_page_signals(scene)
		scene_deleted.emit(scene)
		scene.queue_free()
		return

	match scene.cache_policy:
		Route.CachePolicy.ALWAYS_KEEP:
			_add_to_cache(scene)

		Route.CachePolicy.KEEP_IF_PROCESSING:
			if scene.is_node_processing:
				_add_to_cache(scene)
			else:
				_disconnect_page_signals(scene)
				scene_deleted.emit(scene)
				scene.queue_free()

		Route.CachePolicy.ALWAYS_FREE:
			_disconnect_page_signals(scene)
			scene_deleted.emit(scene)
			scene.queue_free()


func _add_to_cache(scene: SceneBase) -> void:
	cached_nodes.append(scene)
	if cached_host and scene.get_parent() != cached_host:
		scene.reparent(cached_host)
	scene.reparent(cached_host)
	scene_cached.emit(scene)


func _switch_to_cached_scene(node_to_focus: SceneBase) -> void:
	_release_active_node()

	active_node = node_to_focus
	cached_nodes.erase(node_to_focus)

	var target_parent := content_host if content_host else self
	if node_to_focus.get_parent() != target_parent:
		node_to_focus.reparent(target_parent)
	node_to_focus.reparent(content_host)
	node_to_focus.fill_parent_rect()


func _on_immediate_destroy_request(scene: SceneBase) -> void:
	if scene == null or not is_instance_valid(scene):
		return

	_disconnect_page_signals(scene)
	cached_nodes.erase(scene)

	if scene == active_node:
		active_node = null

	scene_deleted.emit(scene)
	scene.queue_free()


func _on_delayed_destroy_request(scene: SceneBase) -> void:
	if scene == null or not is_instance_valid(scene):
		return

	scene.is_pending_destruction = true

	if scene != active_node:
		_on_immediate_destroy_request(scene)


func _connect_page_signals(scene: SceneBase) -> void:
	if not is_instance_valid(scene):
		return
	if not scene.destroy_request.is_connected(_on_immediate_destroy_request):
		scene.destroy_request.connect(_on_immediate_destroy_request)
	if not scene.delayed_destroy.is_connected(_on_delayed_destroy_request):
		scene.delayed_destroy.connect(_on_delayed_destroy_request)


func _disconnect_page_signals(scene: SceneBase) -> void:
	if not is_instance_valid(scene):
		return
	if scene.destroy_request.is_connected(_on_immediate_destroy_request):
		scene.destroy_request.disconnect(_on_immediate_destroy_request)
	if scene.delayed_destroy.is_connected(_on_delayed_destroy_request):
		scene.delayed_destroy.disconnect(_on_delayed_destroy_request)


func _is_active_the_same_scene(packed_scene: PackedScene) -> bool:
	return active_node != null and active_node.scene_file_path == packed_scene.resource_path


func _find_cached_node(packed_scene: PackedScene) -> SceneBase:
	for scene in cached_nodes:
		if is_instance_valid(scene) and scene.scene_file_path == packed_scene.resource_path:
			return scene
	return null


## Purge all cached and active scenes. Used when loading a save to prevent crashes
## when cacheable scenes are actively open.
func purge() -> void:
	for scene in cached_nodes:
		if is_instance_valid(scene):
			_disconnect_page_signals(scene)
			scene.queue_free()
	cached_nodes.clear()

	if is_instance_valid(active_node):
		_disconnect_page_signals(active_node)
		active_node.queue_free()
		active_node = null
