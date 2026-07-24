extends SceneBase
## Bank host: mounts UI bank template and registers Bank InventoryView with DynamicInventoryStorage.

const BANK_TEMPLATE := preload("res://ui/features/bank/bank_template.tscn")
const GRID_INV := preload("res://addons/wyvernbox_prefabs/inventories/grid_inventory.tscn")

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
	var host: Control = _ui.find_child("BankInventoryHost", true, false) as Control
	if host == null:
		host = _ui.find_child("IncomeInventory", true, false) as Control
	bank_view = GRID_INV.instantiate() as InventoryView
	bank_view.name = "Bank"
	if bank_view.inventory == null:
		var g := GridInventory.new()
		g.width = 12
		g.height = 10
		bank_view.inventory = g
	if host:
		host.add_child(bank_view)
		bank_view.set_anchors_preset(Control.PRESET_FULL_RECT)
	else:
		_ui.add_child(bank_view)
	if bank_view.inventory and not bank_view.inventory.item_stack_added.is_connected(_on_bank_changed):
		bank_view.inventory.item_stack_added.connect(_on_bank_changed)
		bank_view.inventory.item_stack_removed.connect(_on_bank_changed)


func _on_bank_changed(_stack: ItemStack = null) -> void:
	if dynamic_inventory_storage and bank_view:
		dynamic_inventory_storage.parse_inventory(bank_view)
