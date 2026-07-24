@tool
@icon("res://addons/wyvernbox/icons/restricted_inventory.png")
class_name RestrictedInventory
extends Inventory

## A type of [Inventory] only allowing a specific [member ItemType.slot_flags] flag in each slot. Intended primarily for character equipment
##
## This inventory can allow [kbd]Shift+Click[/kbd] quick-transfers even if no items can fit, cycling through possible slots to place.

## If set and inventory full, quick-transferring into here will shift all items by one cell. [br]
## [b]Warning:[/b] might ignore [member entry_filter].
@export var allow_rotation := true

## Each cell's [member ItemType.slot_flags]. Items that don't match won't fit in.
@export var restricted_to_types : Array[ItemType.SlotFlags] = []:
	set(v):
		restricted_to_types = v
		if !_restricted_to_types_changing:
			_restricted_to_types_changing = true
			width = v.size()
			_restricted_to_types_changing = false

		emit_changed()

var _restricted_to_types_changing := false

## Returns the first cell the [code]item_stack[/code] can be placed without stacking.
## Returns [code](-1, -1)[/code] if no empty cells in inventory, or the item type doesn't fit due to flags.
func get_free_position(item_stack : ItemStack) -> Vector2:
	var flags := item_stack.item_type.slot_flags
	for i in _cells.size():
		if _cells[i] == null && flags & restricted_to_types[i] != 0 && matches_entry_filter(item_stack):
			return Vector2(i, 0)

	return Vector2(-1, -1)


func _shift_contents(to_fit_item : ItemStack) -> ItemStack:
	# Collect all viable slots (slots that match the new item's type)
	var viable_slots : Array[int] = []
	for i in range(restricted_to_types.size() - 1, -1, -1):
		if restricted_to_types[i] & to_fit_item.item_type.slot_flags != 0:
			viable_slots.append(i)
	
	if viable_slots.is_empty():
		return to_fit_item  # No viable slots at all
	
	# Find the best slot to place the new item
	# Strategy: Find a slot where the current item can be displaced
	# Either returned to player or moved to another compatible slot
	
	var best_slot := -1
	var item_to_return : ItemStack = null
	
	# First pass: look for a slot where we can do a simple swap
	# (the item there will be returned to the player)
	for slot_idx in viable_slots:
		var item_at_slot : ItemStack = _cells[slot_idx]
		if item_at_slot == null:
			# Empty slot - use it directly
			best_slot = slot_idx
			break
		else:
			# This slot has an item - we'll swap it out
			if best_slot == -1:
				best_slot = slot_idx
				item_to_return = item_at_slot
	
	if best_slot == -1:
		return to_fit_item  # No valid slot found
	
	# Second pass: try to find a better arrangement where we can shift items
	# Only if there are multiple viable slots and the item to return can go elsewhere
	if item_to_return != null and viable_slots.size() > 1:
		# Check if the item we're about to return could go to another viable slot
		for other_slot in viable_slots:
			if other_slot == best_slot:
				continue
			# Check if the item_to_return can go to other_slot
			if item_to_return.item_type.slot_flags & restricted_to_types[other_slot] != 0:
				var item_at_other : ItemStack = _cells[other_slot]
				if item_at_other != null:
					# Check if the item at other_slot can go to best_slot
					if item_at_other.item_type.slot_flags & restricted_to_types[best_slot] != 0:
						# We can do a rotation: 
						# item_at_other -> best_slot, new_item -> other_slot, item_to_return is returned
						# Remove both equipment items first
						remove_item(item_to_return)
						remove_item(item_at_other)
						
						# Remove new item from its source inventory if needed
						if to_fit_item.inventory != null and to_fit_item.inventory != self:
							to_fit_item.inventory.remove_item(to_fit_item)
						
						# Place item_at_other at best_slot
						item_at_other.position_in_inventory = Vector2(best_slot, 0)
						_fill_stack_cells(item_at_other)
						_add_to_items_array(item_at_other)
						
						# Place new item at other_slot
						to_fit_item.position_in_inventory = Vector2(other_slot, 0)
						_fill_stack_cells(to_fit_item)
						_add_to_items_array(to_fit_item)
						
						return item_to_return
	
	# Simple swap: remove the item at best_slot and place the new item there
	if item_to_return != null:
		remove_item(item_to_return)
	
	# Remove new item from its source inventory if needed
	if to_fit_item.inventory != null and to_fit_item.inventory != self:
		to_fit_item.inventory.remove_item(to_fit_item)
	
	to_fit_item.position_in_inventory = Vector2(best_slot, 0)
	_fill_stack_cells(to_fit_item)
	_add_to_items_array(to_fit_item)
	
	return item_to_return


func _has_fitting_slot(flags : int) -> bool:
	for x in restricted_to_types:
		if x & flags != 0:
			return true

	return false

## Tries to insert items here after a [kbd]Shift+Click[/code] on a stack elsewhere.
## If [member allow_rotation] is set, this will shift the items by 1 cell if the inventory is full.
## Returns the stack that appears where the clicked stack was, which is [code]null[/code] on success and the same stack on fail.
func try_quick_transfer(item_stack : ItemStack) -> ItemStack:
	var init_count := item_stack.count
	var count_transferred := try_add_item(item_stack)
	item_stack.count -= count_transferred
	if count_transferred < init_count:
		if allow_rotation && _has_fitting_slot(item_stack.item_type.slot_flags):
			return _shift_contents(item_stack)

		return item_stack

	if item_stack.count > 0:
		return item_stack

	else: return null

## Tries to place [code]item_stack[/code] into a cell with position [code]pos[/code].
## Returns the stack that appeared in hand after, which is [code]null[/code] if slot was empty or the [code]item_stack[/code] if it could not be placed.
func try_place_stackv(item_stack : ItemStack, pos : Vector2) -> ItemStack:
	if !has_cell(pos.x, pos.y): return item_stack
	if restricted_to_types[pos.x] & item_stack.item_type.slot_flags == 0:
		return item_stack

	var found_stack := get_item_at_position(pos.x, pos.y)
	return _place_stackv(item_stack, found_stack, pos)
