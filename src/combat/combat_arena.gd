class_name CombatArena extends Control

@export var music: AudioStream

var arena_backgrounds: Array[Texture2D] = []
const BACKGROUND_FOLDER: String = "res://assets/background/"

func _ready() -> void:
	_load_backgrounds_from_folder()
	randomize_background()

func _load_backgrounds_from_folder() -> void:
	var dir = DirAccess.open(BACKGROUND_FOLDER)
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		
		while file_name != "":
			if not dir.current_is_dir():
				var clean_name = file_name.trim_suffix(".import")
				var ext = clean_name.get_extension().to_lower()
				
				if ext == "png" or ext == "jpg" or ext == "jpeg" or ext == "webp":
					var full_path = BACKGROUND_FOLDER + clean_name
					
					if ResourceLoader.exists(full_path):
						var tex = load(full_path) as Texture2D
						if tex and not arena_backgrounds.has(tex):
							arena_backgrounds.append(tex)
			
			file_name = dir.get_next()
	else:
		push_warning("Could not open folder: " + BACKGROUND_FOLDER + ". Make sure you create this folder!")

func randomize_background() -> void:
	var bg_node = get_node_or_null("Background")
	if bg_node == null:
		bg_node = get_node_or_null("BG")
		
	if bg_node != null and arena_backgrounds.size() > 0:
		var random_bg = arena_backgrounds[randi() % arena_backgrounds.size()]
		if bg_node is Sprite2D:
			bg_node.texture = random_bg
		elif bg_node is TextureRect:
			bg_node.texture = random_bg

func get_battler_roster() -> BattlerRoster:
	return $Battlers as BattlerRoster
