## Shared DI + outbound spine for content pages and chrome.
## Extends Control so packed presenter roots participate in anchors/layout
## (a Node root cannot pass parent Control anchors to Control children).
## SceneBase adds cache/lifecycle; chrome extends this directly.
class_name InjectableScene
extends Control

## Emitted when this node wants the Router to open another payload.
signal new_page_request(payload: StringName, content_id: String)
## Emitted when this node wants the ActionDispatcher to run an action.
signal action_request(action: StringName, params: Dictionary)


func _ready() -> void:
	_wire_payload_buttons()


## Fill this Control into a parent Control host (content slot / chrome host).
func fill_parent_rect() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL


func _wire_payload_buttons() -> void:
	var buttons = find_children("", "PayloadButton", true, false)
	for button in buttons:
		if not button.button_export:
			continue
		match button.handleing:
			PayloadButton.Handleing.REQUEST:
				if not button.payload_pressed.is_connected(_on_payload_button_request):
					button.payload_pressed.connect(_on_payload_button_request)
			PayloadButton.Handleing.ACTION:
				if not button.action_request.is_connected(_on_payload_button_action):
					button.action_request.connect(_on_payload_button_action)


func _on_payload_button_request(payload: StringName) -> void:
	new_page_request.emit(payload, "")


func _on_payload_button_action(action: StringName) -> void:
	action_request.emit(action, {})


func send_request(payload: StringName, content_id: String = "") -> void:
	new_page_request.emit(payload, content_id)


func send_action(action: StringName, params: Dictionary = {}) -> void:
	action_request.emit(action, params)


func initialize_dependencies(_dependencies: Dictionary) -> void:
	pass
