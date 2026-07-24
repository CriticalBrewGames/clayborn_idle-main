extends Control

signal eat(heal_amount: int)
signal apply_effect(effect_id: String)

@export var attached_to: InventoryView
@export var right_click_menu: Node
@export var equipment_inventory: InventoryView

var selected_item_stack: ItemStackView
var is_menu_open = false

func _ready() -> void:
	attached_to.item_stack_selected.connect(_on_item_selected)
	attached_to.item_stack_deselected.connect(_on_item_deselected)
	
	# Connect to the item input signal instead of using global _input
	attached_to.item_stack_gui_input.connect(_on_item_stack_gui_input)


func _on_item_stack_gui_input(event: InputEvent, item_view: ItemStackView):
	# Handle right-click on the specific item that was clicked
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
		# Set the selected item to the one that was actually clicked
		selected_item_stack = item_view
		is_menu_open = true
		
		# Pass the item's slot flags to determine menu type
		right_click_menu.show_menu(item_view.stack)


func _on_menu_closed():
	is_menu_open = false


func _on_item_drop():
	if not selected_item_stack:
		print("ERROR: No item selected for dropping")
		return
	
	var item_stack = selected_item_stack.stack
	if not item_stack:
		print("ERROR: Item stack is null")
		selected_item_stack = null
		return
	
	print("Dropping item: ", item_stack.item_type.name, " x", item_stack.count)
	
	# Remove the item from inventory
	attached_to.inventory.remove_item(item_stack)
	
	# Clear selection and close menu
	selected_item_stack = null
	right_click_menu.hide()


func _on_item_use(use_case: String):
	if not selected_item_stack:
		print("ERROR: No item selected for using")
		return
	
	var item_stack = selected_item_stack.stack
	print("Using item: ", item_stack.item_type.name)
	
	match use_case:
		"equip":
				attached_to._quick_transfer_anywhere(selected_item_stack)
		"eat":
			var heal_amount = item_stack.item_type.default_properties.get("heal_amount", 0)
			var potion_buff = item_stack.item_type.default_properties.get("effect", "")
			emit_signal("eat", heal_amount)
			if potion_buff:
				emit_signal("apply_effect", potion_buff)
			item_stack.set_count_and_update(item_stack.count - 1)
		"drink":
			var potion_buff = item_stack.item_type.default_properties.get("effect", "")
			emit_signal("apply_effect", potion_buff)
			item_stack.set_count_and_update(item_stack.count - 1)
	# Add your item usage logic here
	
	selected_item_stack = null
	right_click_menu.hide()


func _on_item_selected(item_view: ItemStackView):
	print("Item selected: ", item_view.stack.item_type.name)


func _on_item_deselected(_item_view: ItemStackView = null):
	if not is_menu_open:
		selected_item_stack = null
