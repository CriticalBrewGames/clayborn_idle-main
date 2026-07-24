extends Node
class_name InventoryMediator

enum RequestType { ADD, REMOVE, CHECK_SPACE, CHECK_QUANTITY }
enum Result { ACCEPTED, NO_SPACE, NO_RESOURCE, NOT_FOUND, INVALID, INVENTORY_NOT_FOUND }


static func get_inventory(inventory_name: String) -> Inventory:
	var inventory: Inventory
	var inventory_views = InventoryView.get_instances()
	

	for inventory_view in inventory_views:
		if inventory_view.name == inventory_name:
			inventory = inventory_view.inventory
			return inventory

	return null


static func check_inventory(inventory_name: String, item_stack: ItemStack, request_type: RequestType) -> Result:
	var inventory: Inventory = get_inventory(inventory_name)
	
	if not inventory:
		return Result.INVENTORY_NOT_FOUND

	match request_type:
		RequestType.CHECK_SPACE:
			return _check_for_free_space(item_stack, inventory)
		RequestType.CHECK_QUANTITY:
			return _check_quantity(item_stack, inventory)
		RequestType.ADD:
			return _add_item(item_stack, inventory)
		RequestType.REMOVE:
			return _remove_item(item_stack, inventory)
		_:
			return Result.INVALID


static func _check_for_free_space(item_stack: ItemStack, inventory: Inventory) -> Result:
	var free_pos = inventory.get_free_position(item_stack)
	if free_pos == Vector2(-1, -1):
		return Result.NO_SPACE
	return Result.ACCEPTED


static func _check_quantity(item_stack: ItemStack, inventory: Inventory) -> Result:
	if _check_stacks(item_stack, inventory, item_stack.count):
		return Result.ACCEPTED
	return Result.NO_RESOURCE


static func _add_item(item_stack: ItemStack, inventory: Inventory) -> Result:
	# Check if there's space first
	if _check_for_free_space(item_stack, inventory) != Result.ACCEPTED:
		return Result.NO_SPACE

	# Try to add the item
	var items_added = inventory.try_add_item(item_stack)
	if items_added > 0:
		return Result.ACCEPTED
	return Result.NO_SPACE


static func _remove_item(item_stack: ItemStack, inventory: Inventory) -> Result:
	# Check if we have enough items
	if not _check_stacks(item_stack, inventory, item_stack.count):
		return Result.NO_RESOURCE

	# Find and remove the item
	for existing_stack in inventory.items:
		if existing_stack.can_stack_with(item_stack):
			var to_remove = mini(existing_stack.count, item_stack.count)
			inventory.add_items_to_stack(existing_stack, -to_remove)
			return Result.ACCEPTED

	return Result.NOT_FOUND


static func _check_stacks(item_stack: ItemStack, inventory: Inventory, quantity: int = 1) -> bool:
	var item_type = item_stack.item_type
	return inventory.has_items([item_type], {item_type: quantity})
