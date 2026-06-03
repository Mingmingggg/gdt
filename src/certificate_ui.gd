extends ColorRect

var certificate_built = false

func _process(_delta: float) -> void:
	if visible and modulate.a > 0.5 and not certificate_built:
		certificate_built = true
		_build_diploma_ui()

func _get_exact_player_name() -> String:
	# Look for the Real Name saved by the dashboard API
	if FileAccess.file_exists("user://real_name.txt"):
		var f = FileAccess.open("user://real_name.txt", FileAccess.READ)
		if f:
			var txt = f.get_as_text().strip_edges()
			f.close()
			if txt != "": return txt
			
	# Fallback to username
	if FileAccess.file_exists("user://active_user.txt"):
		var f = FileAccess.open("user://active_user.txt", FileAccess.READ)
		if f:
			var txt = f.get_as_text().strip_edges()
			f.close()
			if txt != "": return txt

	return "MASTER CODER"

func _build_diploma_ui() -> void:
	var old_text = get_node_or_null("VBoxContainer")
	if old_text:
		old_text.hide()

	var real_name = _get_exact_player_name()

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

	var diploma_panel = PanelContainer.new()
	diploma_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	diploma_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	
	var d_style = StyleBoxFlat.new()
	d_style.bg_color = Color("#f4eadd") 
	d_style.border_color = Color("#d4af37") 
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
	d_vbox.add_theme_constant_override("separation", 35)
	d_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	diploma_panel.add_child(d_vbox)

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

	var name_lbl = Label.new()
	name_lbl.text = real_name.to_upper()
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_lbl.add_theme_font_size_override("font_size", 180)
	name_lbl.add_theme_color_override("font_color", Color("#d4af37")) 
	name_lbl.add_theme_constant_override("outline_size", 12)
	name_lbl.add_theme_color_override("font_outline_color", Color("#4a3525"))
	d_vbox.add_child(name_lbl)

	var desc_lbl = Label.new()
	desc_lbl.text = "has successfully eliminated all bugs,\nmastered the concepts of Encapsulation, Inheritance,\nPolymorphism, and Abstraction, and is hereby awarded the title of:"
	desc_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_lbl.custom_minimum_size = Vector2(1200, 0)
	desc_lbl.add_theme_font_size_override("font_size", 50) 
	desc_lbl.add_theme_color_override("font_color", Color("#8c7361"))
	d_vbox.add_child(desc_lbl)

	var master_lbl = Label.new()
	master_lbl.text = "MASTER OF OOP"
	master_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	master_lbl.add_theme_font_size_override("font_size", 110)
	master_lbl.add_theme_color_override("font_color", Color("#4a3525"))
	d_vbox.add_child(master_lbl)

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
		
		if menu_scene.has_method("show_main_menu"):
			if FileAccess.file_exists("user://active_user.txt"):
				var f = FileAccess.open("user://active_user.txt", FileAccess.READ)
				if f:
					menu_scene.current_player_username = f.get_as_text().strip_edges()
					f.close()
			
			if menu_scene.get("login_container"):
				menu_scene.login_container.hide()
				menu_scene.popup_panel.custom_minimum_size = Vector2(1200, 1000)
			
			menu_scene.show_main_menu() 
	)
