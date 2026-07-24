extends SceneBase
## Thin SceneBase wrapper hosting a UI template until feature controllers are wired.

@export var hosted_scene: PackedScene


func _ready() -> void:
	if hosted_scene and get_child_count() == 0:
		var host := hosted_scene.instantiate()
		add_child(host)
