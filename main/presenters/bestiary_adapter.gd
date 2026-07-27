## Adapts MonsterMilestones into UI BestiaryEntry resources.
extends RefCounted
class_name BestiaryAdapter


static func default_milestones() -> Array[BestiaryMilestone]:
	return BestiarySampleCatalog._milestones([
		BestiarySampleCatalog._milestone(10, "First Contact", "You have met this foe in battle.", 2.0),
		BestiarySampleCatalog._milestone(50, "Familiar Foe", "Patterns emerge. Weak points become clearer.", 5.0),
		BestiarySampleCatalog._milestone(150, "Hunted", "The creature learns your scent — and you learn its habits.", 10.0),
		BestiarySampleCatalog._milestone(500, "Mastered", "Few of this kind still pose a threat.", 18.0),
	])


static func from_monster(monster: MonsterEntry, kills: int) -> BestiaryEntry:
	var entry := BestiaryEntry.new()
	if monster == null or monster.monster_data == null:
		return entry
	var data: MonsterData = monster.monster_data
	entry.id = str(data.monster_id)
	entry.display_name = str(data.monster_name)
	entry.level = int(monster.level)
	entry.region = ""
	entry.style = _style_label(monster.stats)
	entry.kills = kills
	entry.sprite = data.sprite if "sprite" in data else null
	entry.milestones = default_milestones()
	if monster.stats:
		entry.hp = int(monster.stats.resources.get("hp", 0))
		entry.armour = int(monster.stats.defense.get("armour", 0)) if "defense" in monster.stats else 0
		entry.attack = int(monster.stats.damage.get("attack", 0)) if "damage" in monster.stats else 0
		entry.attack_speed = float(monster.stats.utility.get("attack_speed", 1.0)) if "utility" in monster.stats else 1.0
	return entry


static func from_milestones(mm: MonsterMilestones) -> Array[BestiaryEntry]:
	var out: Array[BestiaryEntry] = []
	if mm == null:
		return out
	for monster in mm.get_all_monster():
		if monster == null or not monster.load_as_content:
			continue
		var monster_id := str(monster.monster_data.monster_id) if monster.monster_data else ""
		var kills := int(mm.get_monster_kill_amount(monster_id))
		out.append(from_monster(monster, kills))
	out.sort_custom(func(a: BestiaryEntry, b: BestiaryEntry) -> bool:
		return a.level < b.level
	)
	return out


static func _style_label(stats: EntityStat) -> String:
	if stats == null:
		return "Melee"
	var dmg_style = stats.damage_style if "damage_style" in stats else 0
	match int(dmg_style):
		1:
			return "Magic"
		2:
			return "Marksman"
		3:
			return "Skirmisher"
		_:
			return "Melee"
