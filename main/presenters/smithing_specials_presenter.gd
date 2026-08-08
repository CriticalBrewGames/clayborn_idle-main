## Smithing specials: wire packed combinator/discovery panels after InventoryInjector fills slots.
extends Node
class_name SmithingSpecialsPresenter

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
	_bind_combinator()
	_bind_discovery()


func _bind_combinator() -> void:
	combinator_panel = panels_parent.find_child("CombinatorPanel", true, false) as Control
	if combinator_panel == null:
		push_warning("SmithingSpecialsPresenter: CombinatorPanel not packed under UI")
		return
	if combinator_panel.has_signal("combine_pressed"):
		if not combinator_panel.combine_pressed.is_connected(_on_combine_pressed):
			combinator_panel.combine_pressed.connect(_on_combine_pressed)

	_slot_a = _slot_view(combinator_panel, "input_a")
	_slot_b = _slot_view(combinator_panel, "input_b")
	_slot_out = _slot_view(combinator_panel, "output")
	if _slot_a == null or _slot_b == null or _slot_out == null:
		push_warning("SmithingSpecialsPresenter: combinator slots not injected")
		return

	_slot_a.item_stack_added.connect(func(s): _first_gear = s; _mark(combinator_panel, "input_a", true))
	_slot_a.item_stack_removed.connect(func(_s): _first_gear = null; _mark(combinator_panel, "input_a", false))
	_slot_b.item_stack_added.connect(func(s): _second_gear = s; _mark(combinator_panel, "input_b", true))
	_slot_b.item_stack_removed.connect(func(_s): _second_gear = null; _mark(combinator_panel, "input_b", false))


func _bind_discovery() -> void:
	discovery_panel = panels_parent.find_child("DiscoveryPanel", true, false) as Control
	if discovery_panel == null:
		push_warning("SmithingSpecialsPresenter: DiscoveryPanel not packed under UI")
		return
	if discovery_panel.has_signal("discover_pressed"):
		if not discovery_panel.discover_pressed.is_connected(_on_discover_pressed):
			discovery_panel.discover_pressed.connect(_on_discover_pressed)

	_disc_in = _slot_view(discovery_panel, "base")
	_disc_out = _slot_view(discovery_panel, "result")
	if _disc_in == null or _disc_out == null:
		push_warning("SmithingSpecialsPresenter: discovery slots not injected")
		return

	_disc_in.item_stack_added.connect(func(s): _item_to_discover = s; _mark(discovery_panel, "base", true))
	_disc_in.item_stack_removed.connect(func(_s): _item_to_discover = null; _mark(discovery_panel, "base", false))


func _slot_view(panel: Control, slot_id: String) -> InventoryView:
	var host: Control = null
	if panel.has_method("get_slot_host"):
		host = panel.get_slot_host(slot_id)
	if host is WyvenboxTemplate:
		return (host as WyvenboxTemplate).get_injected_inventory()
	if host and host.has_method("get_injected_inventory"):
		return host.get_injected_inventory()
	return null


func _mark(panel: Control, slot_id: String, occupied: bool) -> void:
	if panel and panel.has_method("set_slot_occupied"):
		panel.set_slot_occupied(slot_id, occupied)


func _on_combine_pressed() -> void:
	var first_gear := _first_gear
	var second_gear := _second_gear
	if first_gear == null or second_gear == null:
		if combinator_panel and combinator_panel.has_method("set_status"):
			combinator_panel.set_status("Need two inputs")
		return
	if _slot_out == null or _slot_a == null or _slot_b == null:
		return

	var first_stats: Dictionary = first_gear.extra_properties.get(&"stats", {})
	var second_stats: Dictionary = second_gear.extra_properties.get(&"stats", {})
	var prefer_second := second_stats.size() > first_stats.size() \
			or (second_stats.size() == first_stats.size() and randf() < 0.5)
	var base_item: ItemStack = second_gear if prefer_second else first_gear
	var final_stats: Dictionary = SmithingSpecials.merge_gear_stats(first_stats, second_stats)
	base_item.extra_properties[&"stats"] = final_stats
	_slot_out.inventory.try_add_item(base_item)
	_slot_a.inventory.clear()
	_slot_b.inventory.clear()
	if combinator_panel and combinator_panel.has_method("set_status"):
		combinator_panel.set_status("Combined")


func _on_discover_pressed() -> void:
	if _item_to_discover == null:
		if discovery_panel and discovery_panel.has_method("set_status"):
			discovery_panel.set_status("Place a base item")
		return
	if _disc_out == null:
		return

	var solid_stats: Dictionary = SmithingSpecials.roll_discovery_stats(_item_to_discover.extra_properties)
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
