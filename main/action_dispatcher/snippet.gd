@abstract
class_name Snippet extends RefCounted

var _deps: Dictionary[StringName, Node]


func initialize_dependencies(deps: Dictionary[StringName, Node]) -> void:
	_deps = deps

func _require(key: StringName) -> Node:
	var node: Node = _deps.get(key)
	assert(node != null, "Snippet missing dep: %s" % key)
	return node


@abstract
func execute(params: Dictionary) -> Result
