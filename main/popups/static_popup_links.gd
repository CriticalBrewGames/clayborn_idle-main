class_name PopupLinks extends Node

## Legacy payload → describer map. Stable popups now use packed Route.scene;
## keep describers available for tools / runtime assembly fallbacks.


static var PAYLOAD_POPUP_LINKS: Dictionary[StringName, PopupDescriber] = {
	&"save": preload("res://main/popups/describers/save.tres"),
	&"inventory": preload("res://main/popups/describers/inventory.tres"),
	&"gear": preload("res://main/popups/describers/gear.tres"),
}


static func get_resource(payload: StringName) -> PopupDescriber:
	return PAYLOAD_POPUP_LINKS.get(payload, null)
