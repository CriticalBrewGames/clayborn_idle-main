## Composes Core gathering controllers with packed UI skill_template for a skill_id.
## Packed as SceneBase → $SkillTemplate (see placeholders/*_scene.tscn).
extends SceneBase
class_name GatheringSkillPresenter

@export var skill_id: String = "mining"
@export var cards_group: ResourceGroup

var activity_manager: ActivityManager
var player_level_manager: PlayerSkillLevelManager
var quest_milestones: QuestMilestones

var card_mediator: CardMediator
var gathering_presenter: GatheringPresenter
var scene_controller: GatheringSceneController
var skill_level_controller: SkillLevelController
var inventory_communicator: InventoryCommunicator

var _ui: Control
var _cards: Array = []
var _side_bar: Node
var _active_skill: Skill


func _ready() -> void:
	_ui = get_node_or_null("SkillTemplate") as Control
	_build_core_stack()
	_load_cards()
	_apply_dependencies()


func _build_core_stack() -> void:
	inventory_communicator = InventoryCommunicator.new()
	inventory_communicator.name = "InventoryCommunicator"
	inventory_communicator.target = "PlayerInventory"
	add_child(inventory_communicator)

	card_mediator = CardMediator.new()
	card_mediator.name = "CardMediator"
	card_mediator.inventory_communicator = inventory_communicator
	add_child(card_mediator)

	gathering_presenter = GatheringPresenter.new()
	add_child(gathering_presenter)
	card_mediator.set_bonus_processor(gathering_presenter.bonus_processor)

	skill_level_controller = SkillLevelController.new()
	skill_level_controller.name = "SkillLevelController"
	add_child(skill_level_controller)

	scene_controller = GatheringSceneController.new()
	scene_controller.name = "GatheringSceneController"
	scene_controller.skill_id = skill_id
	add_child(scene_controller)
	scene_controller.setup(card_mediator, gathering_presenter, skill_level_controller)
	scene_controller.destroy_request.connect(_on_controller_destroy)

	if not card_mediator.card_completed.is_connected(_on_card_completed_xp):
		card_mediator.card_completed.connect(_on_card_completed_xp)
	if not card_mediator.card_started.is_connected(_on_card_started_flag):
		card_mediator.card_started.connect(_on_card_started_flag)
	if not card_mediator.card_stopped.is_connected(_on_card_stopped_flag):
		card_mediator.card_stopped.connect(_on_card_stopped_flag)


func _load_cards() -> void:
	if cards_group == null:
		push_warning("GatheringSkillPresenter[%s]: no cards_group" % skill_id)
		return
	var resources: Array = []
	cards_group.load_all_into(resources)
	resources.sort_custom(_sort_cards)

	var grid := _find_cards_grid()
	if grid == null:
		push_warning("GatheringSkillPresenter: card grid not found in skill template")
		return

	for card_data in resources:
		if not (card_data is BaseCardData):
			continue
		if card_data is CraftingCardData and card_data.is_card_hidden:
			continue
		var adapter := CardAdapter.new()
		adapter.name = "Card_%s" % card_data.card_id
		add_child(adapter)
		adapter.setup(card_data, grid)
		adapter.set_bonus_processor(gathering_presenter.bonus_processor)
		_cards.append(adapter)

	scene_controller.wire_cards(_cards)


func _sort_cards(a, b) -> bool:
	var ai: int = a.index_in_page if a is CraftingCardData else 0
	var bi: int = b.index_in_page if b is CraftingCardData else 0
	if ai == bi:
		return str(a.card_id) < str(b.card_id)
	return ai < bi


func _find_cards_grid() -> GridContainer:
	if _ui == null:
		return null
	return _ui.find_child("GridContainer", true, false) as GridContainer


func initialize_dependencies(dependencies: Dictionary) -> void:
	## Called before entering the tree; store only. Wiring runs from _ready via _apply_dependencies.
	activity_manager = dependencies.get("activity_manager")
	player_level_manager = dependencies.get("player_level_manager")
	quest_milestones = dependencies.get("quest_milestones")


