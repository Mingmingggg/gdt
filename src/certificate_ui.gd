extends ColorRect

var certificate_built = false

func _process(_delta: float) -> void:
	# Wait until the ending animation makes this black screen visible
	if visible and modulate.a > 0.5 and not certificate_built:
		certificate_built = true
		_build_diploma_ui()

# ====================================================================
# --- DEEP MEMORY SCANNER: FINDS THE LOGIN NAME ANYWHERE IN RAM ---
# ====================================================================
func _find_player_name_in_tree(node: Node) -> String:
	# List of common variable names you might have used in your login script
	var possible_props = ["player_name", "username", "current_player_username", "logged_in_user", "login_name"]
	
	for prop in possible_props:
		if node.get(prop) != null and str(node.get(prop)).strip_edges() != "":
			return str(node.get(prop))
			
	# Recursively search all children (this searches Autoloads, Globals, and current scenes)
	for child in node.get_children():
		var found = _find_player_name_in_tree(child)
		if found != "":
			return found
			
	return ""

func _get_exact_player_name() -> String:
	# 1. First, deploy the Deep Memory Scanner
	var memory_name = _find_player_name_in_tree(get_tree().root)
	if memory_name != "":
		return memory_name

	# 2. Check local save files just in case it was saved to the hard drive
	var possible_save_files = ["user://save.json", "user://login.json", "user://session.json", "user://user_data.json"]
	for path in possible_save_files:
		if FileAccess.file_exists(path):
			var file = FileAccess.open(path, FileAccess.READ)
			var data = JSON.parse_string(file.get_as_text())
			if data and typeof(data) == TYPE_DICTIONARY:
				if data.has("username") and str(data["username"]) != "": return str(data["username"])
				if data.has("player_name") and str(data["player_name"]) != "": return str(data["player_name"])

	# 3. Ultimate Fallback (If no login name was ever stored)
	return "MASTER CODER"

