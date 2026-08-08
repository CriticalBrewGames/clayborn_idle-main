class_name InventoryInjector
extends Node

const DOMAIN: StringName = &"InventoryInjector"

@export var ui_to_look: Control

func _ready() -> void:
	_auto_inject_all()

## Auto-discovers and injects every WyvenboxTemplate under ui_to_look
## if its template_name is registered in InventoryMap.INV_MAP.
func _auto_inject_all() -> void:
	for host in _collect_templates():
		if host.template_name.is_empty():
			continue
		var inventory_node = _unwrap_scene(InventoryMap.INV_MAP.get(StringName(host.template_name)))
		if inventory_node == null:
			_publish(
				AppErrorCodes.InventoryInjector.SCENE_NOT_MAPPED,
				"No scene mapped for '%s'." % host.template_name,
				{"template_name": host.template_name},
				AppError.Severity.WARNING
			)
			continue
		if host.inject_inventory(inventory_node) == null:
			_publish(
				AppErrorCodes.InventoryInjector.INJECT_FAILED,
				"Inject failed for '%s'." % host.template_name,
				{"template_name": host.template_name},
				AppError.Severity.ERROR
			)


func _unwrap_scene(packed_scene: PackedScene) -> InventoryView:
	var instance: Node = packed_scene.instantiate()
	if not instance is InventoryView:
		return instance.get_child(0)
	return instance


func _collect_templates() -> Array[Node]:
	return ui_to_look.find_children("", "WyvenboxTemplate", true, false)


func _publish(code: int, message: String, context: Dictionary, severity: AppError.Severity) -> void:
	ErrorBus.publish(AppError.new(DOMAIN, code, message, context, severity))
