extends InventoryTooltipProperty

# Access to level manager - can be set via tooltip or accessed via singleton
var level_manager: PlayerSkillLevelManager

func _display(item_stack: ItemStack):
	# Get level requirements from item
	var requirements: Dictionary = item_stack.extra_properties.get("level_requirements", {})
	if requirements.is_empty():
		return
	
	# Try to get level manager from tooltip or singleton
	if not level_manager:
		level_manager = _get_level_manager()
	
	if not level_manager:
		# Can't check requirements, show all
		_show_all_requirements(requirements)
		return
	
	# Filter out met requirements and show only unmet ones
	var unmet_requirements := {}
	for skill_id in requirements:
		var required_level: int = requirements[skill_id]
		var current_level: int = level_manager.get_skill_level(skill_id)
		
		if current_level < required_level:
			unmet_requirements[skill_id] = required_level
	
	# Only show if there are unmet requirements
	if unmet_requirements.is_empty():
		return  # All requirements met, don't show anything
	
	if !is_label_empty(): 
		add_spacing(2.0, false)
	
	_show_requirements(unmet_requirements, level_manager)


func _get_level_manager() -> PlayerSkillLevelManager:
	# Try to get from tooltip's parent tree
	if tooltip and tooltip.get_parent():
		var parent = tooltip.get_parent()
		# Search up the tree for PlayerSkillLevelManager
		var manager = parent.find_child("PlayerSkillLevelManager", true, false)
		if manager:
			return manager as PlayerSkillLevelManager
	
	# Alternative: Use SceneFactory or singleton pattern
	# You could also add this as an export on the tooltip itself
	return null


func _show_requirements(requirements: Dictionary, level_manager: PlayerSkillLevelManager):
	var hex_requirement := tooltip.color_malus.to_html(false)  # Red for unmet
	var hex_neutral := tooltip.color_neutral.to_html(false)
	
	add_bbcode("[color=#%s]" % hex_requirement)
	add_bbcode("Requirements:\n")
	
	for skill_id in requirements:
		var required_level: int = requirements[skill_id]
		var current_level: int = level_manager.get_skill_level(skill_id)
		var skill: Skill = level_manager.get_skill_resource(skill_id)
		
		if skill:
			var skill_name = skill.skill_name if skill.skill_name else skill_id
			var color = hex_requirement if current_level < required_level else hex_neutral
			
			add_bbcode("[color=#%s]%s: %d[/color]" % [color, skill_name, required_level])
			
			if current_level < required_level:
				add_bbcode(" (Current: %d)\n" % current_level)
			else:
				add_bbcode("\n")
		else:
			add_bbcode("%s: %d\n" % [skill_id, required_level])
	
	add_bbcode("[/color]")


func _show_all_requirements(requirements: Dictionary):
	# Fallback: show all requirements if level manager not available
	var hex_requirement := tooltip.color_malus.to_html(false)
	
	if !is_label_empty(): 
		add_spacing(2.0, false)
	
	add_bbcode("[color=#%s]" % hex_requirement)
	add_bbcode("Requirements:\n")
	
	for skill_id in requirements:
		var required_level: int = requirements[skill_id]
		add_bbcode("%s: %d\n" % [skill_id, required_level])
	
	add_bbcode("[/color]")
