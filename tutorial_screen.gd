extends CanvasLayer

# --- Drag and drop your ACTUAL GAME LEVEL here in the Inspector! ---
@export var actual_game_scene: PackedScene

var ui_root: Control
var overlay_rect: ColorRect
var screen_center: CenterContainer
var popup_panel: Panel

var title_label: Label
var body_label: RichTextLabel
var next_button: Button

var current_page: int = 0

# --- The 3 Tutorial Forms ---
var tutorial_pages = [
	{
		"title": "Welcome to CodeQuest!",
		"body": "[center]\n\nYour journey begins here. \n\nYour objective is to explore the world, encounter rogue bugs and enemies, and use your knowledge of [color=#8b0000]Object-Oriented Programming[/color] to defeat them.\n\nAre you ready to prove your coding skills?[/center]"
	},
	{
		"title": "Combat Mechanics",
		"body": "[center]\n\nBattles are Turn-Based.\n\nEvery time you win, the enemies permanently gain [color=#8b0000]+6% Max HP, +0.7 Attack, and +2% Hit Chance[/color].\n\nYour characters will also level up, gaining [color=#006400]+10 Max HP and +2 Attack[/color] per victory to help you survive the scaling difficulty![/center]"
	},
	{
		"title": "Controls & Rules",
		"body": "[center]\n\n[color=#311d13]1. USE YOUR MOUSE[/color] to click on your attacks and navigate menus.\n\n[color=#311d13]2. READ CAREFULLY.[/color] Pay attention to the skill descriptions and the lessons shown in combat.\n\n[color=#311d13]3. THE FINAL EXAM.[/color] Every 6th battle you win triggers a massive OOP Quiz. You must score at least 18/30 to officially win![/center]"
	}
]

func _ready():
	for child in get_children():
		child.free()
		
	_build_ui_nodes()
	_setup_ui_styles()
	_setup_interactivity()
	
	get_viewport().size_changed.connect(_on_viewport_size_changed)
	_on_viewport_size_changed()
	
	popup_panel.modulate.a = 0.0
	popup_panel.scale = Vector2(0.8, 0.8)
	
	_load_page(0)
	_animate_entrance()

func _on_viewport_size_changed():
	var vp_size = get_viewport().get_visible_rect().size
	if is_instance_valid(ui_root):
		ui_root.size = vp_size
		ui_root.position = Vector2.ZERO

func _build_ui_nodes():
	ui_root = Control.new()
	add_child(ui_root)
	ui_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	
	# --- DARK OVERLAY BACKGROUND ---
	overlay_rect = ColorRect.new()
	ui_root.add_child(overlay_rect)
	overlay_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	
	screen_center = CenterContainer.new()
	ui_root.add_child(screen_center)
	screen_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	
	# --- MAIN PANEL ---
	popup_panel = Panel.new()
	screen_center.add_child(popup_panel)
	popup_panel.custom_minimum_size = Vector2(900, 600) 
	popup_panel.pivot_offset = Vector2(450, 300) 
	
	var margin_container = MarginContainer.new()
	popup_panel.add_child(margin_container)
	margin_container.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin_container.add_theme_constant_override("margin_top", 40)
	margin_container.add_theme_constant_override("margin_bottom", 40)
	margin_container.add_theme_constant_override("margin_left", 60)
	margin_container.add_theme_constant_override("margin_right", 60)
	
	var main_vbox = VBoxContainer.new()
	margin_container.add_child(main_vbox)
	main_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	main_vbox.add_theme_constant_override("separation", 30)
	
	# --- TITLE ---
	title_label = Label.new()
	main_vbox.add_child(title_label)
	title_label.custom_minimum_size = Vector2(780, 60)
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	
	# --- BODY TEXT ---
	body_label = RichTextLabel.new()
	main_vbox.add_child(body_label)
	body_label.custom_minimum_size = Vector2(780, 280)
	body_label.bbcode_enabled = true
	body_label.scroll_active = false
	
	var spacer = Control.new()
	spacer.custom_minimum_size = Vector2(0, 10)
	main_vbox.add_child(spacer)
	
	# --- NEXT / START BUTTON ---
	next_button = Button.new()
	main_vbox.add_child(next_button)

