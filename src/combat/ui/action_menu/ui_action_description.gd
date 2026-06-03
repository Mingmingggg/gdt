extends MarginContainer
class_name UIActionDescription

@export_group("Layout Adjustments")
@export var box_height: float = 180.0
@export var distance_from_bottom: float = 90.0

@export_group("Text Formatting")
@export var text_size: int = 18 

@export_group("Description Data")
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
			_snap_to_position_wide()

@onready var _description_label: Label = $CenterContainer/MarginContainer/Description

func _ready() -> void:
	if not Engine.is_editor_hint():
		hide()
		
	var bg = ColorRect.new()
	bg.color = Color(0, 0, 0, 0.8)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	move_child(bg, 0)
		
	top_level = true 
	
	anchor_left = 0.0
	anchor_right = 1.0
	anchor_top = 1.0
	anchor_bottom = 1.0
	
	grow_horizontal = Control.GROW_DIRECTION_BOTH
	grow_vertical = Control.GROW_DIRECTION_BEGIN
	
	offset_left = 0
	offset_right = 0
	
	if _description_label:
		_description_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_description_label.max_lines_visible = -1 
		_description_label.clip_text = false
		
		_description_label.add_theme_font_size_override("font_size", text_size)
		_description_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_description_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	_snap_to_position_wide.call_deferred()

func _snap_to_position_wide() -> void:
	if is_inside_tree():
		var viewport_size = get_viewport_rect().size
		
		custom_minimum_size = Vector2(viewport_size.x, box_height)
		size = Vector2(viewport_size.x, box_height)
		
		global_position = Vector2(0, viewport_size.y - box_height - distance_from_bottom)
		
		var center_container = $CenterContainer
		if center_container:
			center_container.custom_minimum_size = Vector2(viewport_size.x, box_height)
			center_container.size = Vector2(viewport_size.x, box_height)

		var margin_container = $CenterContainer/MarginContainer
		if margin_container:
			margin_container.custom_minimum_size = Vector2(viewport_size.x, box_height)
			margin_container.size = Vector2(viewport_size.x, box_height)
			
			margin_container.add_theme_constant_override("margin_top", 20)
			margin_container.add_theme_constant_override("margin_bottom", 20) 
			margin_container.add_theme_constant_override("margin_left", 40)
			margin_container.add_theme_constant_override("margin_right", 40)

		if _description_label:
			_description_label.custom_minimum_size = Vector2(viewport_size.x - 80, box_height - 40)
			_description_label.size = Vector2(viewport_size.x - 80, box_height - 40)
