## Helper class for inventory operations that communicates with the InventorysMediator singleton.
## Validates, consumes, and adds items to a given inventory. Provides a complete workflow for processing 
## card completion by checking requirements, consuming resources, and adding results.

@icon("res://assetlib/art/editor_icons/invetory_validator.svg")
extends Node
class_name InventoryCommunicator

@export var target: String



func _space_checks(results: Array[ItemStack]) -> InventoryMediator.Result: 
	for result in results:
		var space_result = InventoryMediator.check_inventory(target, result, InventoryMediator.RequestType.CHECK_SPACE)
		if space_result != InventoryMediator.Result.ACCEPTED:
			return space_result
	return InventoryMediator.Result.ACCEPTED


func _requirements_quantity_checks(requirements: Array[ItemStack]) -> InventoryMediator.Result: 
	for req in requirements:
		var quntity_result = InventoryMediator.check_inventory(target, req, InventoryMediator.RequestType.CHECK_QUANTITY)
		if quntity_result != InventoryMediator.Result.ACCEPTED:
			print(quntity_result)
			return quntity_result
	return InventoryMediator.Result.ACCEPTED


func _requirements_consume(requirements: Array[ItemStack]) -> InventoryMediator.Result:
	var req = _requirements_quantity_checks(requirements)
	if req != InventoryMediator.Result.ACCEPTED:
		return req
	
	print("Requirements check passed: ", req)
	for requirement in requirements:
		print("Attempting to remove: ", requirement)
		var remove = InventoryMediator.check_inventory(target, requirement, InventoryMediator.RequestType.REMOVE)
		print("Remove result: ", remove)
		if remove != InventoryMediator.Result.ACCEPTED:
			return remove
	return InventoryMediator.Result.ACCEPTED


func add_results(results: Array[ItemStack]) -> InventoryMediator.Result:
	for res in results:
		var add_result = InventoryMediator.check_inventory(target, res, InventoryMediator.RequestType.ADD)
		if add_result != InventoryMediator.Result.ACCEPTED:
			return add_result
	return InventoryMediator.Result.ACCEPTED


func check_inventory_space(items: Array[ResourceDescriber]) -> InventoryMediator.Result:
	return _space_checks(_item_stack_conversion(items))

## Check then consume the items from the target inventory.
## Good for longer processes like quests
func check_and_consume_resources(requirements: Array[ResourceDescriber], results: Array[ResourceDescriber]) -> InventoryMediator.Result:
	var inv = InventoryMediator.get_inventory(target)
	if not inv:
		return InventoryMediator.Result.INVENTORY_NOT_FOUND
	
	var stack_requirements = _item_stack_conversion(requirements)
	var stack_results = _item_stack_conversion(results)
	
	var have_space = _space_checks(stack_results)
	if have_space != InventoryMediator.Result.ACCEPTED:
		print("HAVE NO SPACE")
		return have_space
	var remove_requirements = _requirements_consume(stack_requirements)
	if remove_requirements != InventoryMediator.Result.ACCEPTED:
		return remove_requirements
	
	return InventoryMediator.Result.ACCEPTED

## First order check just check if the inventory have the resource, but don't consume it.
## Good for shorter processes like cards.
func check_resources(requirements: Array[ResourceDescriber], results: Array[ResourceDescriber]) -> InventoryMediator.Result:
	var inv = InventoryMediator.get_inventory(target)
	if not inv:
		return InventoryMediator.Result.INVENTORY_NOT_FOUND
	
	var stack_requirements = _item_stack_conversion(requirements)
	var stack_results = _item_stack_conversion(results)
	
	var have_space = _space_checks(stack_results)
	if have_space != InventoryMediator.Result.ACCEPTED:
		return have_space
	var remove_requirements = _requirements_quantity_checks(stack_requirements)
	if remove_requirements != InventoryMediator.Result.ACCEPTED:
		return remove_requirements
	
	return InventoryMediator.Result.ACCEPTED


func _item_stack_conversion(items: Array[ResourceDescriber]) -> Array[ItemStack]:
	var results: Array[ItemStack] = []
	for i in items:
		var _item_stack = ItemStack.new(i.proto_id, i.quantity)
		results.append(_item_stack)
		
	return results


## NEW CONVENIENCE METHODS

## 1. Only check if items exist with given amount (without consuming)
## Returns ACCEPTED if all required items exist, or the specific error that occurred
func check_items_exist(requirements: Array[ResourceDescriber]) -> InventoryMediator.Result:
	
	var stack_requirements = _item_stack_conversion(requirements)
	
	for item_stack in stack_requirements:
		var result = InventoryMediator.check_inventory(target, item_stack, InventoryMediator.RequestType.CHECK_QUANTITY)
		if result != InventoryMediator.Result.ACCEPTED:
			return result
	return InventoryMediator.Result.ACCEPTED


## 2. Check if items exist and remove them (atomic operation)
## Returns ACCEPTED if all items were successfully removed, or the specific error that occurred
func check_and_remove_items(items_to_remove: Array[ItemStack]) -> InventoryMediator.Result:
	# First check if all items exist
	for item_stack in items_to_remove:
		var check_result = InventoryMediator.check_inventory(target, item_stack, InventoryMediator.RequestType.CHECK_QUANTITY)
		if check_result != InventoryMediator.Result.ACCEPTED:
			return check_result
	
	# If all items exist, remove them
	for item_stack in items_to_remove:
		var remove_result = InventoryMediator.check_inventory(target, item_stack, InventoryMediator.RequestType.REMOVE)
		if remove_result != InventoryMediator.Result.ACCEPTED:
			return remove_result
	
	return InventoryMediator.Result.ACCEPTED


## 3. Remove given items and add another type, checking space for new items
## Returns ACCEPTED if the exchange was successful, or the specific error that occurred
func exchange_items(items_to_remove: Array, items_to_add: Array) -> InventoryMediator.Result:
	var stack_items_to_remove = items_to_remove
	var stack_items_to_add = items_to_add
		
	if items_to_remove.size() > 0 and items_to_remove[0] is ResourceDescriber:
		stack_items_to_remove = _item_stack_conversion(items_to_remove)

	if items_to_add.size() > 0 and items_to_add[0] is ResourceDescriber:
		stack_items_to_add = _item_stack_conversion(items_to_add)
	
	# First check if we have space for the new items
	for item_stack in stack_items_to_add:
		var space_result = InventoryMediator.check_inventory(target, item_stack, InventoryMediator.RequestType.CHECK_SPACE)
		if space_result != InventoryMediator.Result.ACCEPTED:
			return space_result
	
	# Check if we have the items to remove
	for item_stack in stack_items_to_remove:
		var check_result = InventoryMediator.check_inventory(target, item_stack, InventoryMediator.RequestType.CHECK_QUANTITY)
		if check_result != InventoryMediator.Result.ACCEPTED:
			return check_result
	
	# Remove the old items
	for item_stack in stack_items_to_remove:
		var remove_result = InventoryMediator.check_inventory(target, item_stack, InventoryMediator.RequestType.REMOVE)
		if remove_result != InventoryMediator.Result.ACCEPTED:
			return remove_result
	
	# Add the new items
	for item_stack in stack_items_to_add:
		var add_result = InventoryMediator.check_inventory(target, item_stack, InventoryMediator.RequestType.ADD)
		if add_result != InventoryMediator.Result.ACCEPTED:
			return add_result
	
	return InventoryMediator.Result.ACCEPTED
