## Helper class for inventory operations that communicates with the InventoryMediator.
## Validates, consumes, and adds items to a given inventory. Provides a complete workflow for processing
## card completion by checking requirements, consuming resources, and adding results.

@icon("res://assetlib/art/editor_icons/invetory_validator.svg")
extends Node
class_name InventoryCommunicator

@export var target: String


func _space_checks(results: Array[ItemStack]) -> Result:
	for stack in results:
		var space_result := InventoryMediator.check_inventory(target, stack, InventoryMediator.RequestType.CHECK_SPACE)
		if space_result.is_err():
			return space_result
	return Result.ok()


func _requirements_quantity_checks(requirements: Array[ItemStack]) -> Result:
	for req in requirements:
		var quantity_result := InventoryMediator.check_inventory(target, req, InventoryMediator.RequestType.CHECK_QUANTITY)
		if quantity_result.is_err():
			return quantity_result
	return Result.ok()


func _requirements_consume(requirements: Array[ItemStack]) -> Result:
	var req := _requirements_quantity_checks(requirements)
	if req.is_err():
		return req

	for requirement in requirements:
		var remove := InventoryMediator.check_inventory(target, requirement, InventoryMediator.RequestType.REMOVE)
		if remove.is_err():
			return remove
	return Result.ok()


func add_results(results: Array[ItemStack]) -> Result:
	for res in results:
		var add_result := InventoryMediator.check_inventory(target, res, InventoryMediator.RequestType.ADD)
		if add_result.is_err():
			return add_result
	return Result.ok()


func check_inventory_space(items: Array[ResourceDescriber]) -> Result:
	return _space_checks(_item_stack_conversion(items))


## Check then consume the items from the target inventory.
## Good for longer processes like quests
func check_and_consume_resources(requirements: Array[ResourceDescriber], results: Array[ResourceDescriber]) -> Result:
	var inv = InventoryMediator.get_inventory(target)
	if not inv:
		return InventoryMediator.missing_inventory(target)

	var stack_requirements = _item_stack_conversion(requirements)
	var stack_results = _item_stack_conversion(results)

	var have_space := _space_checks(stack_results)
	if have_space.is_err():
		return have_space
	var remove_requirements := _requirements_consume(stack_requirements)
	if remove_requirements.is_err():
		return remove_requirements

	return Result.ok()


## First order check just check if the inventory have the resource, but don't consume it.
## Good for shorter processes like cards.
func check_resources(requirements: Array[ResourceDescriber], results: Array[ResourceDescriber]) -> Result:
	var inv = InventoryMediator.get_inventory(target)
	if not inv:
		return InventoryMediator.missing_inventory(target)

	var stack_requirements = _item_stack_conversion(requirements)
	var stack_results = _item_stack_conversion(results)

	var have_space := _space_checks(stack_results)
	if have_space.is_err():
		return have_space
	var remove_requirements := _requirements_quantity_checks(stack_requirements)
	if remove_requirements.is_err():
		return remove_requirements

	return Result.ok()


func _item_stack_conversion(items: Array[ResourceDescriber]) -> Array[ItemStack]:
	var results: Array[ItemStack] = []
	for i in items:
		var _item_stack = ItemStack.new(i.proto_id, i.quantity)
		results.append(_item_stack)

	return results


## Only check if items exist with given amount (without consuming).
func check_items_exist(requirements: Array[ResourceDescriber]) -> Result:
	var stack_requirements = _item_stack_conversion(requirements)

	for item_stack in stack_requirements:
		var result := InventoryMediator.check_inventory(target, item_stack, InventoryMediator.RequestType.CHECK_QUANTITY)
		if result.is_err():
			return result
	return Result.ok()


## Check if items exist and remove them (atomic operation).
func check_and_remove_items(items_to_remove: Array[ItemStack]) -> Result:
	for item_stack in items_to_remove:
		var check_result := InventoryMediator.check_inventory(target, item_stack, InventoryMediator.RequestType.CHECK_QUANTITY)
		if check_result.is_err():
			return check_result

	for item_stack in items_to_remove:
		var remove_result := InventoryMediator.check_inventory(target, item_stack, InventoryMediator.RequestType.REMOVE)
		if remove_result.is_err():
			return remove_result

	return Result.ok()


## Remove given items and add another type, checking space for new items.
func exchange_items(items_to_remove: Array, items_to_add: Array) -> Result:
	var stack_items_to_remove = items_to_remove
	var stack_items_to_add = items_to_add

	if items_to_remove.size() > 0 and items_to_remove[0] is ResourceDescriber:
		stack_items_to_remove = _item_stack_conversion(items_to_remove)

	if items_to_add.size() > 0 and items_to_add[0] is ResourceDescriber:
		stack_items_to_add = _item_stack_conversion(items_to_add)

	for item_stack in stack_items_to_add:
		var space_result := InventoryMediator.check_inventory(target, item_stack, InventoryMediator.RequestType.CHECK_SPACE)
		if space_result.is_err():
			return space_result

	for item_stack in stack_items_to_remove:
		var check_result := InventoryMediator.check_inventory(target, item_stack, InventoryMediator.RequestType.CHECK_QUANTITY)
		if check_result.is_err():
			return check_result

	for item_stack in stack_items_to_remove:
		var remove_result := InventoryMediator.check_inventory(target, item_stack, InventoryMediator.RequestType.REMOVE)
		if remove_result.is_err():
			return remove_result

	for item_stack in stack_items_to_add:
		var add_result := InventoryMediator.check_inventory(target, item_stack, InventoryMediator.RequestType.ADD)
		if add_result.is_err():
			return add_result

	return Result.ok()
