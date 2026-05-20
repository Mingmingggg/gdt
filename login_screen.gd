extends CanvasLayer

signal login_successful(username)
signal signup_successful(username)

# --- Drag and drop your actual Game Scene here in the Godot Inspector! ---
@export var main_game_scene: PackedScene

# --- UI Elements ---
var ui_root: Control
var background_tex: TextureRect
var overlay_rect: ColorRect
var screen_center: CenterContainer
var popup_panel: PanelContainer 
var logo_rect: TextureRect
var status_label: Label
var bg_music_player: AudioStreamPlayer
var click_sound_player: AudioStreamPlayer 
var type_sound_player: AudioStreamPlayer

# --- Containers ---
var main_vbox: VBoxContainer
var login_container: VBoxContainer
var signup_container: VBoxContainer
var main_menu_container: VBoxContainer
var tutorial_container: VBoxContainer
var profile_container: VBoxContainer
var settings_container: VBoxContainer
var modules_container: VBoxContainer

# --- Inputs & Buttons ---
var login_username_input: LineEdit
var login_password_input: LineEdit
var login_button: Button
var go_to_signup_button: Button

var signup_username_input: LineEdit
var signup_password_input: LineEdit
var signup_confirm_input: LineEdit
var signup_button: Button
var go_to_login_button: Button

var adventure_button: Button
var modules_button: Button
var about_button: Button
var profile_button: Button 
var settings_button: Button
var logout_button: Button

var brightness_slider: HSlider
var volume_slider: HSlider
var settings_back_button: Button

var profile_current_name_label: Label
var profile_username_input: LineEdit
var profile_password_input: LineEdit
var profile_save_button: Button
var profile_back_button: Button

var tutorial_title: Label
var tutorial_body: RichTextLabel
var tutorial_ready_label: Label
var tutorial_next_button: Button
var current_tutorial_page: int = 0

var modules_back_button: Button
var module_buttons: Array[Button] = [] 

var http_request: HTTPRequest
var is_login_mode = true
var current_player_username = ""
var _panel_size_tween: Tween

# --- API ---
var api_url = "http://127.0.0.1/game_api/"

# --- Sizes ---
const LOGIN_PANEL_SIZE = Vector2(900, 850)
const MENU_PANEL_SIZE = Vector2(1100, 900) 
const TUTORIAL_PANEL_SIZE = Vector2(1300, 1000)
const SMALL_PANEL_SIZE = Vector2(950, 800)
const MODULES_PANEL_SIZE = Vector2(1050, 1000) 

var tutorial_pages = [
	{
		"title": "1. Welcome to CodeQuest!",
		"body": "[center]\nYour journey into the digital world begins here.\n\nCodeQuest is a full RPG adventure combining [color=#8b0000]Questing[/color] and [color=#8b0000]Strategic Combat[/color].\n\nYour ultimate objective is to explore the world, complete quests, and fully master Object-Oriented Programming to beat the game![/center]"
	},
	{
		"title": "2. Exploration & Quests",
		"body": "[center]\nYou cannot win by fighting alone.\n\nYou must travel the map to [color=#311d13]encounter NPCs[/color] and talk to them to gather vital clues. \n\nFind hidden chests to [color=#006400]get items[/color], solve puzzles to [color=#006400]unlock new areas[/color], and piece together the story to progress.[/center]"
	},
	{
		"title": "3. Game Controls",
		"body": "[center]\n[color=#311d13]W, A, S, D / Arrows[/color] : Move your character around the world.\n[color=#311d13]SPACE or E[/color] : Interact with NPCs, pick up items, and read signs.\n[color=#311d13]LEFT CLICK[/color] : Select attacks in combat and navigate menus.\n\nExplore, fight, and save the system![/center]"
	}
]

# --- UPDATED Document Data: Now pointing to PDF files! ---
const DOCS_DIR = "res://assets/docs/"
var oop_modules = [
	{"title": "Module 1: Basic Java OOP Concepts", "file": "module1.pdf", "color": "#3d2b1f"}, # Darkest
	{"title": "Module 2: Java Constructor", "file": "module2.pdf", "color": "#4b3629"},
	{"title": "Module 3: Encapsulation", "file": "module3.pdf", "color": "#5e4536"},
	{"title": "Module 4-5: Inheritance & Polymorphism", "file": "module4.pdf", "color": "#7a5c48"},
	{"title": "Module 6: Abstraction", "file": "module5.pdf", "color": "#947661"} # Lightest
]

