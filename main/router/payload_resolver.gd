class_name PayloadResolver
extends Node

@export var router: Router
@export var cache_manager: CacheManager


func _ready() -> void:
	if cache_manager and not cache_manager.new_scene_added.is_connected(_on_new_scene_added):
		cache_manager.new_scene_added.connect(_on_new_scene_added)


func _on_new_scene_added(new_page: SceneBase) -> void:
	if new_page == null or not is_instance_valid(new_page):
		return
	if not new_page.new_page_request.is_connected(_on_page_request):
		new_page.new_page_request.connect(_on_page_request)


func _on_page_request(payload: StringName) -> void:
	if router:
		router.navigate(payload)
