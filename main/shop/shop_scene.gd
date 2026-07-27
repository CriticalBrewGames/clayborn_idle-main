## Shop scene controller: hosts UI shop template, sell inventories, and buy stock cards.
extends SceneBase
class_name ShopSceneController

const SHOP_TEMPLATE := preload("res://ui/features/shop/shop_template.tscn")
const GRID_INV := preload("res://addons/wyvernbox_prefabs/inventories/grid_inventory.tscn")
const CARD := preload("res://ui/features/shop/widgets/shop_item_card/shop_item_card.tscn")
const GOLD_ITEM := preload("res://assetlib/gameplay/definitions/items/gold.tres")

const STOCK_BY_CATEGORY := {
	&"mining": [
		"res://assetlib/gameplay/definitions/items/crafting/ores/copper_ore.tres",
		"res://assetlib/gameplay/definitions/items/crafting/ores/tin_ore.tres",
		"res://assetlib/gameplay/definitions/items/crafting/ores/iron_ore.tres",
		"res://assetlib/gameplay/definitions/items/crafting/ores/coal.tres",
		"res://assetlib/gameplay/definitions/items/crafting/ores/gold_ore.tres",
	],
	&"smithing": [
		"res://assetlib/gameplay/definitions/items/ingots/bronze_ingot.tres",
		"res://assetlib/gameplay/definitions/items/ingots/iron_ingot.tres",
		"res://assetlib/gameplay/definitions/items/ingots/steel_ingot.tres",
		"res://assetlib/gameplay/definitions/items/ingots/gold_ingot.tres",
	],
	&"cooking": [
		"res://assetlib/gameplay/definitions/items/crafting/fishing/raw_shrimp.tres",
		"res://assetlib/gameplay/definitions/items/crafting/fishing/raw_carp.tres",
		"res://assetlib/gameplay/definitions/items/crafting/fishing/raw_tuna.tres",
		"res://assetlib/gameplay/definitions/items/foods/bread.tres",
		"res://assetlib/gameplay/definitions/items/foods/dough.tres",
	],
	&"herblore": [],
	&"attack": [
		"res://assetlib/gameplay/definitions/items/gears/bronze_gears/bronze_sword.tres",
		"res://assetlib/gameplay/definitions/items/gears/bronze_gears/bronze_dagger.tres",
		"res://assetlib/gameplay/definitions/items/gears/iron_gears/iron_sword.tres",
	],
	&"defence": [
		"res://assetlib/gameplay/definitions/items/gears/bronze_gears/bronze_helmet.tres",
		"res://assetlib/gameplay/definitions/items/gears/bronze_gears/bronze_platebody.tres",
		"res://assetlib/gameplay/definitions/items/gears/iron_gears/iron_helmet.tres",
	],
}

var _ui: Control
var income_inv: InventoryView
var outcome_inv: InventoryView
var _buy_grid: GridContainer
var _current_category: StringName = &"mining"
var _communicator: InventoryCommunicator


func _ready() -> void:
	scene_type = SceneType.SHOP
	_ui = SHOP_TEMPLATE.instantiate()
	add_child(_ui)
	_communicator = InventoryCommunicator.new()
	_communicator.name = "ShopBuyCommunicator"
	_communicator.target = "PlayerInventory"
	add_child(_communicator)
	call_deferred("_mount_sell_inventories")
	call_deferred("_setup_buy_panel")


func initialize_dependencies(_dependencies: Dictionary) -> void:
	## Buy uses InventoryMediator via InventoryCommunicator; no extra deps required today.
	pass


func _setup_buy_panel() -> void:
	var buy_panel: Control = _ui.find_child("BuyPanel", true, false) as Control
	if buy_panel == null:
		return
	_buy_grid = buy_panel.find_child("ShopItemGrid", true, false) as GridContainer
	var category_bar = buy_panel.find_child("ShopCategoryBar", true, false)
	if category_bar and category_bar.has_signal("category_changed"):
		if not category_bar.category_changed.is_connected(_on_category_changed):
			category_bar.category_changed.connect(_on_category_changed)
	_populate_buy_grid(_current_category)


func _on_category_changed(category: StringName) -> void:
	_current_category = category
	_populate_buy_grid(category)


func _populate_buy_grid(category: StringName) -> void:
	if _buy_grid == null:
		return
	for child in _buy_grid.get_children():
		child.queue_free()

	var paths: Array = STOCK_BY_CATEGORY.get(category, [])
	if paths.is_empty():
		return

	for path in paths:
		if typeof(path) != TYPE_STRING or not ResourceLoader.exists(path):
			continue
		var item: ItemType = load(path) as ItemType
		if item == null:
			continue
		var card = CARD.instantiate()
		_buy_grid.add_child(card)
		var price := int(item.default_properties.get("gold", 0))
		if card.has_method("configure"):
			card.configure(str(item.name).replace("_", " ").capitalize(), price, item.texture)
		else:
			card.item_name = str(item.name).replace("_", " ").capitalize()
			card.price = price
			if card.has_method("_apply"):
				card._apply()
		card.set_meta("item_type", item)
		if card.has_signal("buy_pressed") and not card.buy_pressed.is_connected(_on_buy_pressed):
			card.buy_pressed.connect(_on_buy_pressed.bind(item))


func _on_buy_pressed(item: ItemType) -> void:
	if item == null or _communicator == null or GOLD_ITEM == null:
		return
	var price := int(item.default_properties.get("gold", 0))
	if price <= 0:
		push_warning("ShopScene: item '%s' has no gold price" % item.name)
		return
	var result = _communicator.exchange_items(
		[ItemStack.new(GOLD_ITEM, price)],
		[ItemStack.new(item, 1)]
	)
	if result != InventoryMediator.Result.ACCEPTED:
		push_warning("ShopScene: buy failed for '%s' result=%s" % [item.name, result])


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
