extends CanvasLayer

signal login_successful(username)
signal signup_successful(username)

# --- Drag and drop your actual main game scene here in the Godot Inspector! ---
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
var dashboard_container: VBoxContainer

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
var dashboard_button: Button 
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

# --- ENHANCED TUTORIAL ELEMENTS ---
var tutorial_title: Label
var tutorial_page_dots: HBoxContainer
var tutorial_inner_panel: PanelContainer
var tutorial_body: RichTextLabel
var tutorial_nav_row: HBoxContainer
var tutorial_prev_button: Button
var tutorial_next_button: Button
var current_tutorial_page: int = 0
var _is_animating_tutorial: bool = false

var modules_back_button: Button
var module_buttons: Array[Button] = [] 
var dashboard_back_button: Button

var http_request: HTTPRequest
var analytics_http_request: HTTPRequest 
var silent_http: HTTPRequest # Used for checking game completion silently
var is_login_mode = true
var current_player_username = ""
var _is_game_completed = false
var _cert_node: ColorRect = null # Stores the dynamically built certificate
var _panel_size_tween: Tween

var api_url = "http://127.0.0.1/game_api/"

# ==============================================================================
# --- ORIGINAL UI PANEL BOUNDARIES PRESERVED ---
# ==============================================================================
const LOGIN_PANEL_SIZE = Vector2(900, 850)
const MENU_PANEL_SIZE = Vector2(1100, 900) 
const TUTORIAL_PANEL_SIZE = Vector2(1200, 950)
const SMALL_PANEL_SIZE = Vector2(950, 800)
const MODULES_PANEL_SIZE = Vector2(1050, 1000) 
const DASHBOARD_PANEL_SIZE = Vector2(1250, 950) 

# --- ENHANCED TUTORIAL TEXT WITH BBCODE STYLING ---
var tutorial_pages = [
	{
		"title": "Welcome to CodeQuest!",
		"body": "[center]\nYour journey into the digital world begins here.\n\nCodeQuest is a full RPG adventure combining [color=#27ae60][b]Questing[/b][/color] and [color=#c0392b][b]Strategic Combat[/b][/color].\n\nYour ultimate objective is to explore the world, complete quests, and fully master [color=#8e44ad][b]Object-Oriented Programming[/b][/color] to beat the game![/center]"
	},
	{
		"title": "Exploration & Quests",
		"body": "[center]\n[b]You cannot win by fighting alone.[/b]\n\nYou must travel the map to [color=#d35400][b]encounter NPCs[/b][/color] and talk to them to gather vital clues.\n\nFind hidden chests to [color=#2980b9][b]get items[/b][/color], solve puzzles to [color=#16a085][b]unlock new areas[/b][/color], and piece together the story to progress.[/center]"
	},
	{
		"title": "Game Controls",
		"body": "[center]\n[color=#c0392b][b]W, A, S, D / Arrows[/b][/color] : Move your character around the world.\n\n[color=#c0392b][b]SPACE or E[/b][/color] : Interact with NPCs, pick up items, and read signs.\n\n[color=#c0392b][b]LEFT CLICK[/b][/color] : Select attacks in combat and navigate menus.\n\n[b]Explore, fight, and save the system![/b][/center]"
	}
]

const DOCS_DIR = "res://assets/docs/"
var oop_modules = [
	{"title": "Module 1: Basic Java OOP Concepts", "file": "module1.pdf", "color": "#3d2b1f"},
	{"title": "Module 2: Java Constructor", "file": "module2.pdf", "color": "#4b3629"},
	{"title": "Module 3: Encapsulation", "file": "module3.pdf", "color": "#5e4536"},
	{"title": "Module 4-5: Inheritance & Polymorphism", "file": "module4.pdf", "color": "#7a5c48"},
	{"title": "Module 6: Abstraction", "file": "module5.pdf", "color": "#947661"} 
]

func _ready():
	for child in get_children(): child.free()
		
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
	
	# AUTO-LOGIN BYPASS
	if current_player_username == "":
		if FileAccess.file_exists("user://active_user.txt"):
			var f = FileAccess.open("user://active_user.txt", FileAccess.READ)
			if f:
				var txt = f.get_as_text().strip_edges()
				if txt != "":
					current_player_username = txt
				f.close() 
	
	if current_player_username != "":
		if has_node("/root/GameFlowManager"): get_node("/root/GameFlowManager").player_name = current_player_username
		if has_node("/root/Global"): get_node("/root/Global").player_name = current_player_username
		show_main_menu()
		_animate_entrance()
	else:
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
	if ResourceLoader.exists("res://assets/music/click.mp3"): click_sound_player.stream = load("res://assets/music/click.mp3")

	type_sound_player = AudioStreamPlayer.new()
	type_sound_player.bus = "Master"
	add_child(type_sound_player)
	if ResourceLoader.exists("res://assets/music/type.mp3"): type_sound_player.stream = load("res://assets/music/type.mp3")

func _play_click_sound(): if click_sound_player and click_sound_player.stream: click_sound_player.play()
func _play_type_sound(): if type_sound_player and type_sound_player.stream: type_sound_player.play()

func _on_viewport_size_changed():
	if is_instance_valid(ui_root): ui_root.size = get_viewport().get_visible_rect().size

