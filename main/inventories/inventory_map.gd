class_name InventoryMap extends Node

const INV_MAP: Dictionary[StringName, PackedScene] = {
	&"INVENTORY_PLAYER_BAG": preload("res://main/inventories/live_inventories/player_inventory.tscn"),
	&"INVENTORY_EQUIPMENT_GRID": preload("res://main/inventories/live_inventories/player_equiptments.tscn")
}