func _ready():
	for child in get_children(): 
		child.free()
		
	_setup_global_audio_and_video()
	_setup_audio()
	_build_ui_nodes()
	_setup_ui_styles()
	_setup_interactivity()
	_connect_signals()
	
	get_viewport().size_changed.connect(_on_viewport_size_changed)
	_on_viewport_size_changed()
	
	popup_panel.modulate.a = 0.0
	popup_panel.scale = Vector2(0.8, 0.8)
	
	show_login(true) 
	_animate_entrance()

func _setup_global_audio_and_video():
	if not get_tree().root.has_node("BrightnessOverlay"):
		var b_mod = CanvasModulate.new()
		b_mod.name = "BrightnessOverlay"
		b_mod.color = Color(1, 1, 1)
		get_tree().root.add_child.call_deferred(b_mod)

func _setup_audio():
	bg_music_player = AudioStreamPlayer.new()
	bg_music_player.bus = "Master" 
	add_child(bg_music_player)
	
	var music_path = "res://assets/music/intro.mp3"
	if ResourceLoader.exists(music_path):
		bg_music_player.stream = load(music_path)
		bg_music_player.finished.connect(func(): bg_music_player.play())
		bg_music_player.play()

	click_sound_player = AudioStreamPlayer.new()
	click_sound_player.bus = "Master"
	add_child(click_sound_player)
	
	var click_path = "res://assets/music/click.mp3"
	if ResourceLoader.exists(click_path):
		click_sound_player.stream = load(click_path)

	type_sound_player = AudioStreamPlayer.new()
	type_sound_player.bus = "Master"
	add_child(type_sound_player)
	
	var type_path = "res://assets/music/type.mp3"
	if ResourceLoader.exists(type_path):
		type_sound_player.stream = load(type_path)

func _play_click_sound():
	if click_sound_player and click_sound_player.stream:
		click_sound_player.play()

func _play_type_sound():
	if type_sound_player and type_sound_player.stream:
		type_sound_player.play()

func _on_viewport_size_changed():
	if is_instance_valid(ui_root):
		ui_root.size = get_viewport().get_visible_rect().size

