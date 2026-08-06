class_name AppError
extends RefCounted

enum Severity {
	INFO = 0,
	WARNING = 1,
	ERROR = 2,
	FATAL = 3
}

var domain: StringName       # &"Router", &"Inventory", &"Factory"
var code: int                # Domain-specific enum code
var message: String          # Dev-facing technical detail
var context: Dictionary      # Key-value metadata (e.g. {"route_id": "shop", "user_level": 5})
var severity: Severity

func _init(p_domain: StringName, p_code: int, p_message: String, p_context: Dictionary = {}, p_severity: Severity = Severity.ERROR) -> void:
	domain = p_domain
	code = p_code
	message = p_message
	context = p_context
	severity = p_severity
	

func _to_string() -> String:
	return "[%s Error #%d - %s]: %s | Context: %s" % [domain, code, Severity.keys()[severity], message, context]
