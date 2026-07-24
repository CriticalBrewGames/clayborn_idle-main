extends Node
class_name ResourceConverter

signal empty_inventory

## Legacy inventory view (for backwards compatibility)
@export var inventory_view: InventoryView

## New miniature container for compact item display
@export var miniature_container: ItemMiniatureContainer


static func convert_resource_describer_to_item_stack(items_to_add: Array[ResourceDescriber]) -> Array[ItemStack]:
	var _item_stacks: Array[ItemStack] = []
	
	if items_to_add.size() <= 0:
		return []
	
	for i in items_to_add:
		var item_stack = ItemStack.new(i.proto_id, i.quantity)
		_item_stacks.append(item_stack)
	return _item_stacks


## Populates either the miniature container (if set) or the legacy inventory view.
func populate_inventory(items_to_add: Array[ItemStack], chances: Array = []) -> void:
	# Use miniature container if available
	if miniature_container != null:
		populate_miniature_container(items_to_add, chances)
		return
	
	# Legacy inventory view population
	if inventory_view == null:
		return
	
	if items_to_add.size() <= 0:
		inventory_view.visible = false
		emit_signal("empty_inventory")
		return
	
	inventory_view.visible = true
	
	var inventory = GridInventory.new()
	inventory.width = items_to_add.size()
	inventory.height = 1
	
	inventory_view.inventory = inventory
	var instantiator: ItemInstantiator = ItemInstantiator.new()
	
	for i in items_to_add:
		inventory.try_add_item(i)


## Populates the miniature container with items.
func populate_miniature_container(items_to_add: Array[ItemStack], chances: Array = []) -> void:
	if miniature_container == null:
		return
	
	if items_to_add.size() <= 0:
		miniature_container.visible = false
		emit_signal("empty_inventory")
		return
	
	miniature_container.populate_from_stacks(items_to_add, chances)


## Populates directly from ResourceDescriber array (for miniature container only).
## If chances array is empty, extracts chance_to_drop from each ResourceDescriber.
func populate_from_describers(items: Array[ResourceDescriber], chances: Array = []) -> void:
	# Extract chances from ResourceDescriber if not provided
	var actual_chances = chances
	if actual_chances.size() == 0:
		actual_chances = extract_chances_from_describers(items)
	
	if miniature_container != null:
		if items.size() <= 0:
			miniature_container.visible = false
			emit_signal("empty_inventory")
			return
		miniature_container.populate_from_describers(items, actual_chances)
	else:
		# Fall back to legacy method
		var stacks = convert_resource_describer_to_item_stack(items)
		populate_inventory(stacks, actual_chances)


## Extracts chance_to_drop values from ResourceDescriber array and converts to 0.0-1.0 range.
static func extract_chances_from_describers(items: Array[ResourceDescriber]) -> Array:
	var chances: Array = []
	for item in items:
		# Convert from 0-100 int to 0.0-1.0 float
		chances.append(item.chance_to_drop / 100.0)
	return chances