func _build_ui_nodes():
	ui_root = Control.new()
	add_child(ui_root)
	ui_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	
	background_tex = TextureRect.new()
	ui_root.add_child(background_tex)
	background_tex.set_anchors_preset(Control.PRESET_FULL_RECT)
	background_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	if ResourceLoader.exists("res://assets/background/1.png"):
		background_tex.texture = load("res://assets/background/1.png")
		
	overlay_rect = ColorRect.new()
	ui_root.add_child(overlay_rect)
	overlay_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	
	screen_center = CenterContainer.new()
	ui_root.add_child(screen_center)
	screen_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	
	popup_panel = PanelContainer.new()
	screen_center.add_child(popup_panel)
	popup_panel.custom_minimum_size = LOGIN_PANEL_SIZE
	
	main_vbox = VBoxContainer.new()
	popup_panel.add_child(main_vbox)
	main_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	main_vbox.add_theme_constant_override("separation", 20)
	
	logo_rect = TextureRect.new()
	main_vbox.add_child(logo_rect)
	logo_rect.custom_minimum_size = Vector2(400, 200) 
	logo_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if ResourceLoader.exists("res://assets/logo.png"): 
		logo_rect.texture = load("res://assets/logo.png")
	
	status_label = Label.new()
	main_vbox.add_child(status_label)
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_label.custom_minimum_size = Vector2(800, 0) 

	# --- LOGIN ---
	login_container = VBoxContainer.new()
	main_vbox.add_child(login_container)
	login_container.add_theme_constant_override("separation", 20)
	login_username_input = _create_input("Username", login_container)
	login_password_input = _create_input("Password", login_container, true)
	_create_spacer(15, login_container)
	login_button = _create_wide_button("Login", login_container)
	go_to_signup_button = _create_link_button("Don't have an account? Register", login_container)
	
	# --- SIGNUP ---
	signup_container = VBoxContainer.new()
	main_vbox.add_child(signup_container)
	signup_container.add_theme_constant_override("separation", 20)
	signup_container.hide()
	signup_username_input = _create_input("Username", signup_container)
	signup_password_input = _create_input("Password", signup_container, true)
	signup_confirm_input = _create_input("Confirm Password", signup_container, true)
	_create_spacer(15, signup_container)
	signup_button = _create_wide_button("Register", signup_container)
	go_to_login_button = _create_link_button("Already have an account? Login", signup_container)
	
	# --- MAIN MENU ---
	main_menu_container = VBoxContainer.new()
	main_vbox.add_child(main_menu_container)
	main_menu_container.hide()
	
	var menu_top_row = HBoxContainer.new()
	menu_top_row.alignment = BoxContainer.ALIGNMENT_CENTER
	menu_top_row.add_theme_constant_override("separation", 20)
	main_menu_container.add_child(menu_top_row)
	
	adventure_button = _create_menu_button("Adventure\nGame", menu_top_row)
	modules_button = _create_menu_button("OOP\nModules", menu_top_row)
	about_button = _create_menu_button("About\nGame", menu_top_row)
	
	var bottom_menu_grid = GridContainer.new()
	bottom_menu_grid.columns = 2
	bottom_menu_grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	bottom_menu_grid.add_theme_constant_override("h_separation", 20)
	bottom_menu_grid.add_theme_constant_override("v_separation", 20)
	main_menu_container.add_child(bottom_menu_grid)
	
	profile_button = _create_wide_button("Player Profile", bottom_menu_grid)
	profile_button.custom_minimum_size = Vector2(400, 100)
	settings_button = _create_wide_button("Settings", bottom_menu_grid)
	settings_button.custom_minimum_size = Vector2(400, 100)
	
	_create_spacer(15, main_menu_container)
	logout_button = _create_red_button("Logout", main_menu_container)

	# --- PROFILE ---
	profile_container = VBoxContainer.new()
	main_vbox.add_child(profile_container)
	profile_container.alignment = BoxContainer.ALIGNMENT_CENTER
	profile_container.add_theme_constant_override("separation", 20)
	profile_container.hide()
	
	profile_current_name_label = _create_label("Edit Player Name:", profile_container)
	profile_username_input = _create_input("New Username", profile_container)
	profile_password_input = _create_input("New Password (Optional)", profile_container, true)
	_create_spacer(15, profile_container)
	profile_save_button = _create_wide_button("Save Changes", profile_container)
	profile_back_button = _create_wide_button("Back to Menu", profile_container)

	# --- SETTINGS ---
	settings_container = VBoxContainer.new()
	main_vbox.add_child(settings_container)
	settings_container.alignment = BoxContainer.ALIGNMENT_CENTER
	settings_container.add_theme_constant_override("separation", 20)
	settings_container.hide()
	
	_create_label("Brightness", settings_container)
	brightness_slider = HSlider.new()
	brightness_slider.min_value = 0.2; brightness_slider.max_value = 1.5; brightness_slider.value = 1.0
	brightness_slider.custom_minimum_size = Vector2(600, 50)
	settings_container.add_child(brightness_slider)
	
	_create_spacer(20, settings_container)
	
	_create_label("Master Volume", settings_container)
	volume_slider = HSlider.new()
	volume_slider.min_value = 0.0; volume_slider.max_value = 1.0; volume_slider.value = 0.8; volume_slider.step = 0.05
	volume_slider.custom_minimum_size = Vector2(600, 50)
	settings_container.add_child(volume_slider)
	
	_create_spacer(20, settings_container)
	settings_back_button = _create_wide_button("Back to Menu", settings_container)

	# --- TUTORIAL ---
	tutorial_container = VBoxContainer.new()
	main_vbox.add_child(tutorial_container)
	tutorial_container.alignment = BoxContainer.ALIGNMENT_CENTER
	tutorial_container.add_theme_constant_override("separation", 25)
	tutorial_container.hide()
	
	tutorial_title = _create_label("Tutorial", tutorial_container)
	tutorial_title.add_theme_font_size_override("font_size", 64) 
	tutorial_body = RichTextLabel.new()
	tutorial_body.bbcode_enabled = true
	tutorial_body.custom_minimum_size = Vector2(1100, 450)
	tutorial_container.add_child(tutorial_body)
	
	tutorial_ready_label = _create_label("Are you ready?", tutorial_container)
	tutorial_next_button = _create_wide_button("Next", tutorial_container)

	# --- OOP MODULES ---
	modules_container = VBoxContainer.new()
	main_vbox.add_child(modules_container)
	modules_container.alignment = BoxContainer.ALIGNMENT_CENTER
	modules_container.add_theme_constant_override("separation", 20)
	modules_container.hide()

	module_buttons.clear()
	for mod in oop_modules:
		var btn = Button.new()
		btn.text = mod["title"]
		btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		btn.pressed.connect(self._open_document.bind(mod["file"]))
		modules_container.add_child(btn)
		module_buttons.append(btn)

	_create_spacer(15, modules_container)
	modules_back_button = _create_wide_button("Back to Menu", modules_container)

	http_request = HTTPRequest.new()
	add_child(http_request)

