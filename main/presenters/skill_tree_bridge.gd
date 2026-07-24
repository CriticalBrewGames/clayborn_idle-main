## Bridges UI skill_tree_host with Core SkillTrees persistence + point spend flow.
extends Node
class_name SkillTreeBridge

const HOST_SCENE := preload("res://ui/features/skill_tree/skill_tree_host.tscn")

signal attributes_changed(skill_id: String, attributes: Dictionary, grand_attribs: Array)

@export var skill_id: String = "mining"
@export var skill_trees: SkillTrees
@export var player_level_manager: PlayerSkillLevelManager
@export var host_parent: Node

var host: Node
var _used_points: int = 0
var _max_points: int = 0


func setup(parent: Node = null) -> void:
	if parent:
		host_parent = parent
	var mount := host_parent if host_parent else self
	host = HOST_SCENE.instantiate()
	if host.has_method("set") and "tree_name" in host:
		host.tree_name = skill_id
	mount.add_child(host)

	if host.has_signal("node_activated") and not host.node_activated.is_connected(_on_node_activated):
		host.node_activated.connect(_on_node_activated)
	if host.has_signal("node_deactivated") and not host.node_deactivated.is_connected(_on_node_deactivated):
		host.node_deactivated.connect(_on_node_deactivated)

	_refresh_points_from_skill()
	_restore_tree()


func _refresh_points_from_skill() -> void:
	if player_level_manager == null:
		return
	# 1 skill point per level is the archive convention used by SkillPoints.
	_max_points = player_level_manager.get_skill_level(skill_id)
	if host and host.has_method("set_skill_points"):
		host.set_skill_points(_max_points, _used_points)


func _restore_tree() -> void:
	if skill_trees == null or host == null:
		return
	var data: Array = skill_trees.get_skill_tree(skill_id)
	if data.is_empty():
		return
	if host.has_method("deserialize_skill_tree"):
		host.deserialize_skill_tree(data)
	_used_points = maxi(0, data.size() - 1)
	if host.has_method("set_skill_points"):
		host.set_skill_points(_max_points, _used_points)


func _on_node_activated(node: Node2D) -> void:
	if _used_points >= _max_points:
		return
	_used_points += 1
	if host and host.has_method("confirm_activate"):
		host.confirm_activate(node)
	_persist_and_emit()


func _on_node_deactivated(node: Node2D) -> void:
	_used_points = maxi(0, _used_points - 1)
	if host and host.has_method("confirm_deactivate"):
		host.confirm_deactivate(node)
	_persist_and_emit()


func _persist_and_emit() -> void:
	if host == null:
		return
	var serialized: Array = []
	if host.has_method("serialize_skill_tree"):
		serialized = host.serialize_skill_tree()
	if skill_trees:
		skill_trees.parser_skill_tree(skill_id, serialized)
	if host.has_method("set_skill_points"):
		host.set_skill_points(_max_points, _used_points)
	# Prefer host aggregation APIs; fall back to walking SkillNode children.
	var attribs: Dictionary = {}
	var grands: Array = []
	if host.has_method("get_aggregated_attribs"):
		attribs = host.get_aggregated_attribs()
	if host.has_method("get_grand_attribs"):
		grands = host.get_grand_attribs()
	if attribs.is_empty():
		attribs = _collect_attribs_from_nodes(host)
	attributes_changed.emit(skill_id, attribs, grands)


func _collect_attribs_from_nodes(root: Node) -> Dictionary:
	var result: Dictionary = {}
	if root == null:
		return result
	for child in root.get_children():
		if child.get("attribute") != null:
			var attr = child.attribute
			if attr is Dictionary:
				for k in attr:
					result[k] = result.get(k, 0) + attr[k]
			elif attr.get("stat_id") != null:
				var sid = str(attr.stat_id)
				var val = attr.get("value") if attr.get("value") != null else 1.0
				result[sid] = result.get(sid, 0.0) + float(val)
		var nested := _collect_attribs_from_nodes(child)
		for k in nested:
			result[k] = result.get(k, 0) + nested[k]
	return result


func on_level_up(changed_skill_id: String, _level: int) -> void:
	if changed_skill_id == skill_id:
		_refresh_points_from_skill()
