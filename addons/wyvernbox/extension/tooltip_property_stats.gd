extends InventoryTooltipProperty

static var all_bonuses_dict := {}

const item_bonus_locale_string := "item_bonus_%s"
const item_bonus_paths := "res://example/wyvernbox/equip_bonuses/"
const wyvernshield_suffixes := [43, 37, 36, 42, 38, 47, 94, 95]  # "+%$*&/^_"
const wyvernshield_suffix_labels := ["{0}", "{0}%", "x{0}", "x{0}", "{0}", "{0}", "{0}", "{0}"]
const wyvernshield_suffix_show_plus := [true, true, false, false, true, true, false, false]

# Stats that should be displayed as percentages (value * 100 + "%") even without _percent suffix
const PERCENTAGE_DISPLAY_STATS := ["crit_chance", "parry_chance"]

## Returns a formatted display of a stat with a value. [br]
## If [code]use_rich[/code], you can specify colors for bonus (+), malus (-) and neutral (=0)
static func get_stat_label(stat_with_suffix : String, values, use_rich : bool = false, hex_bonus : String = "858ffd", hex_malus : String = "ff6060", hex_neutral : String = "6a6a6a") -> String:
	if !values is Array: values = [values]
	var first := true
	var stat_suffix_idx : int = wyvernshield_suffixes.find(stat_with_suffix.unicode_at(stat_with_suffix.length() - 1))
	var is_percent_stat := stat_with_suffix.ends_with("_percent") or stat_with_suffix in PERCENTAGE_DISPLAY_STATS
	var line := ""
	for i in values.size():
		var value = values[i]

		if stat_suffix_idx != -1:
			line = wyvernshield_suffix_labels[stat_suffix_idx].format([line])

		var bonus_res : EquipBonus = null
		var stat_name_for_bonus = stat_with_suffix
		if is_percent_stat:
			# Remove "_percent" suffix when looking up bonus resource
			stat_name_for_bonus = stat_with_suffix.left(stat_with_suffix.length() - 8)
		
		if !all_bonuses_dict.has(stat_with_suffix):
			bonus_res = load(item_bonus_paths.path_join(stat_name_for_bonus.left(stat_name_for_bonus.length() - 1) if stat_suffix_idx != -1 else stat_name_for_bonus) + ".tres")
			all_bonuses_dict[stat_with_suffix] = bonus_res

		else:
			bonus_res = all_bonuses_dict[stat_with_suffix]

		if bonus_res == null:
			# Use the base stat name (without _percent) for translation
			var translation_key = stat_with_suffix
			if is_percent_stat:
				translation_key = stat_name_for_bonus
			line += (TranslationServer.translate(item_bonus_locale_string % translation_key) + ": ")

		else:
			line += (TranslationServer.translate(bonus_res.name) + ": ")

		# Handle Vector2 separately
		if typeof(value) == TYPE_VECTOR2:
			# Treat Vector2(x, y) as a "range" x–y
			var min_val = value.x
			var max_val = value.y
			
			# Convert to percentage if it's a percent stat
			if is_percent_stat:
				min_val = value.x * 100
				max_val = value.y * 100
			
			min_val = snapped(min_val, 0.01)
			if(min_val == floor(min_val)):
				min_val = snapped(min_val, 0.1)
				
			max_val = snapped(max_val, 0.01)
			if(max_val == floor(max_val)):
				max_val = snapped(max_val, 0.0)
			
			var color = hex_bonus if max_val > 0.0 else (hex_neutral if max_val == 0.0 else hex_malus)
			
			var percent_suffix = "%" if is_percent_stat else ""
			
			if use_rich:
				# "@[color=#color]prefix min_val - max_val"
				line += ("%s[color=#%s]%s-%s%s[/color]" % [
					("" if first else "/"),
					color,
					min_val,
					max_val,
					percent_suffix
			])
			else:
				line += ("%s%s-%s%s" % [
					("" if first else "/"),
					min_val,
					max_val,
					percent_suffix
				])

		# Handle single float (original behavior)
		else:
			var display_value = value
			# Convert to percentage if it's a percent stat
			if is_percent_stat:
				display_value = value * 100
			
			var color = hex_bonus if display_value > 0.0 else (hex_neutral if display_value == 0.0 else hex_malus)
			
			# For percent stats, use "%" suffix instead of "+" prefix
			var prefix = ""
			var suffix = ""
			if is_percent_stat:
				suffix = "%"
			else:
				prefix = "+" if display_value >= 0.0 and (stat_suffix_idx == -1 or wyvernshield_suffix_show_plus[stat_suffix_idx]) else ""
			
			if use_rich:
				line += ("%s[color=#%s]%s%s%s[/color]" % [("" if first else "/"), color, prefix, display_value, suffix])
			else:
				line += ("%s%s%s%s" % [("" if first else "/"), prefix, display_value, suffix])

		first = false

	return line


func _display(item_stack):
	if item_stack.extra_properties.has(&"stats"):
		if !is_label_empty(): add_spacing(2.0, false)
		_show_equip_stats(item_stack)


func _get_stats_bbcode(displayed_stats : Dictionary, hex_bonus : String, hex_neutral : String, hex_malus : String) -> String:
	var value := 0.0
	var text : Array[String] = []
	for k in displayed_stats:
		text.append(get_stat_label(k, displayed_stats[k], true, hex_bonus, hex_malus, hex_neutral))

	return "\n".join(text)


func _show_equip_stats(item_stack : ItemStack):
	var stats : Dictionary = item_stack.extra_properties[&"stats"]
	var hex_bonus := tooltip.color_bonus.to_html(false)
	var hex_malus := tooltip.color_malus.to_html(false)
	var hex_neutral := tooltip.color_neutral.to_html(false)

	var displayed_stats := {}
	for k in stats:
		displayed_stats[k] = stats[k]

	if !Input.is_action_pressed(tooltip.compare_input):
		for k in displayed_stats:
			displayed_stats[k] = [displayed_stats[k]]

		add_bbcode(_get_stats_bbcode(displayed_stats, hex_bonus, hex_neutral, hex_malus))
		return

	var compared := _get_compared_item_stats(item_stack)
	if compared.size() == 0:
		for k in displayed_stats:
			displayed_stats[k] = [displayed_stats[k]]

		add_bbcode(_get_stats_bbcode(displayed_stats, hex_bonus, hex_neutral, hex_malus))
		return
		
	for k in displayed_stats:
		var arr := []
		arr.resize(compared.size())
		arr.fill(displayed_stats[k])
		displayed_stats[k] = arr

	for i in compared.size():
		for k in compared[i]:
			if !displayed_stats.has(k):
				var arr := []
				arr.resize(compared.size())
				arr.fill(0.0)
				displayed_stats[k] = arr

			displayed_stats[k][i] -= compared[i].get(k, 0.0)

	add_bbcode(_get_stats_bbcode(displayed_stats, hex_bonus, hex_neutral, hex_malus))


func _get_compared_item_stats(to_item : ItemStack) -> Array:
	if tooltip.compare_to_inventory.is_empty():
		return []

	var inv = tooltip.get_node(tooltip.compare_to_inventory).inventory._cells
	var result := []
	var to_flags := to_item.item_type.slot_flags
	for x in inv:
		if x == null: continue
		if x.item_type.slot_flags & to_flags & ItemType.EQUIPMENT_FLAGS != 0:
			result.append(x.extra_properties["stats"])

	return result