func _build_ui_nodes():
	ui_root = Control.new()
	add_child(ui_root)
	ui_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	
	background_tex = TextureRect.new()
	ui_root.add_child(background_tex)
	background_tex.set_anchors_preset(Control.PRESET_FULL_RECT)
	background_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	if ResourceLoader.exists("res://assets/background/1.png"): background_tex.texture = load("res://assets/background/1.png")
		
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
	if ResourceLoader.exists("res://assets/logo.png"): logo_rect.texture = load("res://assets/logo.png")
	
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
	dashboard_button = _create_menu_button("Player\nDashboard", menu_top_row)
	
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
	profile_back_button = _create_wide_button("Back", profile_container)

	# --- SETTINGS ---
	settings_container = VBoxContainer.new()
	main_vbox.add_child(settings_container)
	settings_container.alignment = BoxContainer.ALIGNMENT_CENTER
	settings_container.add_theme_constant_override("separation", 20)
	settings_container.hide()
	_create_label("Brightness", settings_container)
	brightness_slider = HSlider.new()
	brightness_slider.min_value = 0.2
	brightness_slider.max_value = 1.5
	brightness_slider.value = 1.0
	brightness_slider.custom_minimum_size = Vector2(600, 50)
	settings_container.add_child(brightness_slider)
	_create_spacer(20, settings_container)
	_create_label("Master Volume", settings_container)
	volume_slider = HSlider.new()
	volume_slider.min_value = 0.0
	volume_slider.max_value = 1.0
	volume_slider.value = 0.8
	volume_slider.step = 0.05
	volume_slider.custom_minimum_size = Vector2(600, 50)
	settings_container.add_child(volume_slider)
	_create_spacer(20, settings_container)
	settings_back_button = _create_wide_button("Back", settings_container)

	# --- ENHANCED TUTORIAL SETUP ---
	tutorial_container = VBoxContainer.new()
	main_vbox.add_child(tutorial_container)
	tutorial_container.alignment = BoxContainer.ALIGNMENT_CENTER
	tutorial_container.add_theme_constant_override("separation", 20)
	tutorial_container.hide()
	
	tutorial_title = _create_label("Tutorial", tutorial_container)
	tutorial_title.add_theme_font_size_override("font_size", 64) 
	tutorial_title.add_theme_color_override("font_color", Color("#312117"))
	
	tutorial_page_dots = HBoxContainer.new()
	tutorial_page_dots.alignment = BoxContainer.ALIGNMENT_CENTER
	tutorial_page_dots.add_theme_constant_override("separation", 15)
	tutorial_container.add_child(tutorial_page_dots)
	
	tutorial_inner_panel = PanelContainer.new()
	tutorial_inner_panel.custom_minimum_size = Vector2(1000, 420)
	tutorial_container.add_child(tutorial_inner_panel)
	
	tutorial_body = RichTextLabel.new()
	tutorial_body.bbcode_enabled = true
	tutorial_inner_panel.add_child(tutorial_body)
	
	_create_spacer(15, tutorial_container)
	
	tutorial_nav_row = HBoxContainer.new()
	tutorial_nav_row.alignment = BoxContainer.ALIGNMENT_CENTER
	tutorial_nav_row.add_theme_constant_override("separation", 40)
	tutorial_container.add_child(tutorial_nav_row)
	
	tutorial_prev_button = _create_wide_button("Previous", tutorial_nav_row)
	tutorial_prev_button.custom_minimum_size = Vector2(400, 90)
	
	tutorial_next_button = _create_wide_button("Next", tutorial_nav_row)
	tutorial_next_button.custom_minimum_size = Vector2(400, 90)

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
	modules_back_button = _create_wide_button("Back", modules_container)

	# --- DASHBOARD CONTAINER ---
	dashboard_container = VBoxContainer.new()
	main_vbox.add_child(dashboard_container)
	dashboard_container.alignment = BoxContainer.ALIGNMENT_CENTER
	dashboard_container.add_theme_constant_override("separation", 20)
	dashboard_container.hide()

	http_request = HTTPRequest.new()
	add_child(http_request)
	
	analytics_http_request = HTTPRequest.new()
	add_child(analytics_http_request)
	
	silent_http = HTTPRequest.new()
	add_child(silent_http)
	silent_http.request_completed.connect(_on_silent_dashboard_fetched)

# --- Helper Creators ---
func _create_menu_button(txt, parent): 
	var b = Button.new()
	b.text = txt
	b.custom_minimum_size = Vector2(280, 180)
	parent.add_child(b)
	return b

func _create_wide_button(txt, parent): 
	var b = Button.new()
	b.text = txt
	b.custom_minimum_size = Vector2(700, 90)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	parent.add_child(b)
	return b

func _create_red_button(txt, parent): 
	var b = Button.new()
	b.text = txt
	b.custom_minimum_size = Vector2(300, 80)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	parent.add_child(b)
	return b

func _create_link_button(txt, parent): 
	var b = Button.new()
	b.text = txt
	parent.add_child(b)
	return b

func _create_input(txt, parent, is_secret = false): 
	var i = LineEdit.new()
	i.placeholder_text = txt
	i.secret = is_secret
	i.alignment = HORIZONTAL_ALIGNMENT_CENTER
	parent.add_child(i)
	return i

func _create_label(txt, parent = null): 
	var l = Label.new()
	l.text = txt
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if parent: parent.add_child(l)
	return l

func _create_spacer(height, parent): 
	var s = Control.new()
	s.custom_minimum_size = Vector2(0, height)
	parent.add_child(s)

