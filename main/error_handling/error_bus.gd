# ErrorBus.gd (Autoload Singleton)
extends Node

signal error_raised(error: AppError)

## Errors with a severity LOWER than this constant will be ignored.
## e.g., Setting this to Severity.ERROR ignores INFO and WARNING.
var minimum_monitoring_level: AppError.Severity = AppError.Severity.INFO


func _ready() -> void:
	if OS.has_feature("release"):
		# Ignore lower-level noise in release builds
		minimum_monitoring_level = AppError.Severity.ERROR
	else:
		# Show everything in debug/editor
		minimum_monitoring_level = AppError.Severity.INFO


func publish(error: AppError) -> void:
	if error == null:
		return
	
	# Ignore errors below the configured threshold
	if error.severity < minimum_monitoring_level:
		return
	
	# --- Process filtered errors below ---
	
	match error.severity:
		AppError.Severity.INFO:
			print_rich("[color=cyan]%s[/color]" % error._to_string())
		AppError.Severity.WARNING:
			push_warning(error._to_string())
		AppError.Severity.ERROR, AppError.Severity.FATAL:
			push_error(error._to_string())

	error_raised.emit(error)

	if error.severity == AppError.Severity.FATAL:
		_handle_fatal(error)


func _handle_fatal(error: AppError) -> void:
	if OS.has_feature("editor"):
		breakpoint
	else:
		get_tree().quit(1)
