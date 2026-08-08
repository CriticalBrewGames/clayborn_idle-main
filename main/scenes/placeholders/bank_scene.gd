## Bank host: packed UI bank template; InventoryInjector fills BANK_INVENTORY_GRID.
## Packed as SceneBase → $BankTemplate + InventoryInjector (see bank_scene.tscn).
extends SceneBase

var dynamic_inventory_storage: DynamicInventoryStorage
var bank_view: InventoryView
var _ui: Control


func _ready() -> void:
	_ui = get_node_or_null("BankTemplate") as Control
	bank_view = _find_injected(&"BANK_INVENTORY_GRID")
	_apply_dependencies()


func initialize_dependencies(dependencies: Dictionary) -> void:
	## Called before entering the tree; store only. Wiring runs from _ready via _apply_dependencies.
	dynamic_inventory_storage = dependencies.get("dynamic_inventory_storage")


func _apply_dependencies() -> void:
	if dynamic_inventory_storage and bank_view:
		dynamic_inventory_storage.parse_inventory(bank_view)
		if bank_view.inventory:
			if not bank_view.inventory.item_stack_added.is_connected(_on_bank_changed):
				bank_view.inventory.item_stack_added.connect(_on_bank_changed)
				bank_view.inventory.item_stack_removed.connect(_on_bank_changed)


func _find_injected(template_name: StringName) -> InventoryView:
	if _ui == null:
		return null
	for node in _ui.find_children("", "WyvenboxTemplate", true, false):
		var host := node as WyvenboxTemplate
		if host and host.template_name == template_name:
			return host.get_injected_inventory()
	return null


func _on_bank_changed(_stack: ItemStack = null) -> void:
	if dynamic_inventory_storage and bank_view:
		dynamic_inventory_storage.parse_inventory(bank_view)