func _setup_ui_styles():
	overlay_rect.color = Color("#0a0604cc")
	
	var panel_style = StyleBoxFlat.new()
	panel_style.bg_color = Color("#e8dac4")
	panel_style.border_color = Color("#4a3525")
	panel_style.border_width_left = 12
	panel_style.border_width_top = 12
	panel_style.border_width_right = 12
	panel_style.border_width_bottom = 12
	panel_style.corner_radius_top_left = 24
	panel_style.corner_radius_bottom_right = 24
	panel_style.shadow_color = Color("#00000088")
	panel_style.shadow_size = 30
	panel_style.content_margin_left = 60
	panel_style.content_margin_right = 60
	panel_style.content_margin_top = 50
	panel_style.content_margin_bottom = 50
	popup_panel.add_theme_stylebox_override("panel", panel_style)
	
	status_label.add_theme_color_override("font_color", Color("#8b0000"))
	status_label.add_theme_font_size_override("font_size", 32)
	
	var input_style = StyleBoxFlat.new()
	input_style.bg_color = Color("#f1e6d3")
	input_style.border_color = Color("#886341")
	input_style.border_width_bottom = 4
	input_style.border_width_top = 4
	input_style.border_width_left = 4
	input_style.border_width_right = 4
	input_style.corner_radius_top_left = 8
	input_style.corner_radius_bottom_right = 8
	input_style.content_margin_left = 30
	input_style.content_margin_right = 30
	
	for input in [login_username_input, login_password_input, signup_username_input, signup_password_input, signup_confirm_input, profile_username_input, profile_password_input]:
		input.add_theme_stylebox_override("normal", input_style)
		input.add_theme_stylebox_override("focus", input_style)
		input.add_theme_color_override("font_color", Color("#4b3629"))
		input.add_theme_color_override("font_placeholder_color", Color("#a8947f"))
		input.add_theme_font_size_override("font_size", 36)
		input.custom_minimum_size = Vector2(700, 80)
		input.pivot_offset = Vector2(350, 40)
	
	var btn_style_normal = StyleBoxFlat.new()
	btn_style_normal.bg_color = Color("#4b3629")
	btn_style_normal.border_color = Color("#2e1c15")
	btn_style_normal.border_width_bottom = 6
	btn_style_normal.border_width_top = 3
	btn_style_normal.border_width_left = 3
	btn_style_normal.border_width_right = 3
	btn_style_normal.corner_radius_top_left = 12
	btn_style_normal.corner_radius_bottom_right = 12
	var btn_style_hover = btn_style_normal.duplicate()
	btn_style_hover.bg_color = Color("#5e4536")
	var btn_style_pressed = btn_style_normal.duplicate()
	btn_style_pressed.bg_color = Color("#312117")
	btn_style_pressed.border_width_bottom = 2
	btn_style_pressed.border_width_top = 7
	
	var main_btns = [login_button, signup_button, profile_save_button, profile_back_button, settings_back_button, modules_back_button, adventure_button, modules_button, dashboard_button, profile_button, settings_button, tutorial_next_button, tutorial_prev_button]
	for btn in main_btns:
		btn.add_theme_stylebox_override("normal", btn_style_normal)
		btn.add_theme_stylebox_override("hover", btn_style_hover)
		btn.add_theme_stylebox_override("pressed", btn_style_pressed)
		btn.add_theme_color_override("font_color", Color("#f1e6d3"))
		btn.add_theme_font_size_override("font_size", 42)
		if btn.custom_minimum_size == Vector2.ZERO: btn.custom_minimum_size = Vector2(700, 90)
		btn.pivot_offset = btn.custom_minimum_size / 2.0

	for i in range(module_buttons.size()):
		var btn = module_buttons[i]
		var data = oop_modules[i]
		var m_style = StyleBoxFlat.new()
		m_style.bg_color = Color(data["color"])
		m_style.border_color = Color(data["color"]).darkened(0.3)
		m_style.border_width_bottom = 6
		m_style.border_width_top = 3
		m_style.border_width_left = 3
		m_style.border_width_right = 3
		m_style.corner_radius_top_left = 12
		m_style.corner_radius_bottom_right = 12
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
	red_style_normal.bg_color = Color("#8b0000")
	red_style_normal.border_color = Color("#4a0000")
	var red_style_hover = red_style_normal.duplicate()
	red_style_hover.bg_color = Color("#aa0000")
	var red_style_pressed = red_style_normal.duplicate()
	red_style_pressed.bg_color = Color("#600000")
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

	# --- TUTORIAL STYLES ---
	var tut_inner_style = StyleBoxFlat.new()
	tut_inner_style.bg_color = Color("#f4eadd")
	tut_inner_style.border_color = Color("#8c7361")
	tut_inner_style.border_width_left = 6
	tut_inner_style.border_width_right = 6
	tut_inner_style.border_width_top = 6
	tut_inner_style.border_width_bottom = 6
	tut_inner_style.corner_radius_top_left = 16
	tut_inner_style.corner_radius_bottom_right = 16
	tut_inner_style.content_margin_left = 45
	tut_inner_style.content_margin_right = 45
	tut_inner_style.content_margin_top = 35
	tut_inner_style.content_margin_bottom = 35
	tutorial_inner_panel.add_theme_stylebox_override("panel", tut_inner_style)

	tutorial_body.add_theme_color_override("default_color", Color("#4a3525"))
	tutorial_body.add_theme_font_size_override("normal_font_size", 42)
	tutorial_body.add_theme_font_size_override("bold_font_size", 46) 

func _setup_interactivity():
	brightness_slider.value_changed.connect(_on_brightness_changed)
	volume_slider.value_changed.connect(_on_volume_changed)
	logo_rect.mouse_entered.connect(_on_logo_hovered)
	logo_rect.mouse_exited.connect(_on_logo_exited)
	
	var all_buttons = [login_button, signup_button, go_to_signup_button, go_to_login_button, adventure_button, modules_button, profile_button, dashboard_button, settings_button, logout_button, tutorial_next_button, tutorial_prev_button, profile_save_button, profile_back_button, settings_back_button, modules_back_button]
	all_buttons.append_array(module_buttons)
	
	for btn in all_buttons:
		btn.mouse_entered.connect(_on_button_hovered.bind(btn))
		btn.mouse_exited.connect(_on_button_exited.bind(btn))
		btn.button_down.connect(_on_button_down.bind(btn))
		btn.button_up.connect(_on_button_up.bind(btn))
		
	for input in [login_username_input, login_password_input, signup_username_input, signup_password_input, signup_confirm_input, profile_username_input, profile_password_input]:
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
	analytics_http_request.request_completed.connect(_on_analytics_received)
	
	adventure_button.pressed.connect(_on_adventure_button_pressed)
	profile_button.pressed.connect(show_profile)
	settings_button.pressed.connect(show_settings)
	logout_button.pressed.connect(_on_logout_pressed)
	
	modules_button.pressed.connect(show_modules) 
	dashboard_button.pressed.connect(show_dashboard)
	
	profile_back_button.pressed.connect(show_main_menu)
	settings_back_button.pressed.connect(show_main_menu)
	modules_back_button.pressed.connect(show_main_menu)
	
	profile_save_button.pressed.connect(_on_profile_save_pressed)
	
	tutorial_prev_button.pressed.connect(_on_tutorial_prev)
	tutorial_next_button.pressed.connect(_on_tutorial_next)


