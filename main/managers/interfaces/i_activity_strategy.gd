extends RefCounted
class_name IActivityStrategy

func initialize(data: Dictionary, content_id: String) -> void:
	assert(false, "initialize is not implemented")


func cleanup() -> void:
	assert(false, "cleanup is not implemented")

func swap() -> void:
	assert(false, "swapping is not implemented")

func get_type() -> ActivityManager.ActivityType:
	return ActivityManager.ActivityType.COMBAT
	assert(false, "get_type is not implemented")


func get_data() -> Dictionary:
	assert(false, "get_display_data is not implemented")
	return {}


func get_ids() -> Dictionary:
	assert(false, "get_ids is not implemented")
	return {}