# --- Helper Creators ---
func _create_menu_button(txt, parent):
	var b = Button.new(); b.text = txt; b.custom_minimum_size = Vector2(280, 180); parent.add_child(b); return b
func _create_wide_button(txt, parent):
	var b = Button.new(); b.text = txt; b.custom_minimum_size = Vector2(700, 90); b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; parent.add_child(b); return b
func _create_red_button(txt, parent):
	var b = Button.new(); b.text = txt; b.custom_minimum_size = Vector2(300, 80); b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; parent.add_child(b); return b
func _create_link_button(txt, parent):
	var b = Button.new(); b.text = txt; parent.add_child(b); return b
func _create_input(txt, parent, is_secret = false):
	var i = LineEdit.new(); i.placeholder_text = txt; i.secret = is_secret; i.alignment = HORIZONTAL_ALIGNMENT_CENTER; parent.add_child(i); return i
func _create_label(txt, parent = null):
	var l = Label.new(); l.text = txt; l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; if parent: parent.add_child(l); return l
func _create_spacer(height, parent):
	var s = Control.new(); s.custom_minimum_size = Vector2(0, height); parent.add_child(s)

func _setup_ui_styles():
	overlay_rect.color = Color("#0a0604cc")
	
	var panel_style = StyleBoxFlat.new()
	panel_style.bg_color = Color("#e8dac4"); panel_style.border_color = Color("#4a3525")
	panel_style.border_width_left = 12; panel_style.border_width_top = 12; panel_style.border_width_right = 12; panel_style.border_width_bottom = 12
	panel_style.corner_radius_top_left = 24; panel_style.corner_radius_bottom_right = 24
	panel_style.shadow_color = Color("#00000088"); panel_style.shadow_size = 30
	panel_style.content_margin_left = 60
	panel_style.content_margin_right = 60
	panel_style.content_margin_top = 50
	panel_style.content_margin_bottom = 50
	popup_panel.add_theme_stylebox_override("panel", panel_style)
	
	status_label.add_theme_color_override("font_color", Color("#8b0000"))
	status_label.add_theme_font_size_override("font_size", 32)
	
	var input_style = StyleBoxFlat.new()
	input_style.bg_color = Color("#f1e6d3"); input_style.border_color = Color("#886341")
	input_style.border_width_bottom = 4; input_style.border_width_top = 4; input_style.border_width_left = 4; input_style.border_width_right = 4
	input_style.corner_radius_top_left = 8; input_style.corner_radius_bottom_right = 8
	input_style.content_margin_left = 30; input_style.content_margin_right = 30
	
	for input in [login_username_input, login_password_input, signup_username_input, signup_password_input, signup_confirm_input, profile_username_input, profile_password_input]:
		input.add_theme_stylebox_override("normal", input_style)
		input.add_theme_stylebox_override("focus", input_style)
		input.add_theme_color_override("font_color", Color("#4b3629"))
		input.add_theme_color_override("font_placeholder_color", Color("#a8947f"))
		input.add_theme_font_size_override("font_size", 36)
		input.custom_minimum_size = Vector2(700, 80)
		input.pivot_offset = Vector2(350, 40)
	
	var btn_style_normal = StyleBoxFlat.new()
	btn_style_normal.bg_color = Color("#4b3629"); btn_style_normal.border_color = Color("#2e1c15")
	btn_style_normal.border_width_bottom = 6; btn_style_normal.border_width_top = 3; btn_style_normal.border_width_left = 3; btn_style_normal.border_width_right = 3
	btn_style_normal.corner_radius_top_left = 12; btn_style_normal.corner_radius_bottom_right = 12
	
	var btn_style_hover = btn_style_normal.duplicate(); btn_style_hover.bg_color = Color("#5e4536")
	var btn_style_pressed = btn_style_normal.duplicate(); btn_style_pressed.bg_color = Color("#312117")
	btn_style_pressed.border_width_bottom = 2; btn_style_pressed.border_width_top = 7
	
	var all_standard_buttons = [login_button, signup_button, profile_save_button, profile_back_button, settings_back_button, modules_back_button, adventure_button, modules_button, about_button, profile_button, settings_button, tutorial_next_button]
	for btn in all_standard_buttons:
		btn.add_theme_stylebox_override("normal", btn_style_normal)
		btn.add_theme_stylebox_override("hover", btn_style_hover)
		btn.add_theme_stylebox_override("pressed", btn_style_pressed)
		btn.add_theme_color_override("font_color", Color("#f1e6d3"))
		btn.add_theme_font_size_override("font_size", 42)
		if btn.custom_minimum_size == Vector2.ZERO: btn.custom_minimum_size = Vector2(700, 90)
		btn.pivot_offset = btn.custom_minimum_size / 2.0

	# Apply Aesthetic Shaded Buttons for Modules
	for i in range(module_buttons.size()):
		var btn = module_buttons[i]
		var data = oop_modules[i]
		
		var m_style = StyleBoxFlat.new()
		m_style.bg_color = Color(data["color"])
		m_style.border_color = Color(data["color"]).darkened(0.3)
		m_style.border_width_bottom = 6; m_style.border_width_top = 3; m_style.border_width_left = 3; m_style.border_width_right = 3
		m_style.corner_radius_top_left = 12; m_style.corner_radius_bottom_right = 12
		
		var m_hover = m_style.duplicate()
		m_hover.bg_color = Color(data["color"]).lightened(0.15)
		
		btn.add_theme_stylebox_override("normal", m_style)
		btn.add_theme_stylebox_override("hover", m_hover)
		btn.add_theme_stylebox_override("pressed", m_style)
		btn.add_theme_color_override("font_color", Color("#f1e6d3"))
		btn.add_theme_font_size_override("font_size", 34)
		btn.custom_minimum_size = Vector2(800, 85)
		btn.pivot_offset = Vector2(400, 42.5)

	var red_style_normal = btn_style_normal.duplicate()
	red_style_normal.bg_color = Color("#8b0000"); red_style_normal.border_color = Color("#4a0000")
	var red_style_hover = red_style_normal.duplicate(); red_style_hover.bg_color = Color("#aa0000")
	var red_style_pressed = red_style_normal.duplicate(); red_style_pressed.bg_color = Color("#600000")
	
	logout_button.add_theme_stylebox_override("normal", red_style_normal)
	logout_button.add_theme_stylebox_override("hover", red_style_hover)
	logout_button.add_theme_stylebox_override("pressed", red_style_pressed)
	logout_button.add_theme_color_override("font_color", Color("#f1e6d3"))
	logout_button.add_theme_font_size_override("font_size", 32) 
	logout_button.pivot_offset = Vector2(150, 40)

	var link_style_normal = StyleBoxEmpty.new()
	for link_btn in [go_to_signup_button, go_to_login_button]:
		link_btn.add_theme_stylebox_override("normal", link_style_normal)
		link_btn.add_theme_stylebox_override("hover", link_style_normal)
		link_btn.add_theme_stylebox_override("pressed", link_style_normal)
		link_btn.add_theme_stylebox_override("focus", link_style_normal)
		link_btn.add_theme_color_override("font_color", Color("#886341")) 
		link_btn.add_theme_color_override("font_hover_color", Color("#4b3629")) 
		link_btn.add_theme_color_override("font_pressed_color", Color("#311d13")) 
		link_btn.add_theme_font_size_override("font_size", 28)

	for child in [profile_current_name_label] + settings_container.get_children():
		if child is Label:
			child.add_theme_color_override("font_color", Color("#4b3629"))
			child.add_theme_font_size_override("font_size", 36)

	tutorial_body.add_theme_color_override("default_color", Color("#4b3629"))
	tutorial_body.add_theme_font_size_override("normal_font_size", 46) 
	tutorial_body.add_theme_font_size_override("bold_font_size", 50) 
	tutorial_ready_label.add_theme_color_override("font_color", Color("#8b0000"))
	tutorial_ready_label.add_theme_font_size_override("font_size", 52) 

