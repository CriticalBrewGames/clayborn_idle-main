class_name ActionDispatcher
extends Node

signal action_dispatched(action_id: StringName)

const DOMAIN: StringName = &"ActionDispatcher"

@export var actions_group: ResourceGroup
@export var router: Router  # handlers that need to open something after

var _by_id: Dictionary[StringName, ActionDef] = {}
var _handlers: Dictionary[StringName, RefCounted] = {}  # id -> handler instance

func _ready() -> void:
	_load_actions()

func _load_actions() -> void:
	_by_id.clear()
	var group := actions_group
	if group == null:
		group = load("res://main/action_dispatcher/actions.tres") as ResourceGroup
	var loaded: Array = []
	group.load_all_into(loaded)
	for item in loaded:
		var def := item as ActionDef
		if def == null:
			continue
		_by_id[def.id] = def
		for alias in def.aliases:
			_by_id[alias] = def
		_handlers[def.id] = def.handler_script.new()  # or inject deps like SceneFactory


func dispatch(action: StringName, params: Dictionary = {}) -> Result:
	var def: ActionDef = _by_id.get(action)
	if def == null:
		var err := AppError.new(
			DOMAIN,
			AppErrorCodes.ActionDispatcher.UNKNOWN_ACTION,
			"No action registered: '%s'" % action, {"action": action})
		ErrorBus.publish(err)
		return Result.err(err)

	var handler = _handlers.get(def.id)
	var result: Result = handler.execute(params, self)  # pass dispatcher for router access
	if result.is_err():
		return result

	action_dispatched.emit(def.id)
	return result
