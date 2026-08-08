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
		var scene: PackedScene = InventoryMap.INV_MAP.get(StringName(host.template_name))
		if scene == null:
			_publish(
				AppErrorCodes.InventoryInjector.SCENE_NOT_MAPPED,
				"No scene mapped for '%s'." % host.template_name,
				{"template_name": host.template_name},
				AppError.Severity.WARNING
			)
			continue
		if host.inject_inventory(scene) == null:
			_publish(
				AppErrorCodes.InventoryInjector.INJECT_FAILED,
				"Inject failed for '%s'." % host.template_name,
				{"template_name": host.template_name},
				AppError.Severity.ERROR
			)

func _collect_templates() -> Array[Node]:
	return ui_to_look.find_children("", "WyvenboxTemplate", true, false)


func _publish(code: int, message: String, context: Dictionary, severity: AppError.Severity) -> void:
	ErrorBus.publish(AppError.new(DOMAIN, code, message, context, severity))
