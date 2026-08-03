## Main-side helper: inject Wyvernbox InventoryViews into UI hosts.
## Prefer WyvenboxTemplate sockets ([method find_template] / [method inject_by_name]).
## Falls back to mounting into any Control for crafting item_slot hosts.
class_name InventoryInjector
extends RefCounted

const GRID_INV := preload("res://addons/wyvernbox_prefabs/inventories/grid_inventory.tscn")
const EQUIP_INV := preload("res://addons/wyvernbox_prefabs/inventories/equipment_inventory.tscn")
const ITEM_SCENE := preload("res://addons/wyvernbox_prefabs/item_stack_view.tscn")


## Depth-first search for a WyvenboxTemplate (has inject_inventory) matching template_name.
## Empty template_name returns the first injectable host under root.
static func find_template(root: Node, template_name: String = "") -> Node:
	if root == null:
		return null
	if _is_injectable_host(root):
		if template_name.is_empty() or str(root.get("template_name")) == template_name:
			return root
	for child in root.get_children():
		var found := find_template(child, template_name)
		if found:
			return found
	return null


## All injectable hosts under root (WyvenboxTemplate or anything with inject_inventory).
static func find_templates(root: Node) -> Array[Node]:
	var result: Array[Node] = []
	_collect_templates(root, result)
	return result


static func _collect_templates(node: Node, into: Array[Node]) -> void:
	if node == null:
		return
	if _is_injectable_host(node):
		into.append(node)
	for child in node.get_children():
		_collect_templates(child, into)


## True when node supports WyvenboxTemplate inject_* APIs.
static func is_injectable_host(node: Node) -> bool:
	return node != null and (
		node.has_method("inject_inventory")
		or node.has_method("inject_inventory_view")
	)


static func _is_injectable_host(node: Node) -> bool:
	return is_injectable_host(node)


## Inject a PackedScene into a host. Uses template.inject_inventory when available.
static func inject_scene(
	host: Node,
	inventory_scene: PackedScene,
	view_name: String = "",
) -> InventoryView:
	if host == null or inventory_scene == null:
		push_warning("InventoryInjector.inject_scene: host or scene missing")
		return null

	var view: InventoryView = null
	if host.has_method("inject_inventory"):
		view = host.inject_inventory(inventory_scene) as InventoryView
	else:
		var instance = inventory_scene.instantiate()
		view = _extract_view(instance)
		if view == null:
			push_error("InventoryInjector: scene has no InventoryView: %s" % inventory_scene.resource_path)
			instance.queue_free()
			return null
		_mount_into_control(host as Control, instance if instance != view else view)

	if view and not view_name.is_empty():
		view.name = view_name
	_ensure_item_scene(view)
	return view


## Create/inject a grid InventoryView. Size prefers explicit width/height, then
## host.inventory_size, then 10x10.
static func inject_grid(
	host: Node,
	width: int = -1,
	height: int = -1,
	view_name: String = "",
) -> InventoryView:
	if host == null:
		push_warning("InventoryInjector.inject_grid: host missing")
		return null

	var size := _resolve_size(host, width, height)
	var view := inject_scene(host, GRID_INV, view_name)
	if view == null:
		return null
	if view.inventory == null:
		var grid := GridInventory.new()
		grid.width = size.x
		grid.height = size.y
		view.inventory = grid
	elif "width" in view.inventory:
		view.inventory.width = size.x
		view.inventory.height = size.y
	_ensure_item_scene(view)
	return view


## Inject the equipment inventory prefab (CELL-style slots).
static func inject_equipment(host: Node, view_name: String = "Equipments") -> InventoryView:
	return inject_scene(host, EQUIP_INV, view_name)


## Re-host an existing InventoryView into a template or Control.
static func inject_view(host: Node, view: InventoryView) -> InventoryView:
	if host == null or view == null:
		return null
	if host.has_method("inject_inventory_view"):
		return host.inject_inventory_view(view) as InventoryView
	_mount_into_control(host as Control, view)
	return view


## Find host by template_name under root and inject a grid (or provided scene).
static func inject_by_name(
	root: Node,
	template_name: String,
	inventory_scene: PackedScene = null,
	view_name: String = "",
	width: int = -1,
	height: int = -1,
) -> InventoryView:
	var host := find_template(root, template_name)
	if host == null:
		push_warning("InventoryInjector: no host for template_name='%s'" % template_name)
		return null
	if inventory_scene:
		return inject_scene(host, inventory_scene, view_name)
	return inject_grid(host, width, height, view_name if not view_name.is_empty() else template_name)


## Mount a fresh 1x1 (or WxH) grid into any Control — used by crafting item_slot hosts.
static func inject_slot(
	host: Control,
	view_name: String = "",
	width: int = 1,
	height: int = 1,
) -> InventoryView:
	if host == null:
		return null
	if _is_injectable_host(host):
		return inject_grid(host, width, height, view_name)

	var view := InventoryView.new()
	if not view_name.is_empty():
		view.name = view_name
	var grid := GridInventory.new()
	grid.width = maxi(width, 1)
	grid.height = maxi(height, 1)
	view.inventory = grid
	_ensure_item_scene(view)
	_mount_into_control(host, view)
	return view


static func _resolve_size(host: Node, width: int, height: int) -> Vector2i:
	if width > 0 and height > 0:
		return Vector2i(width, height)
	if host and "inventory_size" in host:
		var s: Vector2i = host.inventory_size
		if s.x > 0 and s.y > 0:
			return s
	if host and "inventory_type" in host and int(host.inventory_type) == 1:
		# WyvenboxTemplate.PlaceholderType.CELL
		return Vector2i(1, 1)
	return Vector2i(10, 10)


static func _extract_view(root: Node) -> InventoryView:
	if root == null:
		return null
	if root is InventoryView:
		return root as InventoryView
	if root.get_child_count() > 0 and root.get_child(0) is InventoryView:
		return root.get_child(0) as InventoryView
	return null


static func _ensure_item_scene(view: InventoryView) -> void:
	if view == null:
		return
	if view.item_scene == null:
		view.item_scene = ITEM_SCENE


static func _mount_into_control(host: Control, node: Node) -> void:
	if host == null or node == null:
		return
	for child in host.get_children():
		if child is Label and child.name == "Placeholder":
			child.visible = false
	if node.get_parent() != host:
		if node.get_parent():
			node.get_parent().remove_child(node)
		host.add_child(node)
	if node is Control:
		var c := node as Control
		c.set_anchors_preset(Control.PRESET_FULL_RECT)
		c.offset_left = 0
		c.offset_top = 0
		c.offset_right = 0
		c.offset_bottom = 0
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		c.size_flags_vertical = Control.SIZE_EXPAND_FILL