func _apply_dependencies() -> void:
	if scene_controller:
		scene_controller.initialize_dependencies({
			"activity_manager": activity_manager,
			"player_level_manager": player_level_manager,
		})

	if player_level_manager:
		_active_skill = player_level_manager.get_skill_resource(skill_id)
		if _active_skill:
			_apply_upgrades(_active_skill.get_upgrades())
			if not _active_skill.upgrades_changed.is_connected(_on_upgrades_changed):
				_active_skill.upgrades_changed.connect(_on_upgrades_changed)
		_update_header()
		if not player_level_manager.xp_added.is_connected(_on_xp_added):
			player_level_manager.xp_added.connect(_on_xp_added)
		if not player_level_manager.level_up.is_connected(_on_level_up):
			player_level_manager.level_up.connect(_on_level_up)

	for card in _cards:
		if card.has_method("setup_locked_screen"):
			card.setup_locked_screen(player_level_manager, quest_milestones)
		if card.has_method("setup_xp_rewards"):
			card.setup_xp_rewards(player_level_manager)

func _on_upgrades_changed(upgrades: Dictionary) -> void:
	_apply_upgrades(upgrades)


func _apply_upgrades(upgrades: Dictionary) -> void:
	if scene_controller:
		scene_controller.on_upgrades_changed(upgrades)


func autostart(content_id: String) -> void:
	is_node_processing = true
	scene_controller.autostart(content_id)


func _on_card_started_flag(_card_data: BaseCardData, _stop: Callable) -> void:
	is_node_processing = true


func _on_card_stopped_flag() -> void:
	is_node_processing = false
	emit_signal("destroy_request", self)


func _on_controller_destroy(_controller) -> void:
	is_node_processing = false
	emit_signal("destroy_request", self)


func _on_card_completed_xp(card_data: BaseCardData) -> void:
	if skill_level_controller and card_data:
		skill_level_controller._on_card_completed(card_data)


func _on_xp_added(skill_id_changed: String, total_xp: float) -> void:
	_push_side_bar_xp(skill_id_changed, total_xp)
	if skill_id_changed == skill_id:
		_update_header()


func _on_level_up(skill_id_changed: String, level: int) -> void:
	_push_side_bar_level(skill_id_changed, level)
	if skill_id_changed == skill_id:
		_update_header()


func _update_header() -> void:
	if player_level_manager == null or _ui == null:
		return
	var header := _ui.find_child("SkillHeader", true, false)
	if header == null:
		return
	if header.has_method("set_skill_identity"):
		header.set_skill_identity(
			player_level_manager.get_skill_name(skill_id),
			player_level_manager.get_skill_icon(skill_id)
		)
	var level := player_level_manager.get_skill_level(skill_id)
	var progress_ratio := 1.0 if level >= PlayerSkillLevelManager.LEVEL_HARD_CAP else _get_level_progress(level)
	if header.has_method("set_xp_progress"):
		header.set_xp_progress(level, progress_ratio)


func _get_level_progress(level: int) -> float:
	var total_xp := player_level_manager.get_skill_xp(skill_id)
	var level_start_xp := LevelMath.get_total_xp_for_level(level)
	var next_level_xp := LevelMath.get_total_xp_for_level(level + 1)
	var level_span := next_level_xp - level_start_xp
	if level_span <= 0:
		return 0.0
	return clampf((total_xp - level_start_xp) / float(level_span), 0.0, 1.0)


func _push_side_bar_xp(sid: String, xp: float) -> void:
	var bar := _get_side_bar()
	if bar and bar.has_method("set_skill_xp"):
		bar.set_skill_xp(sid, xp)
	elif bar and bar.has_method("update_skill"):
		bar.update_skill(sid, {"xp": xp, "skill_id": sid})


func _push_side_bar_level(sid: String, level: int) -> void:
	var bar := _get_side_bar()
	if bar and bar.has_method("set_skill_level"):
		bar.set_skill_level(sid, level)
	elif bar and bar.has_method("update_skill"):
		bar.update_skill(sid, {"level": level, "skill_id": sid})


func _get_side_bar() -> Node:
	if _side_bar and is_instance_valid(_side_bar):
		return _side_bar
	_side_bar = get_tree().root.find_child("SideBarContainer", true, false)
	return _side_bar
