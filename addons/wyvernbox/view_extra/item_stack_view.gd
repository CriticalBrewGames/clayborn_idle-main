@icon("res://addons/wyvernbox/icons/item_stack_view.png")
class_name ItemStackView
extends Control

## A view into an [ItemStack] inside an inventory.

## The displayed [ItemStack].
var stack : ItemStack


func _ready():
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	focus_entered.connect(_on_mouse_entered)

## Sets the displayed stack. [br]
## [code]unit_size[/code] is the width of the inventory's cells. [br]
## [code]show_background[/code], if not disabled, will make this [ItemStackView] show the stack's "back_color" extra property as background.
## [code]use_miniature[/code], if true, will use miniature texture and scale instead of default ones.
func update_stack(new_stack : ItemStack, unit_size : Vector2, show_background = true, use_miniature = false):
	if new_stack != null && new_stack.count <= 0:
		new_stack = null

	stack = new_stack
	if new_stack == null:
		return

	# Use miniature texture and scale if enabled
	if use_miniature && new_stack.item_type.miniture_texture != null:
		_display_miniature_texture($"%Texture", new_stack, unit_size)
	else:
		new_stack.display_texture($"%Texture")
	
	# Only set size if not using miniatures (miniatures will be sized in _redraw_item)
	if !use_miniature:
		var item_size := unit_size * new_stack.item_type.get_size_in_inventory()
		size = item_size

	$"%Count".text = str(new_stack.count)
	$"%Count".visible = new_stack.count != 1

	var back := get_node_or_null("%BackColor")
	if back != null:
		back.visible = show_background
		back.self_modulate = new_stack.extra_properties.get(&"back_color", Color.TRANSPARENT)

## Display miniature texture on [code]node[/code] using the item's miniature properties
func _display_miniature_texture(node : Node, item_stack : ItemStack, unit_size : Vector2):
	# Clear existing textures
	for x in node.get_parent().get_children():
		x.texture = null
		x.modulate = Color.WHITE

	# Set miniature texture
	node.texture = item_stack.item_type.miniture_texture
	
	# Scale the texture node to fit the cell size with the miniature scale
	var texture_scale = item_stack.item_type.miniture_texture_scale
	node.scale = (Vector3.ONE if node is Node3D else Vector2.ONE) * texture_scale
	
	# Center the texture within the cell
	if node is Sprite2D:
		node.offset = unit_size * 0.5
	elif node is Control:
		node.pivot_offset = unit_size * 0.5
		node.position = unit_size * 0.5

	# Handle custom texture overrides (same as original display_texture)
	_display_texture_internal(
		node,
		item_stack.extra_properties.get(&"custom_texture", null),
		item_stack.extra_properties.get(&"texture_colors", []),
	)

## Internal method for handling custom texture overrides (copied from ItemStack)
func _display_texture_internal(node : Node, data_or_paths, colors : Array = [], index : int = 0):
	if index < colors.size():
		node.self_modulate = colors[index]

	if data_or_paths is Array:
		var count : int = data_or_paths.size() if data_or_paths is Array else 1
		var icon_parent := node.get_parent()
		var original := node
		for i in data_or_paths.size():
			if icon_parent.get_child_count() > i:
				node = original.duplicate()
				icon_parent.add_child(node)
			else:
				node = icon_parent.get_child(i)

			_display_texture_internal(node, data_or_paths[i], colors, i)
		return

	if data_or_paths is Dictionary:
		var img := Image.new()
		img.data = data_or_paths
		var tex := ImageTexture.create_from_image(img)
		node.texture = tex
		return

	if data_or_paths is String:
		node.texture = load(data_or_paths)
		return

	if data_or_paths is Texture2D:
		node.texture = data_or_paths
		return


## If [code]true[/code], shows the tooltip with this item. Otherwise, hides it.
func tooltip_set_visible(status : bool):
	var tt := InventoryTooltip.get_instance()
	if !is_instance_valid(tt):
		return

	if status:
		tt.display_item(stack, self)
	
	else:
		tt.hide()


func _on_mouse_entered():
	tooltip_set_visible(true)


func _on_mouse_exited():
	tooltip_set_visible(false)
