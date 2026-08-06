class_name Result
extends RefCounted

var _value: Variant
var _error: AppError

static func ok(val: Variant = null) -> Result:
	var res := Result.new()
	res._value = val
	return res

static func err(error: AppError) -> Result:
	var res := Result.new()
	res._error = error
	return res

func is_ok() -> bool:
	return _error == null

func is_err() -> bool:
	return _error != null

func value() -> Variant:
	assert(is_ok(), "Called Result.value() on an Error state! Check is_ok() first.")
	return _value

func error() -> AppError:
	return _error
