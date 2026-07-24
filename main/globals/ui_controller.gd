extends Node

const MINIMUM_FONT_SIZE: int = 12
# Viewport width below this uses COMPACT layout; above uses DEFAULT (vertical) layout.
const COMPACT_THRESHOLD: float = 1700.0

static var controllers: Array[UiScaleController]

var current_style: UiEnums.UiStyle

func _ready():
	get_viewport().connect("size_changed", _on_viewport_size_changed)
	_on_viewport_size_changed() # Initial resize


func _on_viewport_size_changed():
	var viewport_size = get_viewport().size

	# 1) Decide style from threshold so scaling is not overwritten by fixed style sizes.
	if viewport_size.x < COMPACT_THRESHOLD:
		current_style = UiEnums.UiStyle.COMPACT
		for componenet in controllers:
			componenet.compact_style()
	else:
		current_style = UiEnums.UiStyle.DEFAULT
		for componenet in controllers:
			componenet.default_style()
