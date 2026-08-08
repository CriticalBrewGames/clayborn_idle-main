extends Node
class_name InventoryMediator

const DOMAIN: StringName = &"InventoryMediator"

enum RequestType { ADD, REMOVE, CHECK_SPACE, CHECK_QUANTITY }


static func get_inventory(inventory_name: String) -> Inventory:
	var inventory_views = InventoryView.get_instances()

	for inventory_view in inventory_views:
		if inventory_view.name == inventory_name:
			return inventory_view.inventory

	return null


static func missing_inventory(inventory_name: String) -> Result:
	return _fail(
		AppErrorCodes.InventoryMediator.INVENTORY_NOT_FOUND,
		"Inventory '%s' was not found." % inventory_name,
		{"inventory_name": inventory_name},
		AppError.Severity.ERROR
	)


static func check_inventory(inventory_name: String, item_stack: ItemStack, request_type: RequestType) -> Result:
	var inventory: Inventory = get_inventory(inventory_name)

	if not inventory:
		return missing_inventory(inventory_name)

	match request_type:
		RequestType.CHECK_SPACE:
			return _check_for_free_space(item_stack, inventory, inventory_name)
		RequestType.CHECK_QUANTITY:
			return _check_quantity(item_stack, inventory, inventory_name)
		RequestType.ADD:
			return _add_item(item_stack, inventory, inventory_name)
		RequestType.REMOVE:
			return _remove_item(item_stack, inventory, inventory_name)
		_:
			return _fail(
				AppErrorCodes.InventoryMediator.INVALID,
				"Invalid inventory request type.",
				{"inventory_name": inventory_name, "request_type": request_type},
				AppError.Severity.ERROR
			)


static func _check_for_free_space(item_stack: ItemStack, inventory: Inventory, inventory_name: String) -> Result:
	var free_pos = inventory.get_free_position(item_stack)
	if free_pos == Vector2(-1, -1):
		return _fail(
			AppErrorCodes.InventoryMediator.NO_SPACE,
			"No free space in inventory '%s'." % inventory_name,
			{"inventory_name": inventory_name},
			AppError.Severity.WARNING
		)
	return Result.ok()


static func _check_quantity(item_stack: ItemStack, inventory: Inventory, inventory_name: String) -> Result:
	if _check_stacks(item_stack, inventory, item_stack.count):
		return Result.ok()
	return _fail(
		AppErrorCodes.InventoryMediator.NO_RESOURCE,
		"Not enough items in inventory '%s'." % inventory_name,
		{"inventory_name": inventory_name},
		AppError.Severity.WARNING
	)


static func _add_item(item_stack: ItemStack, inventory: Inventory, inventory_name: String) -> Result:
	var space_result := _check_for_free_space(item_stack, inventory, inventory_name)
	if space_result.is_err():
		return space_result

	var items_added = inventory.try_add_item(item_stack)
	if items_added > 0:
		return Result.ok()
	return _fail(
		AppErrorCodes.InventoryMediator.NO_SPACE,
		"Failed to add item to inventory '%s'." % inventory_name,
		{"inventory_name": inventory_name},
		AppError.Severity.WARNING
	)


static func _remove_item(item_stack: ItemStack, inventory: Inventory, inventory_name: String) -> Result:
	if not _check_stacks(item_stack, inventory, item_stack.count):
		return _fail(
			AppErrorCodes.InventoryMediator.NO_RESOURCE,
			"Cannot remove: not enough items in inventory '%s'." % inventory_name,
			{"inventory_name": inventory_name},
			AppError.Severity.WARNING
		)

	for existing_stack in inventory.items:
		if existing_stack.can_stack_with(item_stack):
			var to_remove = mini(existing_stack.count, item_stack.count)
			inventory.add_items_to_stack(existing_stack, -to_remove)
			return Result.ok()

	return _fail(
		AppErrorCodes.InventoryMediator.NOT_FOUND,
		"Matching stack not found in inventory '%s'." % inventory_name,
		{"inventory_name": inventory_name},
		AppError.Severity.WARNING
	)


static func _check_stacks(item_stack: ItemStack, inventory: Inventory, quantity: int = 1) -> bool:
	var item_type = item_stack.item_type
	return inventory.has_items([item_type], {item_type: quantity})


static func _fail(code: int, message: String, context: Dictionary, severity: AppError.Severity) -> Result:
	var err := AppError.new(DOMAIN, code, message, context, severity)
	ErrorBus.publish(err)
	return Result.err(err)
