class_name PopupLinks extends Node

## Payload → describer map used as Route.popup_describer sources / runtime fallbacks.
## Stable popups prefer packed Route.scene; describers still ride on the Route for
## window metadata (title/size/name/content) and optional describer-only assembly.


static var PAYLOAD_POPUP_LINKS: Dictionary[StringName, PopupDescriber] = {
	&"save": preload("res://main/popups/describers/save.tres"),
	&"inventory": preload("res://main/popups/describers/inventory.tres"),
	&"gear": preload("res://main/popups/describers/gear.tres"),
}


static func get_resource(payload: StringName) -> PopupDescriber:
	return PAYLOAD_POPUP_LINKS.get(payload, null)
