class_name LazyCardCollection
extends Node

## Creates all card geometry as cheap slots, then hydrates only slots inside (or
## just outside) the current ScrollContainer viewport. Hydrated cards stay alive
## so scrolling never causes resource or UI churn.

signal card_resource_ready(resource: Resource, slot: LazyCardSlot)
signal card_resource_failed(path: String)

const MAX_IN_FLIGHT := 4
const HYDRATION_FRAME_BUDGET_USEC := 4000
const PREFETCH_MARGIN := 420.0

var _scroll: ScrollContainer
var _grid: Container
var _slots: Array[LazyCardSlot] = []
var _in_flight: Dictionary[String, LazyCardSlot] = {}
var _ready_queue: Array[Dictionary] = []
var _forced_queue: Array[LazyCardSlot] = []
var _cancelled := false


func setup(scroll: ScrollContainer, grid: Container, paths: Array[String]) -> void:
	_scroll = scroll
	_grid = grid
	for path in paths:
		var slot := LazyCardSlot.new()
		slot.setup(path)
		_grid.add_child(slot)
		_slots.append(slot)

	var scroll_bar := _scroll.get_v_scroll_bar()
	if not scroll_bar.value_changed.is_connected(_on_view_changed):
		scroll_bar.value_changed.connect(_on_view_changed)
	if not _scroll.resized.is_connected(_on_view_resized):
		_scroll.resized.connect(_on_view_resized)

	set_process(true)
	call_deferred("_pump_requests")


func request_card(card_id: String) -> void:
	for slot in _slots:
		if slot.get_card_id_hint() != card_id:
			continue
		if not _is_requested(slot) and slot not in _forced_queue:
			_forced_queue.append(slot)
			set_process(true)
			_pump_requests()
		return

	# Most card ids match their resource filename. For legacy resources that do
	# not, hydrate the remaining slots in the background; the controller keeps
	# the autostart request pending until the matching card registers.
	for slot in _slots:
		if not _is_requested(slot) and slot not in _forced_queue:
			_forced_queue.append(slot)
	set_process(true)
	_pump_requests()


func cancel() -> void:
	_cancelled = true
	_forced_queue.clear()
	_ready_queue.clear()
	set_process(false)


func _exit_tree() -> void:
	cancel()


func _process(_delta: float) -> void:
	if _cancelled:
		return
	_collect_completed_requests()
	_deliver_ready_resources()
	_pump_requests()
	if _in_flight.is_empty() and _ready_queue.is_empty() and _forced_queue.is_empty():
		set_process(false)


func _on_view_changed(_value: float) -> void:
	set_process(true)
	_pump_requests()


func _on_view_resized() -> void:
	set_process(true)
	call_deferred("_pump_requests")


func _pump_requests() -> void:
	if _cancelled or _scroll == null or not is_instance_valid(_scroll):
		return

	while _in_flight.size() < MAX_IN_FLIGHT and not _forced_queue.is_empty():
		var forced: LazyCardSlot = _forced_queue.pop_front()
		if not _is_requested(forced):
			_start_request(forced)

	if _in_flight.size() >= MAX_IN_FLIGHT:
		return

	var viewport_rect := _scroll.get_global_rect().grow(PREFETCH_MARGIN)
	for slot in _slots:
		if _in_flight.size() >= MAX_IN_FLIGHT:
			break
		if _is_requested(slot):
			continue
		if viewport_rect.intersects(slot.get_global_rect()):
			_start_request(slot)


func _start_request(slot: LazyCardSlot) -> void:
	var error := ResourceLoader.load_threaded_request(slot.resource_path)
	if error != OK:
		slot.mark_failed()
		card_resource_failed.emit(slot.resource_path)
		return
	_in_flight[slot.resource_path] = slot
	set_process(true)


func _collect_completed_requests() -> void:
	for path in _in_flight.keys():
		var status := ResourceLoader.load_threaded_get_status(path)
		if status == ResourceLoader.THREAD_LOAD_LOADED:
			_ready_queue.append({
				"resource": ResourceLoader.load_threaded_get(path),
				"slot": _in_flight[path],
			})
			_in_flight.erase(path)
		elif (
			status == ResourceLoader.THREAD_LOAD_FAILED
			or status == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE
		):
			var slot: LazyCardSlot = _in_flight[path]
			slot.mark_failed()
			_in_flight.erase(path)
			card_resource_failed.emit(path)


func _deliver_ready_resources() -> void:
	var started_at := Time.get_ticks_usec()
	var delivered := 0
	while not _ready_queue.is_empty():
		if delivered > 0 and Time.get_ticks_usec() - started_at >= HYDRATION_FRAME_BUDGET_USEC:
			break
		var entry: Dictionary = _ready_queue.pop_front()
		var slot: LazyCardSlot = entry["slot"]
		card_resource_ready.emit(entry["resource"], slot)
		slot.mark_hydrated()
		delivered += 1


func _is_requested(slot: LazyCardSlot) -> bool:
	return (
		slot == null
		or slot.hydrated
		or slot.failed
		or _in_flight.has(slot.resource_path)
		or _is_queued(slot)
		or slot in _forced_queue
	)


func _is_queued(slot: LazyCardSlot) -> bool:
	for entry in _ready_queue:
		if entry["slot"] == slot:
			return true
	return false
