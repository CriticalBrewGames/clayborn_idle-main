@icon("res://assetlib/art/editor_icons/activity_manager.svg")
extends Node
class_name ActivityManager

enum ActivityType { NONE, COMBAT, CRAFTING, QUEST, KILL_QUEST }
enum EndReason { REPLACED, # Use when a actvity is reaplced by conflict (Combat -> Skilling)
				COMPLETED, # Use when a actvity is completed (Like a quest)
				SWAPED # Use when a activity been repleced with the same time of activity (combat -> combat)
}

signal activity_started(activity_type: IActivityStrategy)
signal activity_ended(activity_type: IActivityStrategy, reason: EndReason)
signal activity_updated(activity_type: IActivityStrategy)

var _activity_conflicts: Dictionary = {
	ActivityType.COMBAT: [ActivityType.CRAFTING],  # Combat conflicts with crafting
	ActivityType.CRAFTING: [ActivityType.COMBAT],  # Crafting conflicts with combat
	ActivityType.QUEST: [],  # Quest doesn't conflict with anything
}

var _active_activitys: Array[IActivityStrategy]


func add_activity(activity_strategy: IActivityStrategy):
	if activity_strategy.get_type() == ActivityType.NONE:
		return
	
	end_activity(activity_strategy.get_type(), EndReason.SWAPED)
	_active_activitys.append(activity_strategy)
	
	var conflicting_activitys = _get_conflicting_activities(activity_strategy.get_type())
	print(conflicting_activitys)
	for conflict in conflicting_activitys:
		end_activity(conflict.get_type(), EndReason.REPLACED)
	
	print(_active_activitys)
	emit_signal("activity_started", activity_strategy)


func _get_conflicting_activities(new_activity: ActivityType) -> Array[IActivityStrategy]:
	var conflicts: Array[IActivityStrategy] = []
	var new_conflicts = _activity_conflicts.get(new_activity, [])
	
	for act in _active_activitys:
		if new_conflicts.has(act.get_type()):
			conflicts.append(act)
	
	return conflicts


func notify_activity_updated(activity_strategy: IActivityStrategy) -> void:
	if activity_strategy == null:
		return
	emit_signal("activity_updated", activity_strategy)


func end_activity(actvity_type: ActivityType, reason: EndReason = EndReason.COMPLETED):
	for act in _active_activitys:
		if act.get_type() == actvity_type:
			emit_signal("activity_ended", act, reason)
			if reason == EndReason.SWAPED:
				act.swap()
			else:
				act.cleanup()
			
			_active_activitys.erase(act)
			break


func has_typed_activity(actvity_type: ActivityType) -> IActivityStrategy:
	for act in _active_activitys:
		if act.get_type() == actvity_type:
			return act
	return null


func get_activitys() -> Dictionary:
	var _result: Dictionary
	
	for activity in _active_activitys:
		var id = activity.get_ids()
		_result.merge(id)
	
	return _result
