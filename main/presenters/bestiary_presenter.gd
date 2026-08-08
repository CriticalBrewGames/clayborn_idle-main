## Hosts the packed UI bestiary template and feeds MonsterMilestones kill data.
## Packed as InjectableScene → $BestiaryTemplate (see placeholders/bestiary_scene.tscn).
extends SceneBase
class_name BestiaryPresenter

var monster_milestones: MonsterMilestones
var _ui: Control
var _controller: Node


func _ready() -> void:
	scene_type = SceneType.BESTIARY
	_ui = get_node_or_null("BestiaryTemplate") as Control
	_controller = _ui.find_child("Controller", true, false) if _ui else null
	_apply_dependencies()


func initialize_dependencies(dependencies: Dictionary) -> void:
	## Called before entering the tree; store only. Wiring runs from _ready via _apply_dependencies.
	monster_milestones = dependencies.get("monster_milestones")


func _apply_dependencies() -> void:
	if monster_milestones and monster_milestones.has_signal("track_updated"):
		if not monster_milestones.track_updated.is_connected(_on_track_updated):
			monster_milestones.track_updated.connect(_on_track_updated)
	_refresh_entries()


func _refresh_entries() -> void:
	if _controller == null:
		_controller = _ui.find_child("Controller", true, false) if _ui else null
	if _controller == null or not _controller.has_method("load_entries"):
		return
	var entries: Array[BestiaryEntry] = []
	if monster_milestones:
		entries = BestiaryAdapter.from_milestones(monster_milestones)
	else:
		entries = BestiarySampleCatalog.build()
	_controller.load_entries(entries)


func _on_track_updated(_monster_id: String) -> void:
	_refresh_entries()
