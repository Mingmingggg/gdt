extends MarginContainer
class_name UIActionDescription

@export var description: String = "":
	set(value):
		description = value
		
		if not is_inside_tree():
			await ready
			
		_description_label.text = description
		if description.is_empty():
			hide()
		else:
			show()

@onready var _description_label: Label = $CenterContainer/MarginContainer/Description

func _ready() -> void:
	if not Engine.is_editor_hint():
		hide()
		
	# --- ADDED: Lower Opacity Background for Action Name and Description Readability! ---
	var bg = ColorRect.new()
	bg.color = Color(0, 0, 0, 0.65) # 65% Black Background
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	move_child(bg, 0) # Push to the very back
		
	# ==========================================================================
	# THE ULTIMATE TEXT FIX: BIGGER FONT, TALLER BOX, NO CUTOFFS
	# ==========================================================================
	
	# 1. Force the root container to be longer horizontally AND taller vertically
	# Increased height to 180 so the bigger font never gets chopped off at the bottom!
	custom_minimum_size = Vector2(960, 180)
	
	var center_container = $CenterContainer
	if center_container:
		center_container.custom_minimum_size = Vector2(960, 180)

	var margin_container = $CenterContainer/MarginContainer
	if margin_container:
		margin_container.custom_minimum_size = Vector2(920, 150)
		# Add padding so the text doesn't touch the edges of the box
		margin_container.add_theme_constant_override("margin_top", 15)
		margin_container.add_theme_constant_override("margin_bottom", 15)
		margin_container.add_theme_constant_override("margin_left", 20)
		margin_container.add_theme_constant_override("margin_right", 20)

	if _description_label:
		_description_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		
		# 2. REMOVE THE LINE LIMIT SO TEXT NEVER CUTS OFF!
		_description_label.max_lines_visible = -1 
		_description_label.clip_text = false
		
		# 3. BOOST THE FONT SIZE FOR CLEARER READABILITY (Increased to 32)
		_description_label.add_theme_font_size_override("font_size", 32)
		
		_description_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_description_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		
		# Give the label itself plenty of room to stretch downwards
		_description_label.custom_minimum_size = Vector2(880, 120)