func _setup_interactivity():
	brightness_slider.value_changed.connect(_on_brightness_changed)
	volume_slider.value_changed.connect(_on_volume_changed)
	
	logo_rect.mouse_entered.connect(_on_logo_hovered)
	logo_rect.mouse_exited.connect(_on_logo_exited)

	var all_buttons = [
		login_button, signup_button, go_to_signup_button, go_to_login_button,
		adventure_button, modules_button, profile_button, about_button, 
		settings_button, logout_button, tutorial_next_button,
		profile_save_button, profile_back_button, settings_back_button, modules_back_button
	]
	all_buttons.append_array(module_buttons)
	
	for btn in all_buttons:
		btn.mouse_entered.connect(_on_button_hovered.bind(btn))
		btn.mouse_exited.connect(_on_button_exited.bind(btn))
		btn.button_down.connect(_on_button_down.bind(btn))
		btn.button_up.connect(_on_button_up.bind(btn))

	var all_inputs = [
		login_username_input, login_password_input, 
		signup_username_input, signup_password_input, signup_confirm_input,
		profile_username_input, profile_password_input
	]
	for input in all_inputs:
		input.focus_entered.connect(_on_input_focus_entered.bind(input))
		input.focus_exited.connect(_on_input_focus_exited.bind(input))
		input.text_changed.connect(_on_input_text_changed)