# ==============================================================================
# --- DYNAMIC CERTIFICATE GENERATOR WITH BUILT-IN PNG SCREENSHOT DOWNLOADING ---
# ==============================================================================
func _show_certificate_screen():
	# Fade out the main landing container panel gracefully
	var out_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	out_tween.tween_property(popup_panel, "scale", Vector2(0.8, 0.8), 0.3)
	out_tween.tween_property(popup_panel, "modulate:a", 0.0, 0.3)
	await out_tween.finished
	popup_panel.hide()
	
	# Transition background into elegant full screen presentation mode
	create_tween().tween_property(overlay_rect, "color", Color("#000000"), 0.3)
	
	# Create primary rendering Canvas layer node
	_cert_node = ColorRect.new()
	_cert_node.color = Color("#000000")
	_cert_node.set_anchors_preset(Control.PRESET_FULL_RECT)
	_cert_node.modulate.a = 0.0
	ui_root.add_child(_cert_node)
	
	# Safely resolve real profile name via disk fallback structures
	var real_name = current_player_username
	if FileAccess.file_exists("user://real_name.txt"):
		var f = FileAccess.open("user://real_name.txt", FileAccess.READ)
		if f:
			var txt = f.get_as_text().strip_edges()
			if txt != "": real_name = txt
			f.close()
			
	# Layout construction elements
	var margin = MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_bottom", 10)
	margin.add_theme_constant_override("margin_left", 15)
	margin.add_theme_constant_override("margin_right", 15)
	_cert_node.add_child(margin)

	var main_vbox = VBoxContainer.new()
	main_vbox.add_theme_constant_override("separation", 15)
	main_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	margin.add_child(main_vbox)

	# --- NAVIGATION BUTTON GRID ASSEMBLY ROW ---
	var nav_hbox = HBoxContainer.new()
	nav_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	nav_hbox.add_theme_constant_override("separation", 25)
	main_vbox.add_child(nav_hbox)

	var btn_style_nav = StyleBoxFlat.new()
	btn_style_nav.bg_color = Color("#4a3525")
	btn_style_nav.corner_radius_top_left = 8; btn_style_nav.corner_radius_top_right = 8
	btn_style_nav.corner_radius_bottom_left = 8; btn_style_nav.corner_radius_bottom_right = 8
	btn_style_nav.content_margin_left = 30; btn_style_nav.content_margin_right = 30
	var btn_style_nav_hover = btn_style_nav.duplicate()
	btn_style_nav_hover.bg_color = Color("#6b4c3a")

	# Back Button Creation
	var back_btn = Button.new()
	back_btn.text = "Back"
	back_btn.custom_minimum_size = Vector2(250, 75)
	back_btn.add_theme_stylebox_override("normal", btn_style_nav)
	back_btn.add_theme_stylebox_override("hover", btn_style_nav_hover)
	back_btn.add_theme_stylebox_override("pressed", btn_style_nav)
	back_btn.add_theme_font_size_override("font_size", 36)
	back_btn.add_theme_color_override("font_color", Color("#f0e6d2"))
	
	back_btn.mouse_entered.connect(_on_button_hovered.bind(back_btn))
	back_btn.mouse_exited.connect(_on_button_exited.bind(back_btn))
	back_btn.button_down.connect(_on_button_down.bind(back_btn))
	back_btn.button_up.connect(_on_button_up.bind(back_btn))
	nav_hbox.add_child(back_btn)

	# New Download Button Creation
	var dl_btn = Button.new()
	dl_btn.text = "Download PNG"
	dl_btn.custom_minimum_size = Vector2(320, 75)
	dl_btn.add_theme_stylebox_override("normal", btn_style_nav)
	dl_btn.add_theme_stylebox_override("hover", btn_style_nav_hover)
	dl_btn.add_theme_stylebox_override("pressed", btn_style_nav)
	dl_btn.add_theme_font_size_override("font_size", 36)
	dl_btn.add_theme_color_override("font_color", Color("#f0e6d2"))
	
	dl_btn.mouse_entered.connect(_on_button_hovered.bind(dl_btn))
	dl_btn.mouse_exited.connect(_on_button_exited.bind(dl_btn))
	dl_btn.button_down.connect(_on_button_down.bind(dl_btn))
	dl_btn.button_up.connect(_on_button_up.bind(dl_btn))
	nav_hbox.add_child(dl_btn)

	# Inline Label tracker notifications
	var dl_status = Label.new()
	dl_status.text = ""
	dl_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dl_status.add_theme_font_size_override("font_size", 24)
	dl_status.add_theme_color_override("font_color", Color("#d4af37"))
	main_vbox.add_child(dl_status)

	# Connection signals mapping
	back_btn.pressed.connect(func():
		_play_click_sound()
		_cert_node.queue_free()
		overlay_rect.color = Color("#0a0604cc")
		popup_panel.show()
		show_main_menu()
		_animate_entrance()
	)

	dl_btn.pressed.connect(func():
		_play_click_sound()
		dl_status.text = "Processing canvas screenshot capture..."
		
		# Hide interactive control widgets from image canvas frame capture buffer
		nav_hbox.hide()
		dl_status.hide()
		
		# Wait exactly until current rendering pipeline draw loops finish processing
		await RenderingServer.frame_post_draw
		
		# Extract and slice application viewport raster image
		var screenshot_img = get_viewport().get_texture().get_image()
		
		# Locate OS safe Downloads folders with systemic fallbacks mapping architectures
		var target_save_directory = OS.get_system_dir(OS.SYSTEM_DIR_DOWNLOADS)
		if target_save_directory == "": target_save_directory = OS.get_system_dir(OS.SYSTEM_DIR_DESKTOP)
		if target_save_directory == "": target_save_directory = "user://"
		
		var full_export_path = target_save_directory.path_join("Graduation_Certificate.png")
		var write_error = screenshot_img.save_png(full_export_path)
		
		# Restore interactive interface container parameters visibility mapping state
		nav_hbox.show()
		dl_status.show()
		
		if write_error == OK:
			dl_status.text = "Saved successfully into system Downloads directory!"
		else:
			dl_status.text = "Save error encounted! Fallback code to user directory."
			screenshot_img.save_png("user://Graduation_Certificate.png")
	)

	# --- DIPLOMA PARCHMENT GRAPHICS ASSEMBLY ---
	var diploma_panel = PanelContainer.new()
	diploma_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	diploma_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	
	var d_style = StyleBoxFlat.new()
	d_style.bg_color = Color("#f4eadd") 
	d_style.border_color = Color("#d4af37") 
	d_style.border_width_left = 24; d_style.border_width_right = 24
	d_style.border_width_top = 24; d_style.border_width_bottom = 24
	d_style.corner_radius_top_left = 8; d_style.corner_radius_top_right = 8
	d_style.corner_radius_bottom_left = 8; d_style.corner_radius_bottom_right = 8
	d_style.content_margin_left = 20; d_style.content_margin_right = 20
	d_style.content_margin_top = 10; d_style.content_margin_bottom = 10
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
	
	create_tween().tween_property(_cert_node, "modulate:a", 1.0, 0.4)

