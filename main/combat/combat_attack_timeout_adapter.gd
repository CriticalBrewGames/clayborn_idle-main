## Bridges UI ExtendedProgressBar to Core CombatEntity timeout_indicator API.
extends Node
class_name CombatAttackTimeoutAdapter

signal timeout

var _bar: ExtendedProgressBar


func bind_bar(bar: ExtendedProgressBar) -> void:
	if _bar and _bar.progressbar_timout.is_connected(_relay_timeout):
		_bar.progressbar_timout.disconnect(_relay_timeout)
	_bar = bar
	if _bar and not _bar.progressbar_timout.is_connected(_relay_timeout):
		_bar.progressbar_timout.connect(_relay_timeout)


func set_process_time(new_time: float) -> void:
	if _bar:
		_bar.process_time = maxf(float(new_time), 0.05)


func start() -> void:
	if _bar:
		_bar.start_progressbar()


func stop() -> void:
	if _bar:
		_bar.reset_progressbar()


func _relay_timeout() -> void:
	timeout.emit()
