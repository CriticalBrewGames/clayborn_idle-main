@tool
@icon("res://addons/wyvernbox/icons/grid_inventory.png")
class_name GridInventory
extends Inventory

## A type of [Inventory] that allows items to span multiple cells in a rectangle shape.

## Inventory's vertical cell count.
@export var height := 1:
	set(v):
		if v < 1: v = 1
		height = v
		_update_size()
		emit_changed()

## If true, all items are treated as 1x1 regardless of their actual size
@export var miniature_mode := false

## Returns the effective width for an item (1 if miniature mode, actual width otherwise)
func get_effective_width(item_stack : ItemStack) -> int:
	if miniature_mode:
		return 1
	else:
		return item_stack.item_type.in_inventory_width

## Returns the effective height for an item (1 if miniature mode, actual height otherwise)
func get_effective_height(item_stack : ItemStack) -> int:
	if miniature_mode:
		return 1
	else:
		return item_stack.item_type.in_inventory_height

## Returns [code]true[/code] if cells under the [code]item[/code] are free.
func can_place_item(item : ItemStack, position : Vector2) -> bool:
	return matches_entry_filter(item, position) && _is_rect_free(
		position.x,
		position.y,
		get_effective_width(item),
		get_effective_height(item)
	)

## Returns the top-left of the first position the [code]item_stack[/code] can fit into.
func get_free_position(item_stack : ItemStack) -> Vector2:
	var entry_filter_positional := entry_filter != null && entry_filter.position_dependent
	if !entry_filter_positional && !matches_entry_filter(item_stack):
		return Vector2(-1, -1)

	var item_stack_position := item_stack.position_in_inventory
	var item_stack_inventory := item_stack.inventory
	item_stack.inventory = self

	var item_width = get_effective_width(item_stack)
	var item_height = get_effective_height(item_stack)
	
	if item_height >= item_width:
		for j in height - item_height + 1:
			for i in width - item_width + 1:
				if entry_filter_positional:
					item_stack.position_in_inventory = Vector2(i, j)
					if !entry_filter.matches(item_stack):
						continue

				if _is_rect_free(i, j, item_width, item_height):
					item_stack.position_in_inventory = item_stack_position
					item_stack.inventory = item_stack_inventory
					return Vector2(i, j)

	else:
		for i in width - item_width + 1:
			for j in height - item_height + 1:
				if entry_filter_positional:
					item_stack.position_in_inventory = Vector2(i, j)
					if !entry_filter.matches(item_stack):
						continue

				if _is_rect_free(i, j, item_width, item_height):
					item_stack.position_in_inventory = item_stack_position
					item_stack.inventory = item_stack_inventory
					return Vector2(i, j)

	item_stack.position_in_inventory = item_stack_position
	item_stack.inventory = item_stack_inventory
	return Vector2(-1, -1)

## Returns [code]false[/code] if cell out of bounds.
func has_cell(x : int, y : int) -> bool:
	if x < 0 || y < 0: return false
	if x >= width || y >= height: return false
	return true


func _update_size():
	_cells.resize(width)
	for i in width:
		_cells[i] = []
		_cells[i].resize(height)

	for x in items:
		_fill_stack_cells(x)


func _is_rect_free(x : int, y : int, r_width : int, r_height : int) -> bool:
	if !has_cell(x, y) || !has_cell(x + r_width - 1, y + r_height - 1):
		return false

	for i in r_width:
		for j in r_height:
			if _cells[x + i][y + j] != null:
				return false

	return true


func _fill_stack_cells(item_stack : ItemStack):
	var item_width = get_effective_width(item_stack)
	var item_height = get_effective_height(item_stack)
	
	for i in item_width:
		for j in item_height:
			_cells[i + item_stack.position_in_inventory.x][j + item_stack.position_in_inventory.y] = item_stack
			
	item_stack.inventory = self


func _clear_stack_cells(item_stack : ItemStack):
	var item_width = get_effective_width(item_stack)
	var item_height = get_effective_height(item_stack)
	
	for i in range(item_stack.position_in_inventory.x, item_stack.position_in_inventory.x + item_width):
		for j in range(item_stack.position_in_inventory.y, item_stack.position_in_inventory.y + item_height):
			_cells[i][j] = null

	item_stack.inventory = null

## Tries to place [code]item_stack[/code] into cell [code]pos[/code].
## Returns the stack that appeared in hand after, which is [code]null[/code] if rect was empty or the [code]item_stack[/code] if it could not be placed.
func try_place_stackv(item_stack : ItemStack, pos : Vector2) -> ItemStack:
	if !has_cell(pos.x, pos.y): return item_stack
	
	var item_width = get_effective_width(item_stack)
	var item_height = get_effective_height(item_stack)
	
	if !has_cell(
		pos.x + item_width - 1,
		pos.y + item_height - 1,
	):
		return item_stack
	
	var found_stack : ItemStack = null
	for i in range(pos.x, pos.x + item_width):
		for j in range(pos.y, pos.y + item_height):
			var found_now := get_item_at_position(i, j)
			if found_now == item_stack: continue
			if found_now != found_stack:
				if found_stack == null:
					found_stack = found_now
				elif found_now != null:
					return item_stack
	
	return _place_stackv(item_stack, found_stack, pos)

## Returns the [ItemStack] in cell [code](x, y)[/code]; returns [code]null[/code] if cell empty or out of bounds.
func get_item_at_position(x : int, y : int = 0) -> ItemStack:
	if !has_cell(x, y): return null
	return _cells[x][y]

## Returns position vectors of all free cells in the inventory.
func get_all_free_positions(for_size_x : int = 1, for_size_y : int = 1) -> Array:
	var free_cells := {}
	for i in width - for_size_x + 1:
		for j in height - for_size_y + 1:
			free_cells[Vector2(i, j)] = true

	for i in width:
		for j in height:
			if get_item_at_position(i, j) != null:
				for item_i in for_size_x:
					for item_j in for_size_y:
						free_cells.erase(Vector2(i - item_i, j - item_j))
	
	return free_cells.keys()
