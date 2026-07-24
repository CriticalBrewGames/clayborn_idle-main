## Shared helpers for injecting Wyvernbox InventoryView scenes into UI inventory hosts.
class_name WyvernboxInventoryMounter
extends RefCounted

const GRID_INV := preload("res://addons/wyvernbox_prefabs/inventories/grid_inventory.tscn")
const ITEM_STACK := preload("res://addons/wyvernbox_prefabs/item_stack_view.tscn")


## Find a named host Control under [param root] (recursive).
static func find_host(root: Node, host_name: String) -> Control:
	if root == null or host_name.is_empty():
		return null
	return root.find_child(host_name, true, false) as Control


## Mount [param view] into [param host], preferring the UI template [code]mount_inventory[/code] API.
static func mount_into_host(host: Control, view: Control) -> void:
	if host == null or view == null:
		return
	if host.has_method("mount_inventory"):
		host.mount_inventory(view)
		return
	# Fallback for plain Panel hosts without the shared template script.
	for child in host.get_children():
		if child is Label and child.name == "Placeholder":
			(child as Label).visible = false
	if view.get_parent() != host:
		if view.get_parent():
			view.get_parent().remove_child(view)
		host.add_child(view)
	view.set_anchors_preset(Control.PRESET_FULL_RECT)
	view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	view.visible = true


## Instantiate a grid InventoryView with the given name and dimensions.
static func create_grid_view(view_name: String, width: int, height: int) -> InventoryView:
	var view := GRID_INV.instantiate() as InventoryView
	view.name = view_name
	if view.inventory == null:
		var grid := GridInventory.new()
		grid.width = width
		grid.height = height
		view.inventory = grid
	elif view.inventory is GridInventory:
		(view.inventory as GridInventory).width = width
		(view.inventory as GridInventory).height = height
	if view.item_scene == null:
		view.item_scene = ITEM_STACK
	return view


## Create a 1×1 InventoryView suitable for crafting slot hosts.
static func create_slot_view(view_name: String) -> InventoryView:
	var view := InventoryView.new()
	view.name = view_name
	var grid := GridInventory.new()
	grid.width = 1
	grid.height = 1
	view.inventory = grid
	view.item_scene = ITEM_STACK
	return view


## Resolve host by name under [param root], create a grid view, and mount it.
static func mount_named_grid(
	root: Node,
	host_name: String,
	view_name: String,
	width: int,
	height: int,
	fallback_parent: Node = null
) -> InventoryView:
	var view := create_grid_view(view_name, width, height)
	var host := find_host(root, host_name)
	if host:
		mount_into_host(host, view)
	elif fallback_parent:
		fallback_parent.add_child(view)
	elif root:
		root.add_child(view)
	return view