func _on_brightness_changed(val):
	var b_mod = get_tree().root.get_node_or_null("BrightnessOverlay")
	if b_mod: b_mod.color = Color(val, val, val)

func _on_volume_changed(val):
	var master_bus = AudioServer.get_bus_index("Master")
	if master_bus > -1: AudioServer.set_bus_volume_db(master_bus, linear_to_db(val))

func _connect_signals():
	login_button.pressed.connect(_on_login_pressed)
	go_to_signup_button.pressed.connect(show_signup.bind(false))
	signup_button.pressed.connect(_on_signup_pressed)
	go_to_login_button.pressed.connect(show_login.bind(false))
	http_request.request_completed.connect(_on_request_completed)
	
	adventure_button.pressed.connect(show_tutorial)
	profile_button.pressed.connect(show_profile)
	settings_button.pressed.connect(show_settings)
	logout_button.pressed.connect(_on_logout_pressed)
	
	modules_button.pressed.connect(show_modules) 
	about_button.pressed.connect(_show_coming_soon.bind("About CodeQuest"))
	
	profile_back_button.pressed.connect(show_main_menu)
	settings_back_button.pressed.connect(show_main_menu)
	modules_back_button.pressed.connect(show_main_menu)
	
	profile_save_button.pressed.connect(_on_profile_save_pressed)
	tutorial_next_button.pressed.connect(_on_tutorial_next)

# --- State Logic ---
func show_login(instant = false):
	logo_rect.show(); status_label.show(); status_label.text = ""
	if instant:
		signup_container.hide(); main_menu_container.hide(); profile_container.hide();
		settings_container.hide(); tutorial_container.hide(); modules_container.hide();
		login_container.show(); login_container.modulate.a = 1.0
	else:
		_transition_containers(_get_active_container(), login_container, LOGIN_PANEL_SIZE)

func show_signup(instant = false):
	logo_rect.show(); status_label.show(); status_label.text = ""
	_transition_containers(_get_active_container(), signup_container, LOGIN_PANEL_SIZE)

