## Ports archive combinator/discovery ItemStack logic onto UI crafting panels.
extends Node
class_name SmithingSpecialsPresenter

const COMBINATOR_PANEL := preload("res://ui/features/crafting/panels/combinator_panel.tscn")
const DISCOVERY_PANEL := preload("res://ui/features/crafting/panels/discovery_panel.tscn")

signal discover_item(skill_id: String, amount: int)

@export var panels_parent: Node

var combinator_panel: Control
var discovery_panel: Control

var _slot_a: InventoryView
var _slot_b: InventoryView
var _slot_out: InventoryView
var _disc_in: InventoryView
var _disc_out: InventoryView

var _first_gear: ItemStack
var _second_gear: ItemStack
var _item_to_discover: ItemStack


func setup(parent: Node) -> void:
	panels_parent = parent
	_mount_combinator()
	_mount_discovery()


func _mount_combinator() -> void:
	combinator_panel = COMBINATOR_PANEL.instantiate()
	panels_parent.add_child(combinator_panel)
	if combinator_panel.has_signal("combine_pressed"):
		combinator_panel.combine_pressed.connect(_on_combine_pressed)

	_slot_a = _mount_slot(combinator_panel, "input_a", "CombinatorSlotOne")
	_slot_b = _mount_slot(combinator_panel, "input_b", "CombinatorSlotTwo")
	_slot_out = _mount_slot(combinator_panel, "output", "CombinatorResult")

	_slot_a.item_stack_added.connect(func(s): _first_gear = s; _mark(combinator_panel, "input_a", true))
	_slot_a.item_stack_removed.connect(func(_s): _first_gear = null; _mark(combinator_panel, "input_a", false))
	_slot_b.item_stack_added.connect(func(s): _second_gear = s; _mark(combinator_panel, "input_b", true))
	_slot_b.item_stack_removed.connect(func(_s): _second_gear = null; _mark(combinator_panel, "input_b", false))


func _mount_discovery() -> void:
	discovery_panel = DISCOVERY_PANEL.instantiate()
	panels_parent.add_child(discovery_panel)
	if discovery_panel.has_signal("discover_pressed"):
		discovery_panel.discover_pressed.connect(_on_discover_pressed)

	_disc_in = _mount_slot(discovery_panel, "base", "SmithingDiscovery")
	_disc_out = _mount_slot(discovery_panel, "result", "SmithingDiscoveryResult")

	_disc_in.item_stack_added.connect(func(s): _item_to_discover = s; _mark(discovery_panel, "base", true))
	_disc_in.item_stack_removed.connect(func(_s): _item_to_discover = null; _mark(discovery_panel, "base", false))


func _mount_slot(panel: Control, slot_id: String, view_name: String) -> InventoryView:
	var host: Control = null
	if panel.has_method("get_slot_host"):
		host = panel.get_slot_host(slot_id)
	var view := InventoryView.new()
	view.name = view_name
	var grid := GridInventory.new()
	grid.width = 1
	grid.height = 1
	view.inventory = grid
	view.item_scene = load("res://addons/wyvernbox_prefabs/item_stack_view.tscn")
	if host:
		host.add_child(view)
		view.set_anchors_preset(Control.PRESET_FULL_RECT)
	else:
		panel.add_child(view)
	return view


func _mark(panel: Control, slot_id: String, occupied: bool) -> void:
	if panel and panel.has_method("set_slot_occupied"):
		panel.set_slot_occupied(slot_id, occupied)


func _on_combine_pressed() -> void:
	# Port of archive combinator.gd merge rules.
	var first_gear := _first_gear
	var second_gear := _second_gear
	if first_gear == null or second_gear == null:
		if combinator_panel and combinator_panel.has_method("set_status"):
			combinator_panel.set_status("Need two inputs")
		return

	var first_gear_stats: Dictionary = first_gear.extra_properties.get(&"stats", {})
	var second_gear_stats: Dictionary = second_gear.extra_properties.get(&"stats", {})

	var base_item: ItemStack = first_gear
	var reference_item: ItemStack = second_gear
	if second_gear_stats.size() > first_gear_stats.size() \
			or (second_gear_stats.size() == first_gear_stats.size() and randf() < 0.5):
		base_item = second_gear
		reference_item = first_gear

	var base_item_stats: Dictionary = base_item.extra_properties.get(&"stats", {}).duplicate()
	var reference_item_stats: Dictionary = reference_item.extra_properties.get(&"stats", {})
	var original_count: int = base_item_stats.size()

	for stat_name in reference_item_stats:
		base_item_stats["stub_" + str(stat_name)] = reference_item_stats[stat_name]

	while base_item_stats.size() > original_count:
		var keys = base_item_stats.keys()
		for _i in range(25):
			for key in keys:
				if base_item_stats.has(key) and randf() < 0.05:
					base_item_stats.erase(key)
			if base_item_stats.size() <= original_count:
				break

	var final_stats: Dictionary = {}
	for key in base_item_stats:
		var clean_key = str(key).replace("stub_", "")
		var value = base_item_stats[key]
		if final_stats.has(clean_key):
			final_stats[clean_key] += value
		else:
			final_stats[clean_key] = value

	base_item.extra_properties[&"stats"] = final_stats
	_slot_out.inventory.try_add_item(base_item)
	_slot_a.inventory.clear()
	_slot_b.inventory.clear()
	if combinator_panel and combinator_panel.has_method("set_status"):
		combinator_panel.set_status("Combined")


func _on_discover_pressed() -> void:
	# Port of archive discovery.gd roll rules.
	if _item_to_discover == null:
		if discovery_panel and discovery_panel.has_method("set_status"):
			discovery_panel.set_status("Place a base item")
		return

	var solid_stats: Dictionary = {
		"effects": [],
		&"stats": {},
		"breakdown": {},
	}
	solid_stats.set("effects", _item_to_discover.extra_properties.get("effects", []).duplicate())
	solid_stats.set("breakdown", _item_to_discover.extra_properties.get("breakdown", {}).duplicate(true))
	var stats = _item_to_discover.extra_properties.get(&"stats", {})
	for stat in stats.keys():
		if stats[stat] is Vector2:
			var v: Vector2 = stats[stat]
			var x_is_int = int(v.x) == v.x
			var y_is_int = int(v.y) == v.y
			if x_is_int and y_is_int:
				solid_stats[&"stats"].set(stat, randi_range(int(v.x), int(v.y)))
			else:
				solid_stats[&"stats"].set(stat, snappedf(randf_range(v.x, v.y), 0.001))

	var finished = null
	if _item_to_discover.item_type and "finished_item" in _item_to_discover.item_type:
		finished = _item_to_discover.item_type.finished_item
	if finished:
		var item_properties = finished.default_properties.duplicate(true)
		item_properties.merge(solid_stats, true)
		var item_stack = ItemStack.new(finished, 1, item_properties)
		if not _disc_out.inventory.get_item_at_position(0, 0):
			_disc_out.inventory.try_place_stack(item_stack, 0)
			var item_cnt = _item_to_discover.count
			_item_to_discover.set_count_and_update(item_cnt - 1)
			discover_item.emit("smithing", 25)
			if discovery_panel and discovery_panel.has_method("set_status"):
				discovery_panel.set_status("Discovered")
	else:
		if discovery_panel and discovery_panel.has_method("set_status"):
			discovery_panel.set_status("Item has no finished form")
