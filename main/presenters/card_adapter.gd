## Lightweight card wrapper for CardMediator + UI skill_card Dictionary binding.
extends Node
class_name CardAdapter

signal card_clicked
signal card_stopped
signal card_completed

const CARD_SCENE := preload("res://ui/features/skills/widgets/skill_card/skill_card.tscn")

var card_data: BaseCardData
var state_manager: ContentStateMachine
var ui_view: Control
var unlocker: Unlocker
var _process_time: float = 0.0
var _elapsed: float = 0.0
var _running: bool = false
var _bonus_processor: SkillBonusProcessor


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
	_process_time = data.time_to_process
	ui_view = CARD_SCENE.instantiate()
	parent_container.add_child(ui_view)
	ui_view.gui_input.connect(_on_gui_input)
	_apply_dictionary(_card_to_dict())


func set_bonus_processor(processor: SkillBonusProcessor) -> void:
	_bonus_processor = processor
	refresh_display()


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
	_elapsed = 0.0
	_set_progress(0.0)


func stop_card() -> void:
	_running = false
	if state_manager:
		state_manager.stop_card()
	_set_progress(0.0)


func reset_card() -> void:
	_running = false
	_elapsed = 0.0
	if state_manager:
		state_manager.reset_card()
	_set_progress(0.0)


func complete_card() -> void:
	_running = false
	if state_manager:
		state_manager.complete_card()
	_set_progress(1.0)


func setup_xp_rewards(_level_manager: PlayerSkillLevelManager) -> void:
	refresh_display()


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


func refresh_display() -> void:
	_apply_dictionary(_card_to_dict())


func update_with_bonuses(modified_rewards: Array, modified_time: float, processor: SkillBonusProcessor) -> void:
	_bonus_processor = processor
	_process_time = modified_time
	var data := _card_to_dict()
	data["time_to_process"] = modified_time
	data["item_rewards"] = modified_rewards
	_apply_dictionary(data)


func _process(delta: float) -> void:
	if not _running:
		return
	var duration := _process_time if _process_time > 0.0 else card_data.time_to_process
	if duration <= 0.0:
		_finish_cycle()
		return
	_elapsed += delta
	_set_progress(clampf(_elapsed / duration, 0.0, 1.0))
	if _elapsed >= duration:
		_finish_cycle()


func _finish_cycle() -> void:
	_running = false
	_elapsed = 0.0
	emit_signal("card_completed")


func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if state_manager and state_manager.is_running():
			emit_signal("card_stopped")
			stop_card()
		else:
			emit_signal("card_clicked")


func _on_locked() -> void:
	if state_manager:
		state_manager.lock_card()
	_set_locked_overlay(true)


func _on_unlocked() -> void:
	if state_manager and state_manager.is_locked():
		state_manager.reset_card()
	_set_locked_overlay(false)


func _card_to_dict() -> Dictionary:
	var rewards: Array = card_data.item_rewards
	var time_val := card_data.time_to_process
	if _bonus_processor:
		rewards = _bonus_processor.apply_to_rewards(card_data.item_rewards)
		time_val = _bonus_processor.apply_to_time(card_data.time_to_process)
	return {
		"card_id": card_data.card_id,
		"name": card_data.get_card_name(),
		"icon": card_data.card_texture,
		"time_to_process": time_val,
		"item_rewards": rewards,
		"item_requirements": card_data.item_requirements,
		"xp_rewards": card_data.xp_rewards,
	}


func _apply_dictionary(data: Dictionary) -> void:
	if ui_view == null:
		return
	var title: Label = ui_view.find_child("Label", true, false) as Label
	if title:
		title.text = str(data.get("name", ""))
	var progress: ProgressBar = ui_view.find_child("ProgressBar", true, false) as ProgressBar
	if progress:
		progress.value = 0.0
		progress.max_value = 1.0


func _set_progress(ratio: float) -> void:
	if ui_view == null:
		return
	var progress: ProgressBar = ui_view.find_child("ProgressBar", true, false) as ProgressBar
	if progress:
		progress.value = ratio


func _set_locked_overlay(locked: bool) -> void:
	if ui_view == null:
		return
	var overlay: Control = ui_view.get_node_or_null("Panel") as Control
	if overlay:
		overlay.visible = locked