func _transition_out_and_change_scene(scene: PackedScene):
	var out_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	out_tween.tween_property(popup_panel, "scale", Vector2(0.8, 0.8), 0.3)
	out_tween.tween_property(popup_panel, "modulate:a", 0.0, 0.3)
	out_tween.tween_property(overlay_rect, "modulate:a", 0.0, 0.4)
	if bg_music_player and bg_music_player.playing: out_tween.tween_property(bg_music_player, "volume_db", -50.0, 0.4)
	await out_tween.finished
	get_tree().change_scene_to_packed(scene)


func _on_adventure_button_pressed():
	# If game is beaten, they can ONLY view the certificate dynamically! Game is permanently locked out.
	if _is_game_completed:
		_show_certificate_screen()
		return
		
	var safe_name = current_player_username.strip_edges()
	if FileAccess.file_exists("user://login_tutorial_seen_" + safe_name + ".txt"):
		if main_game_scene:
			_transition_out_and_change_scene(main_game_scene)
	else:
		show_tutorial()

# --- State Logic ---
func show_login(instant = false):
	is_login_mode = true 
	logo_rect.show()
	status_label.show()
	status_label.text = ""
	if instant:
		signup_container.hide()
		main_menu_container.hide()
		profile_container.hide()
		settings_container.hide()
		tutorial_container.hide()
		modules_container.hide()
		dashboard_container.hide()
		login_container.show()
		login_container.modulate.a = 1.0
	else:
		_transition_containers(_get_active_container(), login_container, LOGIN_PANEL_SIZE)

func show_signup(instant = false):
	is_login_mode = false
	logo_rect.show()
	status_label.show()
	status_label.text = ""
	_transition_containers(_get_active_container(), signup_container, LOGIN_PANEL_SIZE)

func show_main_menu():
	logo_rect.show()
	status_label.show()
	status_label.text = "Welcome, " + current_player_username + "!"
	status_label.add_theme_color_override("font_color", Color("#4b3629"))
	var active = _get_active_container()
	if active != main_menu_container:
		_transition_containers(active, main_menu_container, MENU_PANEL_SIZE)
		
	# SILENTLY FETCH DASHBOARD INFO TO GET GAME COMPLETED STATUS
	if current_player_username != "":
		silent_http.cancel_request()
		var body = "username=" + current_player_username.uri_encode()
		var headers = ["Content-Type: application/x-www-form-urlencoded"]
		silent_http.request(api_url + "get_dashboard.php", headers, HTTPClient.METHOD_POST, body)

func _on_silent_dashboard_fetched(_res: int, _code: int, _hdr: PackedStringArray, body: PackedByteArray):
	if _code == 200:
		var raw_response = body.get_string_from_utf8()
		var resp = JSON.parse_string(raw_response)
		if resp and resp.get("status") == "success":
			# Get completion status
			_is_game_completed = resp["global_stats"].get("game_completed", false)
			
			# Ensure the Real Name is stored securely to disk to be used seamlessly by the Certificate script
			var real_name = resp["global_stats"].get("full_name", current_player_username)
			var f = FileAccess.open("user://real_name.txt", FileAccess.WRITE)
			if f:
				f.store_string(str(real_name))
				f.close()

func show_profile():
	logo_rect.hide()
	status_label.text = ""
	profile_current_name_label.text = "Current Username: " + current_player_username
	profile_username_input.text = current_player_username
	profile_password_input.text = ""
	_transition_containers(_get_active_container(), profile_container, SMALL_PANEL_SIZE)

func show_settings():
	logo_rect.hide()
	status_label.text = ""
	_transition_containers(_get_active_container(), settings_container, SMALL_PANEL_SIZE)

func show_modules():
	logo_rect.show()
	status_label.text = "" 
	_transition_containers(_get_active_container(), modules_container, MODULES_PANEL_SIZE)

# ==============================================================================
# --- DASHBOARD CONTAINER VIEW PROCESSING ---
# ==============================================================================
func show_dashboard():
	logo_rect.hide()
	status_label.show()
	status_label.add_theme_color_override("font_color", Color("#4b3629"))
	status_label.text = "Fetching Player Analytics..."
	
	for child in dashboard_container.get_children():
		child.queue_free()
		
	_transition_containers(_get_active_container(), dashboard_container, DASHBOARD_PANEL_SIZE)
	
	analytics_http_request.cancel_request()
	
	var body = "username=" + current_player_username.uri_encode()
	var headers = ["Content-Type: application/x-www-form-urlencoded"]
	analytics_http_request.request(api_url + "get_dashboard.php", headers, HTTPClient.METHOD_POST, body)

