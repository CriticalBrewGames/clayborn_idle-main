extends Node

@export var font_multiplier: float = 1.0

func _ready():
	# 1. Scale everything already in the scene
	scale_all_fonts(get_tree().root)
	
	# 2. Listen for ANY new node added to the game tree
	get_tree().node_added.connect(_on_node_added)


func set_font_multiplier(new_multiplier: float) -> void:
	font_multiplier = new_multiplier
	# Re-scale all fonts with the new multiplier
	_rescale_all_fonts(get_tree().root)


func _rescale_all_fonts(node: Node) -> void:
	_rescale_single_node(node)
	for child in node.get_children():
		_rescale_all_fonts(child)


func _rescale_single_node(node: Node) -> void:
	if node is Label or node is Button or node is RichTextLabel or node is LineEdit or node is TextEdit:
		if not node.is_in_group("scalable_text"):
			return
		
		var font_size_keys: PackedStringArray = PackedStringArray()
		if node is RichTextLabel:
			font_size_keys = PackedStringArray([
				"normal_font_size",
				"bold_font_size",
				"italics_font_size",
				"bold_italics_font_size",
				"mono_font_size",
			])
		else:
			font_size_keys = PackedStringArray(["font_size"])
		
		for key in font_size_keys:
			var original_size: int = 0
			if node.has_meta("original_font_size_" + key):
				original_size = node.get_meta("original_font_size_" + key)
			else:
				var current_size: int = node.get_theme_font_size(key)
				if current_size <= 0:
					continue
				if node.has_theme_font_size_override(key):
					var old_multiplier = node.get_meta("last_multiplier") if node.has_meta("last_multiplier") else 1.0
					if old_multiplier > 0 and old_multiplier != 1.0:
						original_size = int(current_size / old_multiplier)
					else:
						original_size = current_size
				else:
					original_size = current_size
				node.set_meta("original_font_size_" + key, original_size)
			
			if original_size <= 0:
				continue
			
			var new_size := int(original_size * font_multiplier)
			node.add_theme_font_size_override(key, new_size)
			node.set_meta("last_multiplier", font_multiplier)
		
		if node is Label and node.label_settings != null:
			var original_size_key = "original_label_settings_font_size"
			var rescale_original_size: int = 0
			if node.has_meta(original_size_key):
				rescale_original_size = node.get_meta(original_size_key)
			else:
				var current_size = node.label_settings.font_size
				var old_multiplier = node.get_meta("last_multiplier") if node.has_meta("last_multiplier") else 1.0
				if old_multiplier > 0 and old_multiplier != 1.0:
					rescale_original_size = int(current_size / old_multiplier)
				else:
					rescale_original_size = current_size
				node.set_meta(original_size_key, rescale_original_size)
				if node.label_settings.resource_path.is_empty() or node.label_settings.resource_path.begins_with("uid://"):
					var new_label_settings = node.label_settings.duplicate()
					node.label_settings = new_label_settings
			
			if rescale_original_size > 0:
				node.label_settings.font_size = int(rescale_original_size * font_multiplier)
				node.set_meta("last_multiplier", font_multiplier)

func _on_node_added(node: Node):
	_scale_single_node.call_deferred(node)

func _scale_single_node(node: Node):
	if node is Label or node is Button or node is RichTextLabel or node is LineEdit or node is TextEdit:
		var font_size_keys: PackedStringArray = PackedStringArray()
		if node is RichTextLabel:
			font_size_keys = PackedStringArray([
				"normal_font_size",
				"bold_font_size",
				"italics_font_size",
				"bold_italics_font_size",
				"mono_font_size",
			])
		else:
			font_size_keys = PackedStringArray(["font_size"])

		if not node.is_in_group("scalable_text"):
			var smallest_size := 0
			for key in font_size_keys:
				var s: int = node.get_theme_font_size(key)
				if s > 0 and (smallest_size == 0 or s < smallest_size):
					smallest_size = s
			if node is Label and node.label_settings != null:
				var label_size: int = node.label_settings.font_size
				if label_size > 0 and (smallest_size == 0 or label_size < smallest_size):
					smallest_size = label_size
			if smallest_size > 0 and smallest_size < 20:
				node.add_to_group("scalable_text")

		if not node.is_in_group("scalable_text"):
			return

		if not node.has_meta("scaled"):
			for key in font_size_keys:
				var current_size: int = node.get_theme_font_size(key)
				if current_size <= 0:
					continue
				if not node.has_meta("original_font_size_" + key):
					node.set_meta("original_font_size_" + key, current_size)
				var new_size := int(current_size * font_multiplier)
				node.add_theme_font_size_override(key, new_size)
			
			if node is Label and node.label_settings != null:
				var original_size_key = "original_label_settings_font_size"
				var stored_original_size: int = 0
				if not node.has_meta(original_size_key):
					stored_original_size = node.label_settings.font_size
					node.set_meta(original_size_key, stored_original_size)
					var new_label_settings = node.label_settings.duplicate()
					node.label_settings = new_label_settings
				else:
					stored_original_size = node.get_meta(original_size_key)
				node.label_settings.font_size = int(stored_original_size * font_multiplier)
			
			node.set_meta("scaled", true)

func scale_all_fonts(node: Node):
	_scale_single_node(node)
	for child in node.get_children():
		scale_all_fonts(child)
