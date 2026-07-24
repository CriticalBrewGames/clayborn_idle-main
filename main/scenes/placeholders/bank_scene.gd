extends SceneBase
## Bank host: mounts UI bank template and registers Bank InventoryView with DynamicInventoryStorage.

const BANK_TEMPLATE := preload("res://ui/features/bank/bank_template.tscn")

var dynamic_inventory_storage: DynamicInventoryStorage
var bank_view: InventoryView
var _ui: Control


func _ready() -> void:
	scene_type = SceneType.BANK
	_ui = BANK_TEMPLATE.instantiate()
	add_child(_ui)
	_mount_bank()


func initialize_dependencies(dependencies: Dictionary) -> void:
	dynamic_inventory_storage = dependencies.get("dynamic_inventory_storage")
	if dynamic_inventory_storage and bank_view:
		dynamic_inventory_storage.parse_inventory(bank_view)


func _mount_bank() -> void:
	bank_view = WyvernboxInventoryMounter.mount_named_grid(
		_ui,
		"BankInventoryHost",
		"Bank",
		12,
		10,
		_ui
	)
	if bank_view.inventory and not bank_view.inventory.item_stack_added.is_connected(_on_bank_changed):
		bank_view.inventory.item_stack_added.connect(_on_bank_changed)
		bank_view.inventory.item_stack_removed.connect(_on_bank_changed)


func _on_bank_changed(_stack: ItemStack = null) -> void:
	if dynamic_inventory_storage and bank_view:
		dynamic_inventory_storage.parse_inventory(bank_view)