func _on_analytics_received(_res: int, _code: int, _hdr: PackedStringArray, body: PackedByteArray) -> void:
	if _code != 200:
		status_label.text = "HTTP Error " + str(_code) + ". Check XAMPP/Folder."
		_create_dashboard_back_button()
		_animate_error()
		return
		
	var raw_response = body.get_string_from_utf8()
	var resp = JSON.parse_string(raw_response)
	if not resp or resp.get("status") != "success":
		status_label.text = "Complete a module battle to see analytics here!"
		status_label.add_theme_color_override("font_color", Color("#4a3525"))
		_create_dashboard_back_button()
		return
		
	status_label.hide()
	
	var title = Label.new()
	title.text = "PLAYER ANALYTICS DASHBOARD"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 56) 
	title.add_theme_color_override("font_color", Color("#4a3525"))
	title.add_theme_constant_override("outline_size", 6)
	title.add_theme_color_override("font_outline_color", Color("#ffffff"))
	dashboard_container.add_child(title)
	
	var global = resp["global_stats"]
	
	var g_hbox = HBoxContainer.new()
	g_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	g_hbox.add_theme_constant_override("separation", 15)
	dashboard_container.add_child(g_hbox)
	
	_build_stat_card(g_hbox, "Rank", global["rank"], "#4a3525")
	_build_stat_card(g_hbox, "Completion", global.get("modules_completed", "0 / 7"), "#2980b9")
	_build_stat_card(g_hbox, "Total XP", str(global.get("total_xp", 0)), "#e67e22") 
	_build_stat_card(g_hbox, "Mean Score", str(global["mean_score"]) + "/20", "#8e44ad")
	_build_stat_card(g_hbox, "Victories", str(global["total_victories"]), "#27ae60")
	_build_stat_card(g_hbox, "Retries", str(global["total_retries"]), "#c0392b")
	
	_create_spacer(5, dashboard_container)
	
	var ach_hbox = HBoxContainer.new()
	ach_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	ach_hbox.add_theme_constant_override("separation", 60)
	dashboard_container.add_child(ach_hbox)
	
	var has_bug_badge = global.get("badge_bug_hunter", false)
	var has_speed_badge = global.get("badge_speed_coder", false)
	
	_build_badge(ach_hbox, "BUG HUNTER", "Scored 20/20", has_bug_badge)
	_build_badge(ach_hbox, "SPEED CODER", "Fast Completion", has_speed_badge)
	
	_create_spacer(5, dashboard_container)
	
	var scroll = ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(1150, 360) 
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_ALWAYS 
	var scroll_style = StyleBoxFlat.new()
	scroll_style.bg_color = Color("#dfcdb8")
	scroll_style.corner_radius_top_left = 12; scroll_style.corner_radius_top_right = 12
	scroll_style.corner_radius_bottom_left = 12; scroll_style.corner_radius_bottom_right = 12
	scroll.add_theme_stylebox_override("panel", scroll_style)
	dashboard_container.add_child(scroll)
	
	var list_margin = MarginContainer.new()
	list_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_margin.add_theme_constant_override("margin_top", 15)
	list_margin.add_theme_constant_override("margin_bottom", 15)
	list_margin.add_theme_constant_override("margin_left", 15)
	list_margin.add_theme_constant_override("margin_right", 25) 
	scroll.add_child(list_margin)
	
	var mod_list = VBoxContainer.new()
	mod_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mod_list.add_theme_constant_override("separation", 15)
	list_margin.add_child(mod_list)
	
	for mod in resp["module_stats"]:
		var m_panel = PanelContainer.new()
		var m_style = StyleBoxFlat.new()
		m_style.bg_color = Color("#f4eadd")
		m_style.border_color = Color("#8c7361")
		m_style.border_width_left = 6
		m_style.corner_radius_top_right = 12; m_style.corner_radius_bottom_right = 12
		m_style.content_margin_left = 20; m_style.content_margin_right = 20
		m_style.content_margin_top = 15; m_style.content_margin_bottom = 15
		m_panel.add_theme_stylebox_override("panel", m_style)
		mod_list.add_child(m_panel)
		
		var m_vbox = VBoxContainer.new()
		m_vbox.add_theme_constant_override("separation", 10)
		m_panel.add_child(m_vbox)
		
		var score_str = str(mod["score"])
		var c_score = "#e74c3c"
		if score_str.is_valid_int() and int(score_str) >= 14: c_score = "#2ecc71"
		elif score_str == "N/A": c_score = "#7f8c8d"
		
		var module_text = ""
		if score_str == "N/A":
			module_text = "Incomplete: " + mod["topic"]
		elif int(score_str) < 14: 
			module_text = "Failed: " + mod["topic"]
		else: 
			module_text = "Cleared: " + mod["topic"]
		
		var m_title = Label.new()
		m_title.text = module_text + "   |   Level " + str(mod["module_id"] + 1)
		m_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		m_title.add_theme_font_size_override("font_size", 36) 
		m_title.add_theme_color_override("font_color", Color("#4a3525"))
		m_vbox.add_child(m_title)
		
		var sep = HSeparator.new()
		m_vbox.add_child(sep)
		
		var m_grid = GridContainer.new()
		m_grid.columns = 4
		m_grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER 
		m_grid.add_theme_constant_override("h_separation", 60)
		m_vbox.add_child(m_grid)
		
		var acc_str = str(mod["accuracy"])
		var c_acc = "#e74c3c"
		if acc_str != "N/A":
			var acc_num = int(acc_str.replace("%", ""))
			if acc_num >= 70: c_acc = "#2ecc71"
		else:
			c_acc = "#7f8c8d"
			
		var display_score = score_str + "/20" if score_str != "N/A" else "N/A"
		
		_add_mini_metric(m_grid, "Score", display_score, c_score)
		_add_mini_metric(m_grid, "Accuracy", acc_str, c_acc)
		_add_mini_metric(m_grid, "Attempts", str(mod["attempts"]), "#4a3525")
		_add_mini_metric(m_grid, "Velocity", mod["velocity"], "#2980b9")
	
	_create_spacer(10, dashboard_container)
	_create_dashboard_back_button()

func _build_stat_card(parent: Control, title: String, value: String, color_hex: String):
	var wrapper = VBoxContainer.new()
	wrapper.alignment = BoxContainer.ALIGNMENT_CENTER
	wrapper.add_theme_constant_override("separation", 5)
	wrapper.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	
	var t = Label.new()
	t.text = title.to_upper()
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_font_size_override("font_size", 24) 
	t.add_theme_color_override("font_color", Color("#4a3525"))
	wrapper.add_child(t)
	
	if title.to_upper() == "RANK":
		var tex = TextureRect.new()
		var fname = value.replace(" ", "_") + ".png" 
		var path = "res://assets/badges/" + fname
		
		if ResourceLoader.exists(path):
			tex.texture = load(path)
			
		tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tex.custom_minimum_size = Vector2(140, 140)
		wrapper.add_child(tex)
	else:
		var p = PanelContainer.new()
		var s = StyleBoxFlat.new()
		s.bg_color = Color(color_hex)
		s.corner_radius_top_left = 12; s.corner_radius_top_right = 12
		s.corner_radius_bottom_left = 12; s.corner_radius_bottom_right = 12
		s.content_margin_left = 15; s.content_margin_right = 15
		s.content_margin_top = 10; s.content_margin_bottom = 10
		p.add_theme_stylebox_override("panel", s)
		wrapper.add_child(p)

		var val = Label.new()
		val.text = value
		val.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		val.add_theme_font_size_override("font_size", 48) 
		val.add_theme_color_override("font_color", Color("#ffffff"))
		p.add_child(val)
	
	parent.add_child(wrapper)

