extends Node
class_name DynamicInventoryStorage

var _bank: Dictionary = {}
var _mob_drop: Dictionary = {}

var _mob_drop_view: InventoryView = null
var _bank_view: InventoryView = null

var _mob_drop_content: Array
var _bank_content: Array



func parse_inventory(inventory_view: InventoryView) -> void:
	if inventory_view.name == "MobDrop":
		if _mob_drop_view == null:
			_mob_drop_view = inventory_view
			_mob_drop_view.load_from_array(_mob_drop_content)
		else:
			_mob_drop_content = _mob_drop_view.inventory.to_array()
		
	
	if inventory_view.name == "Bank":
		if _bank_view == null:
			_bank_view = inventory_view
			_bank_view.load_from_array(_bank_content)
		else:
			_bank_content = _bank_view.inventory.to_array()



func get_bank_items() -> Array:
	return _bank_content


func get_mob_drop_items() -> Array:
	return _mob_drop_content


func set_bank_items(inventory_content: Array):
	_bank_content = inventory_content


func set_mob_drops_items(inventory_content: Array):
	_mob_drop_content = inventory_content


func set_mob_drop_items(inventory_content: Array):
	set_mob_drops_items(inventory_content)
