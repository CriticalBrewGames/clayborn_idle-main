class_name InventoryMap extends Node

## template_name on WyvenboxTemplate → live InventoryView PackedScene.
## InventoryInjector instantiates from this map; presenters never call inject_*.
const INV_MAP: Dictionary[StringName, PackedScene] = {
	&"INVENTORY_PLAYER_BAG": preload("res://main/inventories/live_inventories/player_inventory.tscn"),
	&"INVENTORY_EQUIPMENT_GRID": preload("res://main/inventories/live_inventories/player_equiptments.tscn"),
	&"BANK_INVENTORY_GRID": preload("res://main/inventories/live_inventories/live_grid_inventory.tscn"),
	&"SHOP_INCOME_INVENTORY": preload("res://main/inventories/live_inventories/live_grid_inventory.tscn"),
	&"SHOP_GOLD_INVENTORY": preload("res://main/inventories/live_inventories/live_grid_inventory.tscn"),
	&"COMBAT_MOB_DROP": preload("res://main/inventories/live_inventories/live_grid_inventory.tscn"),
	&"SMITHING_COMBINATOR_INPUT_A": preload("res://main/inventories/live_inventories/live_slot_inventory.tscn"),
	&"SMITHING_COMBINATOR_INPUT_B": preload("res://main/inventories/live_inventories/live_slot_inventory.tscn"),
	&"SMITHING_COMBINATOR_OUTPUT": preload("res://main/inventories/live_inventories/live_slot_inventory.tscn"),
	&"SMITHING_COMBINATOR_CATALYST": preload("res://main/inventories/live_inventories/live_slot_inventory.tscn"),
	&"SMITHING_DISCOVERY_BASE": preload("res://main/inventories/live_inventories/live_slot_inventory.tscn"),
	&"SMITHING_DISCOVERY_RESULT": preload("res://main/inventories/live_inventories/live_slot_inventory.tscn"),
	&"GEAR_OUTPUT_ONLY": preload("res://main/inventories/live_inventories/gear_single_output.tscn"),
	&"GEAR_INPUT_ONLY": preload("res://main/inventories/live_inventories/gear_single_input.tscn"),
	&"CATALYST_INPUT": preload("res://main/inventories/live_inventories/catalyst_input.tscn"),
}
