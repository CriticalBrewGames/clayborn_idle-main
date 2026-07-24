## Shop scene controller: hosts UI shop template and mounts buy/sell inventories.
extends SceneBase
class_name ShopSceneController

const SHOP_TEMPLATE := preload("res://ui/features/shop/shop_template.tscn")
const GRID_INV := preload("res://addons/wyvernbox_prefabs/inventories/grid_inventory.tscn")

var _ui: Control
var income_inv: InventoryView
var outcome_inv: InventoryView


func _ready() -> void:
	scene_type = SceneType.SHOP
	_ui = SHOP_TEMPLATE.instantiate()
	add_child(_ui)
	call_deferred("_mount_sell_inventories")


func initialize_dependencies(_dependencies: Dictionary) -> void:
	pass


func _mount_sell_inventories() -> void:
	var sell_panel: Control = _ui.find_child("SellPanel", true, false) as Control
	if sell_panel == null:
		return
	var income_host: Control = sell_panel.find_child("IncomeInventoryHost", true, false) as Control
	var outcome_host: Control = sell_panel.find_child("OutcomeInventoryHost", true, false) as Control

	income_inv = GRID_INV.instantiate() as InventoryView
	income_inv.name = "IncomeInventory"
	if income_inv.inventory == null:
		var g := GridInventory.new()
		g.width = 13
		g.height = 8
		income_inv.inventory = g
	if income_host:
		income_host.add_child(income_inv)
		income_inv.set_anchors_preset(Control.PRESET_FULL_RECT)
	else:
		sell_panel.add_child(income_inv)

	outcome_inv = GRID_INV.instantiate() as InventoryView
	outcome_inv.name = "OutcomeInventory"
	if outcome_inv.inventory == null:
		var g2 := GridInventory.new()
		g2.width = 4
		g2.height = 4
		outcome_inv.inventory = g2
	if outcome_host:
		outcome_host.add_child(outcome_inv)
		outcome_inv.set_anchors_preset(Control.PRESET_FULL_RECT)
	else:
		sell_panel.add_child(outcome_inv)

	var calc := SellingCalculation.new()
	calc.name = "SellingCalculation"
	calc.income_inv = income_inv
	calc.outcome_inv = outcome_inv
	add_child(calc)
