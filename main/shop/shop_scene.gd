## Shop scene controller: hosts UI shop template and mounts buy/sell inventories.
extends SceneBase
class_name ShopSceneController

const SHOP_TEMPLATE := preload("res://ui/features/shop/shop_template.tscn")

var _ui: Control
var income_inv: InventoryView
var outcome_inv: InventoryView


func _ready() -> void:
	scene_type = SceneType.SHOP
	_ui = SHOP_TEMPLATE.instantiate()
	add_child(_ui)
	call_deferred("_mount_sell_inventories")
	call_deferred("_mount_buy_inventory")


func initialize_dependencies(_dependencies: Dictionary) -> void:
	pass


func _mount_buy_inventory() -> void:
	## Buy panel hosts a vendor stock grid; InventoryMediator finds it by InventoryView name "Shop".
	var buy_panel: Control = _ui.find_child("BuyPanel", true, false) as Control
	if buy_panel == null:
		return
	WyvernboxInventoryMounter.mount_named_grid(
		buy_panel,
		"BuyInventoryHost",
		"Shop",
		8,
		8,
		buy_panel
	)


func _mount_sell_inventories() -> void:
	var sell_panel: Control = _ui.find_child("SellPanel", true, false) as Control
	if sell_panel == null:
		return

	income_inv = WyvernboxInventoryMounter.mount_named_grid(
		sell_panel,
		"IncomeInventoryHost",
		"IncomeInventory",
		13,
		8,
		sell_panel
	)
	outcome_inv = WyvernboxInventoryMounter.mount_named_grid(
		sell_panel,
		"OutcomeInventoryHost",
		"OutcomeInventory",
		4,
		4,
		sell_panel
	)

	var calc := SellingCalculation.new()
	calc.name = "SellingCalculation"
	calc.income_inv = income_inv
	calc.outcome_inv = outcome_inv
	add_child(calc)
