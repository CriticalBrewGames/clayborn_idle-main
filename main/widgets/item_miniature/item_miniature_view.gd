@icon("res://addons/wyvernbox/icons/item_stack_view.png")
class_name ItemMiniatureView
extends Control

## Compact item view: texture, count, optional chance. Uses Wyvernbox tooltip when available.

var item_type: ItemType

var count: int = 1:
	set(v):
		count = v
		_update_count_display()

var chance: float = 1.0:
	set(v):
		chance = v
		_update_chance_display()

var _internal_stack: ItemStack


func _ready() -> void:
	if not mouse_entered.is_connected(_on_mouse_entered):
		mouse_entered.connect(_on_mouse_entered)
	if not mouse_exited.is_connected(_on_mouse_exited):
		mouse_exited.connect(_on_mouse_exited)


func set_item(new_item_type: ItemType, new_count: int = 1, new_chance: float = 1.0) -> void:
	item_type = new_item_type
	count = new_count
	chance = new_chance
	_internal_stack = ItemStack.new(item_type, count) if item_type else null
	_update_texture_display()
	_update_count_display()
	_update_chance_display()


func set_from_stack(stack: ItemStack, new_chance: float = 1.0) -> void:
	if stack == null:
		return
	item_type = stack.item_type
	count = stack.count
	chance = new_chance
	_internal_stack = stack
	_update_texture_display()
	_update_count_display()
	_update_chance_display()


func _update_texture_display() -> void:
	if item_type == null:
		return
	var texture_node = get_node_or_null("%Texture")
	if texture_node == null:
		return
	if item_type.miniture_texture != null:
		texture_node.texture = item_type.miniture_texture
		texture_node.scale = Vector2.ONE * item_type.miniture_texture_scale
	else:
		texture_node.texture = item_type.texture
		texture_node.scale = Vector2.ONE * item_type.texture_scale
	if texture_node is Sprite2D:
		texture_node.centered = true
	elif texture_node is TextureRect:
		texture_node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED


func _update_count_display() -> void:
	var count_label = get_node_or_null("%Count")
	if count_label == null:
		return
	count_label.text = str(count)
	count_label.visible = count != 1


func _update_chance_display() -> void:
	var chance_label = get_node_or_null("%Chance")
	if chance_label == null:
		return
	if chance >= 1.0:
		chance_label.visible = false
	else:
		chance_label.visible = true
		chance_label.text = "%d%%" % int(chance * 100)


func tooltip_set_visible(status: bool) -> void:
	var tt := InventoryTooltip.get_instance()
	if not is_instance_valid(tt):
		return
	if status and _internal_stack != null:
		tt.display_item(_internal_stack, self, false)
	else:
		tt.hide()


func _on_mouse_entered() -> void:
	tooltip_set_visible(true)


func _on_mouse_exited() -> void:
	tooltip_set_visible(false)
