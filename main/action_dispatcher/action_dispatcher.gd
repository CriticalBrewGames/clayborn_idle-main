class_name ActionDispatcher
extends Node

signal action_dispatched(action_id: StringName)

const DOMAIN: StringName = &"ActionDispatcher"

@export var service_registry: ServiceRegistry

var _by_id: Dictionary[StringName, ActionDef] = {}
var _handlers: Dictionary[StringName, Snippet] = {}


func _ready() -> void:
	_load_actions()


func _load_actions() -> void:
	_by_id.clear()
	_handlers.clear()
	
	var group = load("res://main/action_dispatcher/actions.tres") as ResourceGroup
	
	var loaded: Array = []
	group.load_all_into(loaded)
	for item in loaded:
		var def := item as ActionDef
		if def == null or def.execution_script == null:
			continue

		_by_id[def.id] = def
		for alias in def.aliases:
			_by_id[alias] = def

		var snippet := def.execution_script.new() as Snippet
		if snippet == null:
			var err := AppError.new(
				DOMAIN,
				AppErrorCodes.ActionDispatcher.INVALID_HANDLER,
				"execution_script for '%s' does not extend Snippet." % def.id,
				{"action": def.id},
				AppError.Severity.ERROR
			)
			ErrorBus.publish(err)
			continue

		var deps: Dictionary[StringName, Node] = {}
		var deps_ok := true
		for key: StringName in def.deps:
			if service_registry == null or not service_registry.has_service(key):
				var err := AppError.new(
					DOMAIN,
					AppErrorCodes.ActionDispatcher.MISSING_DEPENDENCY,
					"Action '%s' needs unknown service '%s'." % [def.id, key],
					{"action": def.id, "service": key},
					AppError.Severity.ERROR
				)
				ErrorBus.publish(err)
				deps_ok = false
				break

			var service := service_registry.get_service(key)
			if service == null or not is_instance_valid(service):
				var err := AppError.new(
					DOMAIN,
					AppErrorCodes.ActionDispatcher.INVALID_DEPENDENCY,
					"Action '%s' service '%s' is null/invalid." % [def.id, key],
					{"action": def.id, "service": key},
					AppError.Severity.ERROR
				)
				ErrorBus.publish(err)
				deps_ok = false
				break

			deps[key] = service

		if not deps_ok:
			continue

		snippet.initialize_dependencies(deps)
		_handlers[def.id] = snippet


func dispatch(action: StringName, params: Dictionary = {}) -> Result:
	if action.is_empty():
		var err := AppError.new(
			DOMAIN,
			AppErrorCodes.ActionDispatcher.EMPTY_ACTION,
			"Cannot dispatch an empty action.",
			{},
			AppError.Severity.WARNING
		)
		ErrorBus.publish(err)
		return Result.err(err)

	var def: ActionDef = _by_id.get(action)
	if def == null:
		var err := AppError.new(
			DOMAIN,
			AppErrorCodes.ActionDispatcher.UNKNOWN_ACTION,
			"No action registered: '%s'" % action,
			{"action": action},
			AppError.Severity.WARNING
		)
		ErrorBus.publish(err)
		return Result.err(err)

	var handler: Snippet = _handlers.get(def.id)
	if handler == null:
		var err := AppError.new(
			DOMAIN,
			AppErrorCodes.ActionDispatcher.INVALID_HANDLER,
			"Action '%s' has no handler instance." % def.id,
			{"action": def.id},
			AppError.Severity.ERROR
		)
		ErrorBus.publish(err)
		return Result.err(err)

	var result: Result = handler.execute(params)
	if result.is_err():
		return result

	action_dispatched.emit(def.id)
	return result
