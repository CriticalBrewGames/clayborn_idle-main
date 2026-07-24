extends InventoryTooltipProperty

const EMPTY_EFFECT: String = "free_effect_slot"

func _display(item_stack: ItemStack) -> void:
	if item_stack.extra_properties.has("effects"):
		var effect_list: Array = item_stack.extra_properties.get("effects", [])
		for effect in effect_list:
			if effect == "":
				add_bbcode(_get_formatted_string(_get_localized_effect_name(EMPTY_EFFECT)))
			else:
				add_bbcode(_get_formatted_string(_get_localized_effect_name(effect)))


func _get_formatted_string(effect_name: String) -> String:
	return "[i]- %s[/i]\n" % effect_name


func _get_localized_effect_name(effect_id: String) -> String:
	return tr(effect_id)