func _setup_ui_styles():
	overlay_rect.color = Color("#0a0604ee") # Very dark tint to focus entirely on mechanics
	
	var panel_style = StyleBoxFlat.new()
	panel_style.bg_color = Color("#e8dac4") # Exact beige from login screen
	panel_style.border_color = Color("#311d13") # Thick dark brown border
	panel_style.border_width_bottom = 14
	panel_style.border_width_top = 14
	panel_style.border_width_left = 14
	panel_style.border_width_right = 14
	panel_style.corner_radius_top_left = 28
	panel_style.corner_radius_top_right = 28
	panel_style.corner_radius_bottom_left = 28
	panel_style.corner_radius_bottom_right = 28
	panel_style.shadow_color = Color("#000000aa")
	panel_style.shadow_size = 50
	popup_panel.add_theme_stylebox_override("panel", panel_style)
	
	title_label.add_theme_color_override("font_color", Color("#311d13"))
	title_label.add_theme_font_size_override("font_size", 52)
	title_label.add_theme_constant_override("outline_size", 4)
	title_label.add_theme_color_override("font_outline_color", Color("#f1e6d3"))
	
	body_label.add_theme_color_override("default_color", Color("#4b3629"))
	body_label.add_theme_font_size_override("normal_font_size", 32)
	body_label.add_theme_font_size_override("bold_font_size", 34)
	
	var btn_style_normal = StyleBoxFlat.new()
	btn_style_normal.bg_color = Color("#4b3629") 
	btn_style_normal.border_color = Color("#2e1c15") 
	btn_style_normal.border_width_bottom = 8
	btn_style_normal.border_width_top = 4
	btn_style_normal.border_width_left = 4
	btn_style_normal.border_width_right = 4
	btn_style_normal.corner_radius_top_left = 16
	btn_style_normal.corner_radius_top_right = 16
	btn_style_normal.corner_radius_bottom_left = 16
	btn_style_normal.corner_radius_bottom_right = 16
	
	var btn_style_hover = btn_style_normal.duplicate()
	btn_style_hover.bg_color = Color("#5e4536") 
	
	var btn_style_pressed = btn_style_normal.duplicate()
	btn_style_pressed.bg_color = Color("#312117") 
	btn_style_pressed.border_width_bottom = 2
	btn_style_pressed.border_width_top = 10
	
	next_button.add_theme_stylebox_override("normal", btn_style_normal)
	next_button.add_theme_stylebox_override("hover", btn_style_hover)
	next_button.add_theme_stylebox_override("pressed", btn_style_pressed)
	next_button.add_theme_color_override("font_color", Color("#f1e6d3"))
	next_button.add_theme_font_size_override("font_size", 42) 
	next_button.custom_minimum_size = Vector2(500, 90) 
	next_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	next_button.pivot_offset = Vector2(250, 45)

func _setup_interactivity():
	next_button.mouse_entered.connect(_on_button_hovered.bind(next_button))
	next_button.mouse_exited.connect(_on_button_exited.bind(next_button))
	next_button.button_down.connect(_on_button_down.bind(next_button))
	next_button.button_up.connect(_on_button_up.bind(next_button))
	next_button.pressed.connect(_on_next_pressed)

func _animate_entrance():
	var tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(popup_panel, "scale", Vector2(1.0, 1.0), 0.6)
	tween.tween_property(popup_panel, "modulate:a", 1.0, 0.4)
	
	var bg_tween = create_tween()
	overlay_rect.modulate.a = 0.0
	bg_tween.tween_property(overlay_rect, "modulate:a", 1.0, 0.5)

func _load_page(index: int):
	if index < 0 or index >= tutorial_pages.size():
		return
		
	# Text fade transition
	var tween = create_tween().set_parallel(true)
	tween.tween_property(title_label, "modulate:a", 0.0, 0.15)
	tween.tween_property(body_label, "modulate:a", 0.0, 0.15)
	await tween.finished
	
	title_label.text = tutorial_pages[index]["title"]
	body_label.text = tutorial_pages[index]["body"]
	
	if index == tutorial_pages.size() - 1:
		next_button.text = "Start Game"
		# Make the final button pop by turning it green/different style if desired, or keep it consistent
	else:
		next_button.text = "Next >"
		
	var in_tween = create_tween().set_parallel(true)
	in_tween.tween_property(title_label, "modulate:a", 1.0, 0.2)
	in_tween.tween_property(body_label, "modulate:a", 1.0, 0.2)

func _on_next_pressed():
	current_page += 1
	
	if current_page < tutorial_pages.size():
		_load_page(current_page)
	else:
		_start_actual_game()

func _start_actual_game():
	next_button.disabled = true
	
	var out_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	out_tween.tween_property(popup_panel, "scale", Vector2(0.8, 0.8), 0.3)
	out_tween.tween_property(popup_panel, "modulate:a", 0.0, 0.3)
	out_tween.tween_property(overlay_rect, "modulate:a", 0.0, 0.4)
	
	await out_tween.finished
	
	if actual_game_scene:
		get_tree().change_scene_to_packed(actual_game_scene)
	else:
		title_label.text = "Error"
		body_label.text = "[center]No actual game scene assigned in the Inspector![/center]"
		popup_panel.modulate.a = 1.0
		popup_panel.scale = Vector2(1.0, 1.0)
		next_button.disabled = false

# --- BUTTON ANIMATIONS ---
func _on_button_hovered(btn: Button):
	var tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(btn, "scale", Vector2(1.03, 1.03), 0.1)

func _on_button_exited(btn: Button):
	var tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(btn, "scale", Vector2(1.0, 1.0), 0.1)

func _on_button_down(btn: Button):
	var tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(btn, "scale", Vector2(0.96, 0.96), 0.05)

func _on_button_up(btn: Button):
	var tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(btn, "scale", Vector2(1.03, 1.03), 0.1)