func show_main_menu():
	logo_rect.show(); status_label.show(); status_label.text = "Welcome, " + current_player_username + "!"
	status_label.add_theme_color_override("font_color", Color("#4b3629"))
	var active = _get_active_container()
	if active != main_menu_container:
		_transition_containers(active, main_menu_container, MENU_PANEL_SIZE)

func show_profile():
	logo_rect.hide(); status_label.text = ""
	profile_current_name_label.text = "Current Username: " + current_player_username
	profile_username_input.text = current_player_username
	profile_password_input.text = ""
	_transition_containers(_get_active_container(), profile_container, SMALL_PANEL_SIZE)

func show_settings():
	logo_rect.hide(); status_label.text = ""
	_transition_containers(_get_active_container(), settings_container, SMALL_PANEL_SIZE)

func show_modules():
	logo_rect.show(); status_label.text = "" 
	_transition_containers(_get_active_container(), modules_container, MODULES_PANEL_SIZE)

func show_tutorial():
	logo_rect.hide(); status_label.hide(); current_tutorial_page = 0
	_update_tutorial_text()
	_transition_containers(_get_active_container(), tutorial_container, TUTORIAL_PANEL_SIZE)

func _get_active_container() -> Control:
	for c in [login_container, signup_container, main_menu_container, profile_container, settings_container, tutorial_container, modules_container]:
		if c.visible: return c
	return login_container

func _open_document(file_name: String) -> void:
	var res_path = DOCS_DIR + file_name
	var user_path = "user://" + file_name
	if FileAccess.file_exists(res_path):
		var file_data = FileAccess.get_file_as_bytes(res_path)
		var user_file = FileAccess.open(user_path, FileAccess.WRITE)
		user_file.store_buffer(file_data)
		user_file.close()
		OS.shell_open(ProjectSettings.globalize_path(user_path))
	else:
		status_label.text = "Document missing! Check:\n" + res_path
		status_label.show(); _animate_error()

func _on_profile_save_pressed():
	var new_name = profile_username_input.text.strip_edges()
	if new_name == "": status_label.text = "Username cannot be empty."; _animate_error(); return
	status_label.text = "Updating..."
	_send_request({"username": current_player_username, "new_username": new_name, "new_password": profile_password_input.text, "action": "update_profile"})

func _update_tutorial_text():
	var page = tutorial_pages[current_tutorial_page]
	tutorial_title.text = page.title; tutorial_body.text = page.body
	tutorial_ready_label.visible = (current_tutorial_page == tutorial_pages.size() - 1)
	tutorial_next_button.text = "Start Game" if tutorial_ready_label.visible else "Next >"

func _on_tutorial_next():
	if current_tutorial_page < tutorial_pages.size() - 1:
		current_tutorial_page += 1; _update_tutorial_text()
	else:
		if main_game_scene:
			tutorial_next_button.disabled = true
			var out_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
			out_tween.tween_property(popup_panel, "scale", Vector2(0.8, 0.8), 0.3)
			out_tween.tween_property(popup_panel, "modulate:a", 0.0, 0.3)
			out_tween.tween_property(overlay_rect, "modulate:a", 0.0, 0.4)
			if bg_music_player and bg_music_player.playing: out_tween.tween_property(bg_music_player, "volume_db", -50.0, 0.4)
			await out_tween.finished
			get_tree().change_scene_to_packed(main_game_scene)

func _transition_containers(out_c, in_c, size):
	if out_c == in_c: return
	var alpha_tween = create_tween()
	if out_c: alpha_tween.tween_property(out_c, "modulate:a", 0.0, 0.15); alpha_tween.tween_callback(out_c.hide)
	in_c.show(); in_c.modulate.a = 0.0; alpha_tween.tween_property(in_c, "modulate:a", 1.0, 0.15)
	if _panel_size_tween: _panel_size_tween.kill()
	_panel_size_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC)
	_panel_size_tween.tween_property(popup_panel, "custom_minimum_size", size, 0.4)
	_panel_size_tween.tween_property(popup_panel, "pivot_offset", size / 2.0, 0.4)

func _animate_entrance():
	var t = create_tween().set_parallel(true)
	t.tween_property(popup_panel, "scale", Vector2(1,1), 0.5).set_trans(Tween.TRANS_BACK)
	t.tween_property(popup_panel, "modulate:a", 1.0, 0.3)

