## Wires Core QuestSessionController / QuestKillTracker to packed UI quest template.
## Packed as SceneBase → $QuestTemplate (see placeholders/quest_scene.tscn).
extends SceneBase
class_name QuestPresenter

@export var quest_cards_group: ResourceGroup

var activity_manager: ActivityManager
var player_level_manager: PlayerSkillLevelManager
var quest_milestones: QuestMilestones
var monster_milestones: MonsterMilestones

var card_mediator: CardMediator
var session: QuestSessionController
var skill_level_controller: SkillLevelController
var kill_tracker: QuestKillTracker
var inventory_communicator: InventoryCommunicator

var _ui: Control
var _cards: Array = []
var _lazy_cards: LazyCardCollection


func _ready() -> void:
	_ui = get_node_or_null("QuestTemplate") as Control
	_build_core()
	_apply_dependencies()
	_load_cards()


func _build_core() -> void:
	inventory_communicator = InventoryCommunicator.new()
	inventory_communicator.name = "InventoryCommunicator"
	inventory_communicator.target = "PlayerInventory"
	add_child(inventory_communicator)

	card_mediator = CardMediator.new()
	card_mediator.name = "CardMediator"
	card_mediator.inventory_communicator = inventory_communicator
	add_child(card_mediator)

	skill_level_controller = SkillLevelController.new()
	add_child(skill_level_controller)

	kill_tracker = QuestKillTracker.new()
	kill_tracker.name = "QuestKillTracker"
	add_child(kill_tracker)

	session = QuestSessionController.new()
	session.name = "QuestSessionController"
	add_child(session)
	session.setup(card_mediator, skill_level_controller, kill_tracker)
	session.destroy_request.connect(_on_session_destroy)
	if session.has_signal("kill_display_needed"):
		session.kill_display_needed.connect(_on_kill_display_needed)

	if not card_mediator.card_started.is_connected(_on_started):
		card_mediator.card_started.connect(_on_started)
	if not card_mediator.card_stopped.is_connected(_on_stopped):
		card_mediator.card_stopped.connect(_on_stopped)


func _load_cards() -> void:
	var group := quest_cards_group
	if group == null:
		group = load("res://assetlib/gameplay/groups/quest_group.tres") as ResourceGroup
	if group == null:
		return
	var grid := _ui.find_child("GridContainer", true, false) as GridContainer
	if grid == null:
		# Quest template may use a different content host — fall back to first GridContainer/VBox.
		grid = _ui.find_child("QuestCards", true, false) as GridContainer
	var scroll := _ui.find_child("ScrollContainer", true, false) as ScrollContainer
	if grid == null or scroll == null:
		push_warning("QuestPresenter: lazy card grid or scroll container not found")
		return

	_lazy_cards = LazyCardCollection.new()
	_lazy_cards.name = "LazyCards"
	add_child(_lazy_cards)
	_lazy_cards.card_resource_ready.connect(_hydrate_card)
	_lazy_cards.card_resource_failed.connect(_on_card_resource_failed)
	_lazy_cards.setup(scroll, grid, group.paths)


func _hydrate_card(resource: Resource, slot: LazyCardSlot) -> void:
	var card_data := resource as BaseCardData
	if card_data == null:
		slot.visible = false
		push_warning("QuestPresenter: non-card resource %s" % slot.resource_path)
		return

	var adapter := CardAdapter.new()
	adapter.name = "Quest_%s" % card_data.card_id
	add_child(adapter)
	adapter.begin_update()
	adapter.setup(card_data, slot)
	session.register_card(adapter)
	adapter.end_update()
	_cards.append(adapter)


func _on_card_resource_failed(path: String) -> void:
	push_warning("QuestPresenter: failed to hydrate %s" % path)


func initialize_dependencies(dependencies: Dictionary) -> void:
	## Called before entering the tree; store only. Wiring runs from _ready via _apply_dependencies.
	activity_manager = dependencies.get("activity_manager")
	player_level_manager = dependencies.get("player_level_manager")
	quest_milestones = dependencies.get("quest_milestones")
	monster_milestones = dependencies.get("monster_milestones")


func _apply_dependencies() -> void:
	if session:
		session.initialize_dependencies({
			"activity_manager": activity_manager,
			"player_level_manager": player_level_manager,
			"quest_milestones": quest_milestones,
			"monster_milestones": monster_milestones,
		})


func autostart(content_id: String) -> void:
	is_node_processing = true
	session.autostart(content_id)
	if _lazy_cards:
		_lazy_cards.request_card(content_id)


func _on_started(_card_data: BaseCardData, _stop: Callable) -> void:
	is_node_processing = true


func _on_stopped() -> void:
	is_node_processing = false
	emit_signal("destroy_request", self)


func _on_session_destroy(_controller) -> void:
	is_node_processing = false
	emit_signal("destroy_request", self)


func _on_kill_display_needed(card_data: BaseCardData, tracker: QuestKillTracker) -> void:
	# UI quest cards may expose progress labels; push Dictionary progress when available.
	for card in _cards:
		if card.get_card_data() == card_data and card.ui_view:
			var label: Label = card.ui_view.find_child("ProgressLabel", true, false) as Label
			if label and tracker and tracker.has_method("get_progress_text"):
				label.text = tracker.get_progress_text()
			elif label:
				label.text = "Kill quest active"
