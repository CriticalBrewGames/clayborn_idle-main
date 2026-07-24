extends Node
class_name DropCalculator

static func drop_item(drop_table: Array[DropData]) -> Array[ItemStack]:
	if drop_table.is_empty():
		return []

	var drops: Array[ItemStack] = []

	for entry: DropData in drop_table:
		if entry.weight == -1:
			var quantity = randi_range(entry.min_quantity, entry.max_quantity)
			drops.append(ItemStack.new(entry.item, quantity))

	var weighted_items: Array = []
	var total_weight: float = 0.0
	for entry: DropData in drop_table:
		if entry.weight > 0:
			weighted_items.append(entry)
			total_weight += entry.weight

	var no_drop_weight := 1.0
	total_weight += no_drop_weight

	if total_weight > 0:
		var roll = randf() * total_weight
		var accum: float = 0.0

		for entry: DropData in weighted_items:
			accum += entry.weight
			if roll <= accum:
				var quantity = randi_range(entry.min_quantity, entry.max_quantity)
				drops.append(ItemStack.new(entry.item, quantity))
				break
	
	return drops
