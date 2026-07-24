extends Node
class_name StringUtils

static func clean_loaded_text(raw_text: String) -> String:
	return raw_text.replace("\\n", "\n")