func _build_badge(parent: Control, title: String, desc: String, is_unlocked: bool):
	var badge_box = VBoxContainer.new()
	badge_box.alignment = BoxContainer.ALIGNMENT_CENTER
	badge_box.add_theme_constant_override("separation", 5)
	
	var tex = TextureRect.new()
	var fname = "Bug_Hunter.png" if "BUG" in title else "Speed_Coder.png"
	var path = "res://assets/badges/" + fname
	
	if ResourceLoader.exists(path):
		tex.texture = load(path)
		
	tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tex.custom_minimum_size = Vector2(140, 140) 
	
	if not is_unlocked:
		tex.modulate = Color(0.2, 0.2, 0.2, 0.6) 
		
	badge_box.add_child(tex)
	
	var title_lbl = Label.new()
	title_lbl.text = title if is_unlocked else "LOCKED BADGE"
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_lbl.add_theme_font_size_override("font_size", 28)
	title_lbl.add_theme_color_override("font_color", Color("#4a3525") if is_unlocked else Color("#7f8c8d"))
	badge_box.add_child(title_lbl)
	
	var d_lbl = Label.new()
	d_lbl.text = "Completed" if is_unlocked else "Complete tasks to unlock"
	d_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	d_lbl.add_theme_font_size_override("font_size", 22)
	d_lbl.add_theme_color_override("font_color", Color("#8c7361"))
	badge_box.add_child(d_lbl)
	
	parent.add_child(badge_box)

func _add_mini_metric(parent: Control, title: String, value: String, value_color: String):
	var wrapper = VBoxContainer.new()
	wrapper.alignment = BoxContainer.ALIGNMENT_CENTER
	wrapper.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	
	var t = Label.new()
	t.text = title
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_font_size_override("font_size", 24) 
	t.add_theme_color_override("font_color", Color("#8c7361"))
	wrapper.add_child(t)
	
	var val = Label.new()
	val.text = value
	val.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	val.add_theme_font_size_override("font_size", 42) 
	val.add_theme_color_override("font_color", Color(value_color))
	wrapper.add_child(val)
	
	parent.add_child(wrapper)

func _create_dashboard_back_button():
	dashboard_back_button = _create_wide_button("Close Dashboard", dashboard_container)
	var btn_style_normal = StyleBoxFlat.new()
	btn_style_normal.bg_color = Color("#e74c3c")
	btn_style_normal.border_color = Color("#c0392b")
	btn_style_normal.border_width_bottom = 6; btn_style_normal.border_width_top = 3; btn_style_normal.border_width_left = 3; btn_style_normal.border_width_right = 3
	btn_style_normal.corner_radius_top_left = 12; btn_style_normal.corner_radius_bottom_right = 12
	var btn_style_hover = btn_style_normal.duplicate(); btn_style_hover.bg_color = Color("#ff7979")
	var btn_style_pressed = btn_style_normal.duplicate(); btn_style_pressed.bg_color = Color("#c0392b"); btn_style_pressed.border_width_bottom = 2; btn_style_pressed.border_width_top = 7
	
	dashboard_back_button.add_theme_stylebox_override("normal", btn_style_normal)
	dashboard_back_button.add_theme_stylebox_override("hover", btn_style_hover)
	dashboard_back_button.add_theme_stylebox_override("pressed", btn_style_pressed)
	dashboard_back_button.add_theme_color_override("font_color", Color("#ffffff"))
	dashboard_back_button.add_theme_font_size_override("font_size", 42) 
	dashboard_back_button.custom_minimum_size = Vector2(700, 90)
	dashboard_back_button.pivot_offset = dashboard_back_button.custom_minimum_size / 2.0
	
	dashboard_back_button.mouse_entered.connect(_on_button_hovered.bind(dashboard_back_button))
	dashboard_back_button.mouse_exited.connect(_on_button_exited.bind(dashboard_back_button))
	dashboard_back_button.button_down.connect(_on_button_down.bind(dashboard_back_button))
	dashboard_back_button.button_up.connect(_on_button_up.bind(dashboard_back_button))
	
	dashboard_back_button.pressed.connect(show_main_menu)

# ==============================================================================
# --- ENHANCED TUTORIAL LOGIC ---
# ==============================================================================
func show_tutorial():
	logo_rect.hide()
	status_label.hide()
	current_tutorial_page = 0
	_update_tutorial_text(true)
	_transition_containers(_get_active_container(), tutorial_container, TUTORIAL_PANEL_SIZE)

func _get_active_container() -> Control:
	for c in [login_container, signup_container, main_menu_container, profile_container, settings_container, tutorial_container, modules_container, dashboard_container]:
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
		status_label.show()
		_animate_error()

func _on_profile_save_pressed():
	var new_name = profile_username_input.text.strip_edges()
	if new_name == "": 
		status_label.text = "Username cannot be empty."
		_animate_error()
		return
	status_label.text = "Updating..."
	_send_request({"username": current_player_username, "new_username": new_name, "new_password": profile_password_input.text, "action": "update_profile"})

