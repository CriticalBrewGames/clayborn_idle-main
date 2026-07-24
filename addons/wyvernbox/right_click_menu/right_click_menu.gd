extends Control


signal menu_closed
signal drop_item
signal use_item(action_type: String)

@onready var continer_node = $MenuOptions
@onready var base_info = $MenuOptions/BaseInfos
@onready var item_infos = $MenuOptions/BaseInfos/Label

var menu_to_show: Node = null

# Use a dictionary to map slot flags to menu nodes
var menu_map = {}

func _ready():
	# Populate the dictionary with the correct mapping
	menu_map[ItemType.SlotFlags.EQUIPMENT] = $MenuOptions/Equipment
	menu_map[ItemType.SlotFlags.POTION] = $MenuOptions/Potion
	menu_map[ItemType.SlotFlags.QUEST] = $MenuOptions/Quest
	menu_map[ItemType.SlotFlags.FUEL] = $MenuOptions/Food
	# Add other mappings as needed

func show_menu(item_stack: ItemStack):
	# Hide all menus first to ensure a clean state
	for node in continer_node.get_children():
		node.hide()
	
	# Always show the base info panel
	base_info.show()
	
	# Update item info text
	item_infos.text = "%s - %d" % [tr(item_stack.item_type.name), item_stack.count]

	# Set the menu's position
	global_position = get_global_mouse_position()

	# Determine which menu to show based on the item flags.
	var slot_flags = item_stack.item_type.slot_flags
	menu_to_show = null

	# Find the correct menu from the map.
	for flag in menu_map.keys():
		if slot_flags & flag:
			menu_to_show = menu_map[flag]
			break

	# If no specific menu is found, default to a generic one
	if not menu_to_show:
		menu_to_show = $MenuOptions/Generic

	# Finally, show the parent and the selected menu.
	show()
	if menu_to_show:
		menu_to_show.show()

# This function manually calculates the combined bounding box of all visible children
func get_combined_rect():
	var combined_rect = Rect2()
	var is_first_child = true
	
	for child in continer_node.get_children():
		if child is Control and child.visible:
			var child_global_rect = child.get_global_rect()
			if is_first_child:
				combined_rect = child_global_rect
				is_first_child = false
			else:
				combined_rect = combined_rect.merge(child_global_rect)
	return combined_rect


func _on_button_pressed_action(action_type: String):
	emit_signal("use_item", action_type)
	_on_button_pressed_cancel()


func _on_button_pressed_drop():
	emit_signal("drop_item")
	_on_button_pressed_cancel()


func _on_button_pressed_cancel():
	# Hide the main UI node
	hide()
	# Hide the menu being shown
	if menu_to_show:
		menu_to_show.hide()
	# Ensure the base info panel is also hidden
	base_info.hide()
	
	menu_to_show = null
	emit_signal("menu_closed")


func _input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
		# Defer the check to ensure the UI is fully rendered
		await get_tree().process_frame
		
		# Manually calculate the combined rect and use it for the check
		var combined_rect = get_combined_rect()
		if not combined_rect.has_point(get_global_mouse_position()):
			_on_button_pressed_cancel()
