class_name PopupLinks extends Node


static var PAYLOAD_POPUP_LINKS: Dictionary[StringName, PopupDescriber] = {
	&"save": preload("res://main/popups/describers/save.tres"),
} 


static func get_resource(payload: StringName) -> PopupDescriber:
	return PAYLOAD_POPUP_LINKS.get(payload, null)
