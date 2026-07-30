class_name InventoryInjector extends Node


@export var target_container: WyvenboxTemplate
@export var source_inventory: PackedScene


func _ready():
	if target_container and source_inventory:
		target_container.inject_inventory(source_inventory)
