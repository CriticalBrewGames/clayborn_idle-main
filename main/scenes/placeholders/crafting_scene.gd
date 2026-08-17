## Crafting page: packed crafting_template (combinator / discovery / enchantments).
## InventoryInjector fills Wyvenbox slots; SmithingSpecialsPresenter owns combine/discover logic.
extends SceneBase

var player_level_manager: PlayerSkillLevelManager
var skill_level_controller: SkillLevelController
var specials: SmithingSpecialsPresenter
var _ui: Control


func _ready() -> void:
	_ui = get_node_or_null("CraftingTemplate") as Control
	_build_specials()
	_apply_dependencies()


func initialize_dependencies(dependencies: Dictionary) -> void:
	player_level_manager = dependencies.get("player_level_manager")


func _build_specials() -> void:
	skill_level_controller = SkillLevelController.new()
	skill_level_controller.name = "SkillLevelController"
	add_child(skill_level_controller)

	specials = SmithingSpecialsPresenter.new()
	specials.name = "SmithingSpecials"
	add_child(specials)
	specials.setup(_ui)
	if not specials.discover_item.is_connected(_on_discover_xp):
		specials.discover_item.connect(_on_discover_xp)


func _apply_dependencies() -> void:
	if skill_level_controller and player_level_manager:
		skill_level_controller.initialize(player_level_manager, "smithing")


func _on_discover_xp(sid: String, amount: int) -> void:
	if skill_level_controller:
		skill_level_controller.award_xp(sid, float(amount))
