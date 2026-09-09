class_name CraftingCardDisplayMapper
extends RefCounted

## Maps domain [BaseCardData] into UI [SkillCardDisplayData] (primitives only).


static func to_display_data(
		card: BaseCardData,
		level_manager: PlayerSkillLevelManager = null,
		bonus_processor: SkillBonusProcessor = null,
		is_locked: bool = false,
) -> SkillCardDisplayData:
	var dto := SkillCardDisplayData.new()
	if card == null:
		return dto

	dto.card_id = StringName(card.card_id)
	dto.display_name = card.get_card_name()
	dto.icon = card.card_texture
	dto.process_time = _process_time(card, bonus_processor)
	dto.locked = is_locked
	dto.xp_rewards = _map_xp_rewards(card.xp_rewards, level_manager, bonus_processor)
	if card.unlock_requirements != null:
		dto.lock_requirements = _map_lock_requirements(card.unlock_requirements, level_manager)
	return dto


static func _process_time(card: BaseCardData, bonus_processor: SkillBonusProcessor) -> float:
	if bonus_processor == null:
		return card.time_to_process
	return bonus_processor.apply_to_time(card.time_to_process)


static func _map_xp_rewards(
		rewards: Array[XPReward],
		level_manager: PlayerSkillLevelManager,
		bonus_processor: SkillBonusProcessor,
) -> Array[SkillCardXpRewardData]:
	var mapped: Array[SkillCardXpRewardData] = []
	if rewards.is_empty():
		return mapped

	for reward: XPReward in rewards:
		if reward == null or reward.amount <= 0.0:
			continue
		var entry := SkillCardXpRewardData.new()
		entry.skill_id = reward.skill_id
		entry.amount = reward.amount
		if bonus_processor:
			entry.amount = float(bonus_processor.apply_to_xp(int(reward.amount)))
		if level_manager:
			entry.icon = level_manager.get_skill_icon(reward.skill_id)
		mapped.append(entry)
	return mapped


static func _map_lock_requirements(
		requirements: CardUnlockRequirements,
		level_manager: PlayerSkillLevelManager,
) -> Array[SkillCardLockData]:
	var mapped: Array[SkillCardLockData] = []
	for requirement: SkillRequirement in requirements.skill_lvls:
		var lock_data := SkillCardLockData.new()
		lock_data.skill_id = requirement.skill_id
		lock_data.level = requirement.skill_lvl
		if level_manager:
			lock_data.icon = level_manager.get_skill_icon(requirement.skill_id)
		mapped.append(lock_data)
	return mapped
