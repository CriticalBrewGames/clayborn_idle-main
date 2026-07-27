class_name ItemMiniatureContainer
extends HBoxContainer

## Displays multiple ItemMiniatureView instances for crafting card I/O rows.

const ITEM_MINIATURE_SCENE: PackedScene = preload("res://main/widgets/item_miniature/item_miniature_view.tscn")

@export var cell_size: Vector2 = Vector2(32, 32)


func clear() -> void:
	for child in get_children():
		child.queue_free()


func populate_from_stacks(items: Array[ItemStack], chances: Array = []) -> void:
	clear()
	if items.size() <= 0:
		visible = false
		return
	visible = true
	for i in items.size():
		var stack: ItemStack = items[i]
		var miniature_view: ItemMiniatureView = ITEM_MINIATURE_SCENE.instantiate()
		add_child(miniature_view)
		miniature_view.custom_minimum_size = cell_size
		miniature_view.size = cell_size
		var item_chance := 1.0
		if i < chances.size():
			item_chance = float(chances[i])
		miniature_view.set_from_stack(stack, item_chance)


func populate_from_describers(items: Array[ResourceDescriber], chances: Array = []) -> void:
	clear()
	if items.size() <= 0:
		visible = false
		return
	visible = true
	for i in items.size():
		var describer: ResourceDescriber = items[i]
		var miniature_view: ItemMiniatureView = ITEM_MINIATURE_SCENE.instantiate()
		add_child(miniature_view)
		miniature_view.custom_minimum_size = cell_size
		miniature_view.size = cell_size
		var item_chance := 1.0
		if i < chances.size():
			item_chance = float(chances[i])
		miniature_view.set_item(describer.proto_id, describer.quantity, item_chance)


func populate_single(item_type: ItemType, item_count: int = 1, item_chance: float = 1.0) -> void:
	clear()
	if item_type == null:
		visible = false
		return
	visible = true
	var miniature_view: ItemMiniatureView = ITEM_MINIATURE_SCENE.instantiate()
	add_child(miniature_view)
	miniature_view.custom_minimum_size = cell_size
	miniature_view.size = cell_size
	miniature_view.set_item(item_type, item_count, item_chance)
