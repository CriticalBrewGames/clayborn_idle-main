## Shop scene controller: packed UI shop template; InventoryInjector fills sell grids.
## Packed as SceneBase → $ShopTemplate + InventoryInjector (see shop_scene.tscn).
extends SceneBase
class_name ShopSceneController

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
	_ui = get_node_or_null("ShopTemplate") as Control
	_communicator = InventoryCommunicator.new()
	_communicator.name = "ShopBuyCommunicator"
	_communicator.target = "PlayerInventory"
	add_child(_communicator)
	call_deferred("_bind_sell_inventories")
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


func _bind_sell_inventories() -> void:
	## InventoryInjector already filled WyvenboxTemplates under ShopTemplate.
	income_inv = _find_injected(&"SHOP_INCOME_INVENTORY")
	outcome_inv = _find_injected(&"SHOP_GOLD_INVENTORY")

	if income_inv == null or outcome_inv == null:
		push_warning(
			"ShopScene: injected sell inventories missing (income=%s outcome=%s)"
			% [income_inv != null, outcome_inv != null]
		)
		return

	var calc := SellingCalculation.new()
	calc.name = "SellingCalculation"
	calc.income_inv = income_inv
	calc.outcome_inv = outcome_inv
	add_child(calc)


func _find_injected(template_name: StringName) -> InventoryView:
	if _ui == null:
		return null
	for node in _ui.find_children("", "WyvenboxTemplate", true, false):
		var host := node as WyvenboxTemplate
		if host and host.template_name == template_name:
			return host.get_injected_inventory()
	return null
