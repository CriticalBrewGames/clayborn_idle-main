## TimeUtils already exists at res://ui/features/combat/views/widgets/time_utils.gd.
## This file re-exports the same API for archive-compatible main/utils imports.
## Prefer the UI class_name TimeUtils; do not declare a second class_name here.
extends RefCounted

static func time_conversion(time_in_sec: float, start_value: float = -1) -> String:
	return TimeUtils.time_conversion(time_in_sec, start_value)