func _on_logo_hovered():
	var t = create_tween().set_parallel(true)
	t.tween_property(logo_rect, "scale", Vector2(1.1, 1.1), 0.3); t.tween_property(logo_rect, "rotation_degrees", 3.0, 0.2)

func _on_logo_exited():
	var t = create_tween().set_parallel(true)
	t.tween_property(logo_rect, "scale", Vector2(1.0, 1.0), 0.3); t.tween_property(logo_rect, "rotation_degrees", 0.0, 0.3)

func _on_button_hovered(btn: Button): create_tween().tween_property(btn, "scale", Vector2(1.03, 1.03), 0.1)
func _on_button_exited(btn: Button): create_tween().tween_property(btn, "scale", Vector2(1.0, 1.0), 0.1)
func _on_button_down(btn: Button): create_tween().tween_property(btn, "scale", Vector2(0.96, 0.96), 0.05); _play_click_sound()
func _on_button_up(btn: Button): create_tween().tween_property(btn, "scale", Vector2(1.03, 1.03), 0.1)
func _on_input_focus_entered(input: LineEdit): create_tween().tween_property(input, "scale", Vector2(1.02, 1.02), 0.15)
func _on_input_focus_exited(input: LineEdit): create_tween().tween_property(input, "scale", Vector2(1.0, 1.0), 0.15)
func _on_input_text_changed(_new_text: String): _play_type_sound()

func _animate_error():
	status_label.add_theme_color_override("font_color", Color("#8b0000")) 
	var t = create_tween(); var op = status_label.position
	t.tween_property(status_label, "position:x", op.x - 10, 0.05); t.tween_property(status_label, "position:x", op.x + 10, 0.05)
	t.tween_property(status_label, "position:x", op.x, 0.05)

func _on_logout_pressed(): current_player_username = ""; login_username_input.text = ""; login_password_input.text = ""; show_login(false)
	
func _show_coming_soon(feature_name: String):
	status_label.text = feature_name + " coming soon!"; status_label.add_theme_color_override("font_color", Color("#886341"))

func _on_login_pressed():
	var u = login_username_input.text.strip_edges(); var p = login_password_input.text
	if u == "" or p == "": status_label.text = "Fields cannot be empty."; _animate_error(); return
	status_label.text = "Logging in..."; _send_request({"username": u, "password": p, "action": "login"})

func _on_signup_pressed():
	var u = signup_username_input.text.strip_edges(); var p = signup_password_input.text; var c = signup_confirm_input.text
	if u == "" or p == "": status_label.text = "Fields cannot be empty."; _animate_error(); return
	if p != c: status_label.text = "Passwords do not match."; _animate_error(); return
	status_label.text = "Registering..."; _send_request({"username": u, "password": p, "action": "register", "full_name": u})

func _send_request(data: Dictionary):
	var q = ""; for k in data.keys(): q += k.uri_encode() + "=" + data[k].uri_encode() + "&"
	http_request.request(api_url + "login_register.php", ["Content-Type: application/x-www-form-urlencoded"], HTTPClient.METHOD_POST, q)

func _on_request_completed(_res, _code, _hdr, body):
	if _res != HTTPRequest.RESULT_SUCCESS or _code != 200: status_label.text = "Server error. XAMPP running?"; _animate_error(); return
	var resp = JSON.parse_string(body.get_string_from_utf8())
	if not resp: status_label.text = "Server PHP error."; _animate_error(); return
	if resp.get("status") == "success":
		if resp.get("action") == "update_profile":
			current_player_username = resp.get("new_username"); status_label.text = "Profile updated!"
			profile_current_name_label.text = "Current Username: " + current_player_username
			if has_node("/root/GameFlowManager"): get_node("/root/GameFlowManager").player_name = current_player_username
		elif is_login_mode:
			current_player_username = login_username_input.text; login_successful.emit(current_player_username)
			if has_node("/root/GameFlowManager"): get_node("/root/GameFlowManager").player_name = current_player_username
			show_main_menu()
		else:
			status_label.text = "Registration successful! Please login."; show_login(false)
	else:
		status_label.text = resp.get("message", "Unknown error."); _animate_error()
