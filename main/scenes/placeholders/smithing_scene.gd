extends GatheringSkillPresenter
## Smithing scene: packed skill template + combinator/discovery specials.

var specials: SmithingSpecialsPresenter
var _xp_listener_ready: bool = false


func _ready() -> void:
	skill_id = "smithing"
	if cards_group == null:
		cards_group = load("res://assetlib/gameplay/groups/smithing_group.tres") as ResourceGroup
	super._ready()
	specials = SmithingSpecialsPresenter.new()
	specials.name = "SmithingSpecials"
	add_child(specials)
	# Mount panels beside packed skill template content.
	specials.setup(_ui)
	if not specials.discover_item.is_connected(_on_discover_xp):
		specials.discover_item.connect(_on_discover_xp)


func _on_discover_xp(sid: String, amount: int) -> void:
	if skill_level_controller:
		skill_level_controller.award_xp(sid, float(amount))
