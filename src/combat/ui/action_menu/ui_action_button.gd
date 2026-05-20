## A button representing a single [BattlerAction], shown in the player's [UIActionMenu].
class_name UIActionButton extends TextureButton

## Setup the button's icon and label to match a given [BattlerAction].
var action: BattlerAction:
	set(value):
		action = value
		
		if not is_inside_tree():
			await ready
		
		_icon.texture = action.icon
		_name_label.text = action.name
		
		# Prevent truncating so the full text is always visible
		_name_label.clip_text = false
		if "text_overrun_behavior" in _name_label:
			_name_label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
		
		await get_tree().process_frame
		
		# =========================================================
		# FORCE WIDE BUTTON TO PREVENT ICON OVERLAP
		# 580px is massive and guarantees the text won't push the icon
		# =========================================================
		var forced_width = 860 
		var forced_height = 60
		
		custom_minimum_size = Vector2(forced_width, forced_height)
		size = Vector2(forced_width, forced_height)
		
		if has_node("MarginContainer"):
			var mc = $MarginContainer
			mc.custom_minimum_size = Vector2(forced_width, forced_height)
			mc.size = Vector2(forced_width, forced_height)
			
			if mc.has_node("Items"):
				var items = mc.get_node("Items")
				items.custom_minimum_size = Vector2(forced_width - 20, forced_height)
				items.size = Vector2(forced_width - 20, forced_height)

@onready var _icon: = $MarginContainer/Items/Icon
@onready var _name_label: = $MarginContainer/Items/Name

func _ready() -> void:
	pressed.connect(release_focus)
