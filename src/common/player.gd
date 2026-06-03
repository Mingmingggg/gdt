## An autoload that provides easy access to the player's state, including both Combat and Field
## details.
## Reference to the player's party, inventory, and currently active character are found here.
## Additionally, game-wide player based signals are emitted from here.
extends Node

## Emitted whenever the player's gamepiece changes.
signal gamepiece_changed

## Emitted when the player sets a movement path for their focused gamepiece.
## The destination is the last cell in the path.
@warning_ignore("unused_signal")
signal player_path_set(gamepiece: Gamepiece, destination_cell: Vector2i)

## The gamepeice that the player is currently controlling. This is a read-only property.
var gamepiece: Gamepiece = null:
	set(value):
		if value != gamepiece:
			gamepiece = value
			gamepiece_changed.emit()

var _menu_canvas: CanvasLayer

func _ready():
	# Create a universal Back button that sits on top of everything in the overworld
	_menu_canvas = CanvasLayer.new()
	_menu_canvas.layer = 120 # High layer to stay above the game
	
	var btn = Button.new()
	btn.text = "Back"
	btn.add_theme_font_size_override("font_size", 28)
	
	var style = StyleBoxFlat.new()
	style.bg_color = Color("#c0392b") # Red color
	style.corner_radius_top_left = 8
	style.corner_radius_top_right = 8
	style.corner_radius_bottom_left = 8
	style.corner_radius_bottom_right = 8
	style.content_margin_left = 20
	style.content_margin_right = 20
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	
	btn.add_theme_stylebox_override("normal", style)
	btn.add_theme_stylebox_override("hover", style)
	btn.add_theme_stylebox_override("pressed", style)
	
	btn.position = Vector2(20, 20) # Top Left corner
	btn.pressed.connect(_on_main_menu_pressed)
	
	_menu_canvas.add_child(btn)
	add_child(_menu_canvas)

func _process(_delta):
	if not get_tree().current_scene: return
	var scene_name = get_tree().current_scene.name.to_lower()
	
	var should_hide = false
	
	# Hide the overworld button if we are on the login screen, menu, or certificate screen
	if "login" in scene_name or "menu" in scene_name or "certificate" in scene_name:
		should_hide = true
		
	# Hide if combat is currently active so they don't overlap (Combat has its own button)
	for child in get_tree().root.get_children():
		if child is CanvasLayer and "Combat" in child.name and child.visible:
			should_hide = true
			break
			
	if should_hide:
		_menu_canvas.hide()
	else:
		_menu_canvas.show()

func _on_main_menu_pressed():
	# Stop any playing music
	if Engine.has_singleton("Music"):
		var music = Engine.get_singleton("Music")
		if music.has_method("stop"):
			music.stop()

	var p_name = "Guest"
	if FileAccess.file_exists("user://active_user.txt"):
		var f = FileAccess.open("user://active_user.txt", FileAccess.READ)
		if f:
			p_name = f.get_as_text().strip_edges()
			f.close()
			
	# Find and load the main menu gracefully
	var menu_paths = [
		"res://login_screen.tscn",
		"res://src/login_screen.tscn",
		"res://src/ui/login_screen.tscn",
		"res://src/ui/main_menu.tscn",
		"res://src/menu/login_screen.tscn",
		"res://src/scenes/login_screen.tscn"
	]
	
	for path in menu_paths:
		if ResourceLoader.exists(path):
			var menu_scene = load(path).instantiate()
			
			var current = get_tree().current_scene
			if current:
				current.queue_free()
				
			get_tree().root.add_child(menu_scene)
			get_tree().current_scene = menu_scene
			
			if menu_scene.has_method("show_main_menu"):
				menu_scene.set("current_player_username", p_name)
				menu_scene.set("is_login_mode", false)
				menu_scene.call_deferred("show_main_menu")
			return