# --- ANIMATED PAGE UPDATER ---
func _update_tutorial_text(is_first_load: bool = false, sliding_left: bool = false):
	if _is_animating_tutorial: return
	_is_animating_tutorial = true
	
	var page = tutorial_pages[current_tutorial_page]
	
	# Setup dots UI
	for child in tutorial_page_dots.get_children():
		child.queue_free()
	for i in range(tutorial_pages.size()):
		var dot = Label.new()
		dot.text = "●" if i == current_tutorial_page else "○"
		dot.add_theme_font_size_override("font_size", 42)
		dot.add_theme_color_override("font_color", Color("#8b0000") if i == current_tutorial_page else Color("#a8947f"))
		tutorial_page_dots.add_child(dot)

	# Update Buttons
	tutorial_prev_button.visible = (current_tutorial_page > 0)
	tutorial_next_button.text = "Start Adventure!" if (current_tutorial_page == tutorial_pages.size() - 1) else "Next >"

	if is_first_load:
		tutorial_title.text = page.title
		tutorial_body.text = page.body
		_is_animating_tutorial = false
		return
		
	# Animation Out
	var out_tween = create_tween().set_parallel(true)
	out_tween.tween_property(tutorial_body, "modulate:a", 0.0, 0.15)
	out_tween.tween_property(tutorial_title, "modulate:a", 0.0, 0.15)
	var offset = -30 if sliding_left else 30
	out_tween.tween_property(tutorial_body, "position:x", tutorial_body.position.x + offset, 0.15)
	
	await out_tween.finished
	
	# Apply new text while hidden
	tutorial_title.text = page.title
	tutorial_body.text = page.body
	
	# Reset position to opposite side for slide-in effect
	tutorial_body.position.x -= (offset * 2)
	
	# Animation In
	var in_tween = create_tween().set_parallel(true)
	in_tween.tween_property(tutorial_body, "modulate:a", 1.0, 0.2).set_trans(Tween.TRANS_SINE)
	in_tween.tween_property(tutorial_title, "modulate:a", 1.0, 0.2).set_trans(Tween.TRANS_SINE)
	in_tween.tween_property(tutorial_body, "position:x", tutorial_body.position.x + offset, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	
	await in_tween.finished
	_is_animating_tutorial = false

func _on_tutorial_prev():
	if current_tutorial_page > 0 and not _is_animating_tutorial:
		current_tutorial_page -= 1
		_update_tutorial_text(false, true)

func _mark_tutorial_seen():
	var safe_name = current_player_username.strip_edges()
	var f = FileAccess.open("user://login_tutorial_seen_" + safe_name + ".txt", FileAccess.WRITE)
	if f:
		f.store_string("true")
		f.close()

func _on_tutorial_next():
	if current_tutorial_page < tutorial_pages.size() - 1 and not _is_animating_tutorial:
		current_tutorial_page += 1
		_update_tutorial_text(false, false)
	elif current_tutorial_page == tutorial_pages.size() - 1 and not _is_animating_tutorial:
		tutorial_next_button.disabled = true
		_mark_tutorial_seen()
		
		# If user just beat the game, load the certificate directly using the script!
		if _is_game_completed:
			_show_certificate_screen()
		elif main_game_scene:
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
	if out_c: 
		alpha_tween.tween_property(out_c, "modulate:a", 0.0, 0.15)
		alpha_tween.tween_callback(out_c.hide)
		
	in_c.show()
	in_c.modulate.a = 0.0
	alpha_tween.tween_property(in_c, "modulate:a", 1.0, 0.15)
	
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
	t.tween_property(logo_rect, "scale", Vector2(1.1, 1.1), 0.3)
	t.tween_property(logo_rect, "rotation_degrees", 3.0, 0.2)

func _on_logo_exited():
	var t = create_tween().set_parallel(true)
	t.tween_property(logo_rect, "scale", Vector2(1.0, 1.0), 0.3)
	t.tween_property(logo_rect, "rotation_degrees", 0.0, 0.3)

func _on_button_hovered(btn: Button): create_tween().tween_property(btn, "scale", Vector2(1.03, 1.03), 0.1)
func _on_button_exited(btn: Button): create_tween().tween_property(btn, "scale", Vector2(1.0, 1.0), 0.1)
func _on_button_down(btn: Button): 
	create_tween().tween_property(btn, "scale", Vector2(0.96, 0.96), 0.05)
	_play_click_sound()
func _on_button_up(btn: Button): create_tween().tween_property(btn, "scale", Vector2(1.03, 1.03), 0.1)
func _on_input_focus_entered(input: LineEdit): create_tween().tween_property(input, "scale", Vector2(1.02, 1.02), 0.15)
func _on_input_focus_exited(input: LineEdit): create_tween().tween_property(input, "scale", Vector2(1.0, 1.0), 0.15)
func _on_input_text_changed(_new_text: String): _play_type_sound()

func _animate_error():
	status_label.add_theme_color_override("font_color", Color("#8b0000")) 
	var t = create_tween()
	var op = status_label.position
	t.tween_property(status_label, "position:x", op.x - 10, 0.05)
	t.tween_property(status_label, "position:x", op.x + 10, 0.05)
	t.tween_property(status_label, "position:x", op.x, 0.05)

func _on_logout_pressed(): 
	current_player_username = ""
	login_username_input.text = ""
	login_password_input.text = ""
	
	var f = FileAccess.open("user://active_user.txt", FileAccess.WRITE)
	if f:
		f.store_string("")
		f.close() 
		
	# Clear real name file so the next logged in user doesn't get the old one
	var f2 = FileAccess.open("user://real_name.txt", FileAccess.WRITE)
	if f2:
		f2.store_string("")
		f2.close()
		
	show_login(false)

func _on_login_pressed():
	var u = login_username_input.text.strip_edges()
	var p = login_password_input.text
	if u == "" or p == "": 
		status_label.text = "Fields cannot be empty."
		_animate_error()
		return
		
	status_label.text = "Logging in..."
	_send_request({"username": u, "password": p, "action": "login"})

func _on_signup_pressed():
	var u = signup_username_input.text.strip_edges()
	var p = signup_password_input.text
	var c = signup_confirm_input.text
	if u == "" or p == "": 
		status_label.text = "Fields cannot be empty."
		_animate_error()
		return
	if p != c: 
		status_label.text = "Passwords do not match."
		_animate_error()
		return
		
	status_label.text = "Registering..."
	_send_request({"username": u, "password": p, "action": "register", "full_name": u})

func _send_request(data: Dictionary):
	http_request.cancel_request() 
	var q = ""
	for k in data.keys():
		if q != "": q += "&"
		q += k.uri_encode() + "=" + str(data[k]).uri_encode()
	http_request.request(api_url + "login_register.php", ["Content-Type: application/x-www-form-urlencoded"], HTTPClient.METHOD_POST, q)

func _on_request_completed(_res, _code, _hdr, body):
	if _res != HTTPRequest.RESULT_SUCCESS: 
		status_label.text = "Connection Failed! Result Code: " + str(_res)
		_animate_error()
		return
	if _code != 200:
		status_label.text = "HTTP Error " + str(_code) + ". Check XAMPP/Folder."
		_animate_error()
		return
		
	var raw_response = body.get_string_from_utf8()
	var resp = JSON.parse_string(raw_response)
	if not resp: 
		status_label.text = "Server PHP error. Check Output console."
		_animate_error()
		return
		
	if resp.get("status") == "success":
		if resp.get("action") == "update_profile":
			current_player_username = resp.get("new_username")
			status_label.text = "Profile updated!"
			profile_current_name_label.text = "Current Username: " + current_player_username
			var f = FileAccess.open("user://active_user.txt", FileAccess.WRITE)
			if f:
				f.store_string(current_player_username)
				f.close()
		elif is_login_mode:
			current_player_username = login_username_input.text
			login_successful.emit(current_player_username)
			var f = FileAccess.open("user://active_user.txt", FileAccess.WRITE)
			if f:
				f.store_string(current_player_username)
				f.close()
			show_main_menu()
		else:
			status_label.text = "Registration successful! Please login."
			show_login(false)
	else:
		status_label.text = resp.get("message", "Unknown error.")
		_animate_error()
