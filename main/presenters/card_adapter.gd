## Card wrapper for CardMediator. Maps domain data → UI DTO and item miniature previews.
extends ICraftingCard
class_name CardAdapter

signal card_clicked
signal card_stopped
signal card_completed

const CARD_SCENE := preload("res://ui/features/skills/widgets/skill_card/skill_card.tscn")

var card_data: BaseCardData
var state_manager: ContentStateMachine
var ui_view: Control
var unlocker: Unlocker

var _bonus_processor: SkillBonusProcessor
var _level_manager: PlayerSkillLevelManager
var _running: bool = false
var _update_depth: int = 0
var _refresh_pending: bool = false


func _ready() -> void:
	if state_manager == null:
		state_manager = ContentStateMachine.new()
		add_child(state_manager)
	if unlocker == null:
		unlocker = Unlocker.new()
		add_child(unlocker)
		unlocker.locked.connect(_on_locked)
		unlocker.unlocked.connect(_on_unlocked)


func setup(data: BaseCardData, parent_container: Control) -> void:
	card_data = data
	ui_view = CARD_SCENE.instantiate()
	parent_container.add_child(ui_view)
	_bind_skill_card_signals()
	_request_refresh()


## Coalesces several dependency/setup changes into one card render. Lazy card
## hydration uses this to avoid rebuilding XP labels, locks, and item miniatures
## for every individual setter.
func begin_update() -> void:
	_update_depth += 1


func end_update() -> void:
	_update_depth = maxi(_update_depth - 1, 0)
	if _update_depth == 0 and _refresh_pending:
		_refresh_pending = false
		refresh_display()


func set_bonus_processor(processor: SkillBonusProcessor) -> void:
	_bonus_processor = processor
	_request_refresh()


func get_card_data() -> BaseCardData:
	return card_data


func get_state_manager() -> ContentStateMachine:
	return state_manager


func get_ui_manager():
	return self


func start_card() -> void:
	if state_manager:
		state_manager.start_card()
	_running = true
	var skill_card := _skill_card()
	if skill_card:
		skill_card.start_card()


func stop_card() -> void:
	_running = false
	if state_manager:
		state_manager.stop_card()
	var skill_card := _skill_card()
	if skill_card:
		skill_card.stop_card()


func reset_card() -> void:
	_running = false
	if state_manager:
		state_manager.reset_card()
	var skill_card := _skill_card()
	if skill_card:
		skill_card.stop_card()


func complete_card() -> void:
	_running = false
	if state_manager:
		state_manager.complete_card()
	var skill_card := _skill_card()
	if skill_card:
		skill_card.stop_card()


func setup_xp_rewards(level_manager: PlayerSkillLevelManager) -> void:
	_level_manager = level_manager
	_request_refresh()


func setup_locked_screen(level_manager: PlayerSkillLevelManager, quest_milestones: QuestMilestones) -> void:
	if unlocker == null:
		return
	unlocker.set_level_manager(level_manager)
	unlocker.set_quest_milestones(quest_milestones)
	if card_data and card_data.unlock_requirements:
		if card_data.unlock_requirements.skill_lvls.size() > 0:
			unlocker.add_skill_locks(card_data.unlock_requirements.skill_lvls)
		if card_data.unlock_requirements.quests_id.size() > 0:
			unlocker.add_quest_locks(card_data.unlock_requirements.quests_id)
	_request_refresh()


func _request_refresh() -> void:
	if _update_depth > 0:
		_refresh_pending = true
		return
	refresh_display()


func refresh_display() -> void:
	var skill_card := _skill_card()
	if skill_card == null or card_data == null:
		return

	var is_locked := state_manager != null and state_manager.is_locked()
	var dto := CraftingCardDisplayMapper.to_display_data(
		card_data,
		_level_manager,
		_bonus_processor,
		is_locked,
	)
	skill_card.setup(dto)
	_mount_item_previews(skill_card)


func update_with_bonuses(modified_rewards: Array, modified_time: float, processor: SkillBonusProcessor) -> void:
	_bonus_processor = processor
	refresh_display()


func _skill_card() -> SkillCard:
	return ui_view as SkillCard


func _bind_skill_card_signals() -> void:
	var skill_card := _skill_card()
	if skill_card == null:
		return

	var start_on_press := Callable(skill_card, "_on_pressed")
	if skill_card.pressed.is_connected(start_on_press):
		skill_card.pressed.disconnect(start_on_press)
	if not skill_card.pressed.is_connected(_on_skill_card_pressed):
		skill_card.pressed.connect(_on_skill_card_pressed)
	if not skill_card.action_request.is_connected(_on_skill_card_completed):
		skill_card.action_request.connect(_on_skill_card_completed)


func _mount_item_previews(skill_card: SkillCard) -> void:
	if card_data == null:
		return

	var has_input := not card_data.item_requirements.is_empty()
	skill_card.get_input_panel().visible = has_input
	if has_input:
		SkillCardMiniatureBinder.populate_from_describers(
			skill_card.get_input_items_host(),
			card_data.item_requirements,
		)
	else:
		SkillCardMiniatureBinder.clear(skill_card.get_input_items_host())

	var rewards: Array[ResourceDescriber] = card_data.item_rewards
	if _bonus_processor:
		rewards = _bonus_processor.apply_to_rewards(card_data.item_rewards)
	SkillCardMiniatureBinder.populate_from_describers(
		skill_card.get_output_items_host(),
		rewards,
	)


func _on_skill_card_pressed() -> void:
	if _running:
		emit_signal("card_stopped")
		stop_card()
	else:
		emit_signal("card_clicked")


func _on_skill_card_completed(_payload: StringName) -> void:
	_running = false
	emit_signal("card_completed")


func _on_locked() -> void:
	if state_manager:
		state_manager.lock_card()
	if _update_depth > 0:
		_refresh_pending = true
		return
	var skill_card := _skill_card()
	if skill_card:
		skill_card.set_locked(true)


func _on_unlocked() -> void:
	if state_manager and state_manager.is_locked():
		state_manager.reset_card()
	if _update_depth > 0:
		_refresh_pending = true
		return
	var skill_card := _skill_card()
	if skill_card:
		skill_card.set_locked(false)
