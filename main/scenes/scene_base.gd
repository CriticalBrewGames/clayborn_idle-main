## Content page base: cache policy, processing, and destroy lifecycle on top of InjectableScene.
class_name SceneBase
extends InjectableScene

signal destroy_request(scene_to_destroy: SceneBase)
## Delayed destroy only destroys the scene if it's cached / next time being cached.
signal delayed_destroy(scene: SceneBase)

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


func _ready() -> void:
	fill_parent_rect()
	_fill_primary_ui_child()
	super._ready()


## First Control child is the packed UI template; stretch it to this page root.
func _fill_primary_ui_child() -> void:
	for child in get_children():
		if child is Control:
			var ui := child as Control
			ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			ui.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			ui.size_flags_vertical = Control.SIZE_EXPAND_FILL
			return


func connect_method_to_page_request(_signal_name: StringName, _callable: Callable, _flags: int = 0) -> void:
	pass


func autostart(_content_id: String) -> void:
	pass


func start_processing() -> void:
	is_node_processing = true


func finish_processing() -> void:
	is_node_processing = false


func request_destroy() -> void:
	destroy_request.emit(self)


func request_delayed_destroy() -> void:
	delayed_destroy.emit(self)