# ====================================================================
# --- UI BUILDER: MASSIVE SCALE ---
# ====================================================================
func _build_diploma_ui() -> void:
	# 1. Hide the boring default "THANK YOU FOR PLAYING" text
	var old_text = get_node_or_null("VBoxContainer")
	if old_text:
		old_text.hide()

	# 2. Get the exact name using the Deep Scanner
	var player_name = _get_exact_player_name()

	# 3. Create the Main Layout Container (Expanded to extreme edges)
	var margin = MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_bottom", 10)
	margin.add_theme_constant_override("margin_left", 15)
	margin.add_theme_constant_override("margin_right", 15)
	add_child(margin)

	var main_vbox = VBoxContainer.new()
	main_vbox.add_theme_constant_override("separation", 15)
	main_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	margin.add_child(main_vbox)

	# ====================================================================
	# --- TOP: BACK TO MAIN MENU BUTTON ---
	# ====================================================================
	var btn_normal = StyleBoxFlat.new()
	btn_normal.bg_color = Color("#4a3525")
	btn_normal.corner_radius_top_left = 8
	btn_normal.corner_radius_top_right = 8
	btn_normal.corner_radius_bottom_left = 8
	btn_normal.corner_radius_bottom_right = 8

	var btn_hover = btn_normal.duplicate()
	btn_hover.bg_color = Color("#6b4c3a")

	var back_btn = Button.new()
	back_btn.text = "Back to Main Menu"
	back_btn.custom_minimum_size = Vector2(450, 75)
	back_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	back_btn.add_theme_stylebox_override("normal", btn_normal)
	back_btn.add_theme_stylebox_override("hover", btn_hover)
	back_btn.add_theme_stylebox_override("pressed", btn_normal)
	back_btn.add_theme_font_size_override("font_size", 42)
	back_btn.add_theme_color_override("font_color", Color("#f0e6d2"))
	main_vbox.add_child(back_btn)

	# ====================================================================
	# --- BOTTOM: THE MASSIVE DIPLOMA CERTIFICATE ---
	# ====================================================================
	var diploma_panel = PanelContainer.new()
	diploma_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	diploma_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	
	var d_style = StyleBoxFlat.new()
	d_style.bg_color = Color("#f4eadd") # Parchment paper color
	d_style.border_color = Color("#d4af37") # Gold border
	d_style.border_width_left = 24
	d_style.border_width_right = 24
	d_style.border_width_top = 24
	d_style.border_width_bottom = 24
	d_style.corner_radius_top_left = 8
	d_style.corner_radius_top_right = 8
	d_style.corner_radius_bottom_left = 8
	d_style.corner_radius_bottom_right = 8
	d_style.content_margin_left = 20
	d_style.content_margin_right = 20
	d_style.content_margin_top = 10
	d_style.content_margin_bottom = 10
	diploma_panel.add_theme_stylebox_override("panel", d_style)
	main_vbox.add_child(diploma_panel)

	var d_vbox = VBoxContainer.new()
	d_vbox.add_theme_constant_override("separation", 35) # Much larger separation
	d_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	diploma_panel.add_child(d_vbox)

	# GIGANTIC FONTS APPLIED BELOW:
	var title_lbl = Label.new()
	title_lbl.text = "CERTIFICATE OF GRADUATION"
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_lbl.add_theme_font_size_override("font_size", 90)
	title_lbl.add_theme_color_override("font_color", Color("#4a3525"))
	d_vbox.add_child(title_lbl)

	var sub_lbl = Label.new()
	sub_lbl.text = "This certifies that"
	sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub_lbl.add_theme_font_size_override("font_size", 50) 
	sub_lbl.add_theme_color_override("font_color", Color("#8c7361"))
	d_vbox.add_child(sub_lbl)

	# MASSIVE DYNAMIC PLAYER NAME 
	var name_lbl = Label.new()
	name_lbl.text = player_name.to_upper()
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_lbl.add_theme_font_size_override("font_size", 180) # Significantly larger
	name_lbl.add_theme_color_override("font_color", Color("#d4af37")) # Gold Text
	name_lbl.add_theme_constant_override("outline_size", 12)
	name_lbl.add_theme_color_override("font_outline_color", Color("#4a3525"))
	d_vbox.add_child(name_lbl)

	# BIGGER WORD-WRAPPED DESCRIPTION
	var desc_lbl = Label.new()
	desc_lbl.text = "has successfully eliminated all bugs,\nmastered the concepts of Encapsulation, Inheritance,\nPolymorphism, and Abstraction, and is hereby awarded the title of:"
	desc_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_lbl.custom_minimum_size = Vector2(1200, 0) # Expanded text wrap boundaries
	desc_lbl.add_theme_font_size_override("font_size", 50) 
	desc_lbl.add_theme_color_override("font_color", Color("#8c7361"))
	d_vbox.add_child(desc_lbl)

	var master_lbl = Label.new()
	master_lbl.text = "MASTER OF OOP"
	master_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	master_lbl.add_theme_font_size_override("font_size", 110)
	master_lbl.add_theme_color_override("font_color", Color("#4a3525"))
	d_vbox.add_child(master_lbl)

	# ====================================================================
	# --- BUTTON CLICK LOGIC ---
	# ====================================================================
	back_btn.pressed.connect(func():
		if Music:
			if Music.has_method("stop"):
				Music.stop()
			else:
				Music.play(null)
		
		var main_scene_path = ProjectSettings.get_setting("application/run/main_scene")
		var menu_scene = load(main_scene_path).instantiate()
		
		var current = get_tree().current_scene
		if current:
			current.queue_free()
			
		get_tree().root.add_child(menu_scene)
		get_tree().current_scene = menu_scene
		
		# Send the player name back to the main menu so it stays logged in!
		if menu_scene.has_method("show_main_menu"):
			menu_scene.current_player_username = player_name
			if menu_scene.get("login_container"):
				menu_scene.login_container.hide()
				menu_scene.popup_panel.custom_minimum_size = Vector2(1200, 1000)
			
			menu_scene.show_main_menu() 
	)
