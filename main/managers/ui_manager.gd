@icon("res://assetlib/art/editor_icons/ui_manager.svg")
## This nodes handle the caching of the different scenes

extends BaseManager
class_name UiManager

signal new_scene_added
signal scene_deleted
signal scene_cached

## Optional Control where active scenes are parented (main Content area).
@export var content_host: Node

var cached_nodes: Array[SceneBase] = []
var active_node: SceneBase


## Append a new scene to the tree. Return the new node if its added to the scene
## return null if the scene is already cached and just switched to the scene or the current scene is already the packed scene
func validate_scenes(scene_to_add: PackedScene) -> SceneBase:
	if _is_active_the_same_scene(scene_to_add):
		return null

	var scene_as_cached_node: SceneBase = _validate_cached_nodes(scene_to_add)
	if scene_as_cached_node != null:
		_switch_to_scene(scene_as_cached_node)
		return null
	
	_push_active_to_cache()
	_queue_free_scenes()
	
	active_node = scene_to_add.instantiate()
	var parent_node: Node = content_host if content_host else self
	parent_node.add_child(active_node)
	emit_signal("new_scene_added")
	return active_node


## Check if the given packed scene represents the same scene as the current active node
func _is_active_the_same_scene(packed_scene: PackedScene) -> bool:
	if active_node != null and active_node.scene_file_path == packed_scene.resource_path:
		return true
	return false


## Check if a scene with the same file path is already cached
## Returns the cached Node instance if found, null otherwise
func _validate_cached_nodes(packed_scene: PackedScene) -> SceneBase:
	for scene in cached_nodes:
		if scene != null and scene.scene_file_path == packed_scene.resource_path:
			return scene
	return null


## Move the current active scene to the cache
func _push_active_to_cache() -> void:
	if active_node != null:
		cached_nodes.append(active_node)
		active_node.connect("destroy_request", _on_cache_remove_request)


## Set the given node as active, cache the previous one
func _switch_to_scene(node_to_focus: SceneBase) -> void:
	_push_active_to_cache()
	active_node = node_to_focus
	cached_nodes.erase(node_to_focus)
	node_to_focus.show_ui()
	_queue_free_scenes()


## Check all cached scenes, and remove the ones which don't need to be cached
func _queue_free_scenes() -> void:
	# Filter out null values and process valid scenes
	var valid_scenes: Array[SceneBase] = []
	for scene in cached_nodes:
		if scene != null:
			valid_scenes.append(scene)
	
	# Process valid scenes
	for scene in valid_scenes:
		if scene.get("is_node_processing"):
			if scene.is_node_processing:
				scene.hide_ui()
			else:
				cached_nodes.erase(scene)
				scene.queue_free()
		else:
			cached_nodes.erase(scene)
			scene.queue_free()


## Remove the Node when it emits the destroy_request signal
func _on_cache_remove_request(scene: SceneBase) -> void:
	if scene != active_node and scene != null:
		cached_nodes.erase(scene)
		scene.queue_free()


## Purge all cached and active scenes. Used when loading a save to prevent crashes
## when cacheable scenes are actively open.
func purge() -> void:
	# Free all cached scenes
	for scene in cached_nodes:
		if scene != null and is_instance_valid(scene):
			# Disconnect signal if connected
			if scene.is_connected("destroy_request", _on_cache_remove_request):
				scene.disconnect("destroy_request", _on_cache_remove_request)
			scene.queue_free()
	
	# Clear the cached nodes array
	cached_nodes.clear()
	
	# Free the active scene
	if active_node != null and is_instance_valid(active_node):
		# Disconnect signal if connected
		if active_node.is_connected("destroy_request", _on_cache_remove_request):
			active_node.disconnect("destroy_request", _on_cache_remove_request)
		active_node.queue_free()
		active_node = null
