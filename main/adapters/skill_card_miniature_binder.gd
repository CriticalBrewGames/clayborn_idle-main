class_name SkillCardMiniatureBinder
extends RefCounted

## Populates skill card item hosts with [ItemMiniatureView] previews (legacy card look).

const ITEM_MINIATURE_SCENE: PackedScene = preload("res://main/widgets/item_miniature/item_miniature_view.tscn")
const CELL_SIZE := Vector2(32, 32)


static func clear(host: HBoxContainer) -> void:
	if host == null:
		return
	for child in host.get_children():
		child.queue_free()
	host.visible = false


static func populate_from_describers(
		host: HBoxContainer,
		items: Array[ResourceDescriber],
		chances: Array = [],
) -> void:
	if host == null:
		return
	clear(host)
	if items.is_empty():
		return

	var actual_chances := chances
	if actual_chances.is_empty():
		actual_chances = ResourceConverter.extract_chances_from_describers(items)

	host.visible = true
	for i in items.size():
		var describer: ResourceDescriber = items[i]
		var miniature_view: ItemMiniatureView = ITEM_MINIATURE_SCENE.instantiate()
		host.add_child(miniature_view)
		miniature_view.custom_minimum_size = CELL_SIZE
		miniature_view.size = CELL_SIZE
		var item_chance := 1.0
		if i < actual_chances.size():
			item_chance = float(actual_chances[i])
		miniature_view.set_item(describer.proto_id, describer.quantity, item_chance)
