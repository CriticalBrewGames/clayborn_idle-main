## Adapted from archive selling_calculation.gd — gold payout at 80% rate.
extends Node
class_name SellingCalculation

const REDUCED_SELL_PRICE: float = 0.8
const GOLD_ITEM := preload("res://assetlib/gameplay/definitions/items/gold.tres")

var income_inv: InventoryView
var outcome_inv: InventoryView
var is_recalculating: bool = false


func _ready() -> void:
	if income_inv == null or outcome_inv == null:
		return
	if income_inv.inventory:
		income_inv.inventory.item_stack_added.connect(_on_income_changed)
		income_inv.inventory.item_stack_removed.connect(_on_income_changed)
	if outcome_inv.inventory:
		outcome_inv.inventory.item_stack_removed.connect(_on_outcome_removed)


func _on_income_changed(_item_stack: ItemStack = null) -> void:
	if not is_recalculating:
		_recalculate_price()


func _on_outcome_removed(_item_stack: ItemStack = null) -> void:
	if not is_recalculating:
		call_deferred("_clear_income_inventory")


func _clear_income_inventory() -> void:
	if income_inv and income_inv.inventory and not income_inv.inventory.items.is_empty():
		income_inv.inventory.clear()


func _recalculate_price(_item_stack: ItemStack = null) -> void:
	if is_recalculating or income_inv == null or outcome_inv == null:
		return
	is_recalculating = true
	outcome_inv.inventory.clear()

	var gold_amount: int = 0
	var items = income_inv.inventory.get_items_ordered()
	for item_stack in items:
		var stack_amount: int = item_stack.count
		var single_price = item_stack.item_type.default_properties.get("gold", 0)
		var reduced_price = single_price * REDUCED_SELL_PRICE
		if reduced_price < 1:
			reduced_price = 1
		gold_amount += int(floor(stack_amount * reduced_price))

	if gold_amount > 0 and GOLD_ITEM:
		var gold_stack = ItemStack.new(GOLD_ITEM, gold_amount)
		outcome_inv.inventory.try_add_item(gold_stack)

	is_recalculating = false
