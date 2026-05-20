extends CanvasLayer
class_name Combat

signal _manual_closed()

# ==============================================================================
# --- FINITE STATE MACHINE (FSM) ENUMERATION ---
# ==============================================================================
enum CombatState {
	INACTIVE,          
	SETUP,             
	ROUND_START,       
	PLAYER_TURN,       
	EXECUTE_ACTION,    
	CHECK_CONDITIONS,  
	VICTORY,           
	DEFEAT,            
	QUIZ_MODE,         
	CLEANUP            
}

var current_state: CombatState = CombatState.INACTIVE

var _combat_resolved_as_win: bool = false 
var _mission_shown: bool = false 

# ==============================================================================
# --- 100 UNIQUE OOP MOTIVATIONAL QUOTES (MASTER DATASET) ---
# ==============================================================================
static var MASTER_OOP_QUOTES: Array[String] = [
	"Like Encapsulation, protect your inner peace from negative external influences.",
	"Through Inheritance, build upon the strong foundation of your past to reach new heights.",
	"Polymorphism shows that you can adapt to take on any form needed for success.",
	"Abstraction reminds us to focus on the grand vision and let go of messy, unnecessary details.",
	"You are not just a blueprint; you are the Object that brings the Class to life!",
	"A well-designed Constructor sets you up for a lifetime of stability.",
	"Don't let Variable Shadowing obscure your true, authentic self. Use 'this' to find your center.",
	"Keep your goals Public, your doubts Private, and your growth Protected.",
	"A NullPointerException in life just means you need to reassign your focus to something real.",
	"Like a Static method, let your achievements stand independently of your circumstances.",
	"Garbage Collection cleans up the past so your memory can focus entirely on the future.",
	"A Class defines your potential, but the Object defines your actions.",
	"Overload your mind with knowledge, but keep your parameters clear.",
	"Override your bad habits with new, improved implementations.",
	"Let your Interfaces define your promises, and your actions fulfill them.",
	"A Constructor executes once, but your Methods create continuous progress.",
	"Be Immutable: don't let external forces secretly change your core values.",
	"Data Hiding is not about secrecy; it's about protecting your integrity.",
	"Like a Getter, listen carefully. Like a Setter, choose exactly what you accept.",
	"A Superclass lays the groundwork, but the Subclass reaches the sky.",
	"Don't get stuck in an Infinite Loop; know when to break and step forward.",
	"Instantiate your dreams today; don't leave them as abstract concepts.",
	"Your Identity is entirely unique in the vast Heap Memory of the universe.",
	"Pass by Value, but live by substance and character.",
	"A Void return doesn't mean failure; the action itself is the reward.",
	"Like the 'this' keyword, always stay true to your current self.",
	"Your Base Class gave you life, but your Subclass writes the story.",
	"Upcast your ambitions to reach the highest Parent type possible.",
	"Downcasting takes effort, just like focusing on the granular details of success.",
	"Every Object is an Instance of greatness waiting to be executed.",
	"Keep your Code Reusability high: learn a lesson once, apply it everywhere.",
	"Avoid Ambiguity in your Naming Conventions and in your life's path.",
	"Your State may change, but your underlying Blueprint remains strong.",
	"Message Passing is the key to both OOP and great human relationships.",
	"The JVM executes your code, but your heart executes your vision.",
	"A Parameter Injector brings fresh perspectives to a newly born Object.",
	"Copy Constructors remind us that imitating good mentors is a great way to start.",
	"Don't let memory leaks drag you down; release the references you no longer need.",
	"Singleton Pattern: Remember, there is only one you in this entire world.",
	"A Default Constructor is given to you, but a Parameterized one is built by you.",
	"Loose Coupling allows you to move freely without being dragged down by others.",
	"High Cohesion means focusing all your energy on doing one thing perfectly.",
	"Black Box Design: Let your success speak for itself without revealing all your struggles.",
	"Defensive Copying protects your vulnerable data from toxic external references.",
	"Your API Design is how the world sees you; make it intuitive and kind.",
	"Refactoring your life is not starting over; it's improving the internal structure.",
	"Just like a Class Boundary, set healthy limits for what you accept.",
	"Pure Functions and pure intentions both lead to predictable, positive outcomes.",
	"A Java Bean encapsulates its state to remain secure and easily transportable.",
	"Side Effects cause bugs in code and chaos in life; stay focused and pure.",
	"Like the 'extends' keyword, stretch beyond your original limits.",
	"The Diamond Problem teaches us that trying to be two conflicting things causes confusion.",
	"The Object Class is the root of everything; find your root and stay grounded.",
	"The 'super' keyword reminds us to consult our origins when we need guidance.",
	"A Final Class cannot be extended, but a flexible mind can grow forever.",
	"Liskov Substitution Principle: Always be ready to step up and fulfill your role.",
	"Fragile Base Classes warn us that a weak foundation threatens everything built upon it.",
	"Package Inheritance teaches that your immediate environment shapes your growth.",
	"Type Checking ensures safety; self-checking ensures personal growth.",
	"Covariant Return Types show that you can always return something better than expected.",
	"Dynamic Binding means you can adapt your response perfectly in the heat of the moment.",
	"Static Binding is preparing your strategy long before the challenge arrives.",
	"The @Override annotation is a promise to do it better than those before you.",
	"Late Binding reminds us that sometimes the best decisions are made at runtime.",
	"Variable Hiding causes confusion; always be transparent with your intentions.",
	"Polymorphic Arrays show that diverse individuals can stand together in one collection.",
	"Open/Closed Principle: Be open to new ideas, but closed to compromising your values.",
	"The Strategy Pattern is knowing that the algorithm to success can always be swapped.",
	"A Factory Pattern produces greatness reliably and consistently.",
	"Signature Supremacy: Let your unique signature be recognized by everyone.",
	"Extensibility is the true mark of brilliant code and an open mind.",
	"Type Erasure removes the fluff and leaves only the concrete truth at runtime.",
	"Generics show that the same logic can solve countless different problems.",
	"Wildcard Generics teach us to be accepting of the unknown.",
	"A Dispatch Table maps your diverse skills to the exact moments they are needed.",
	"Subtyping allows you to seamlessly fit into larger, more complex systems.",
	"Ad-Hoc Polymorphism is fixing problems creatively on the fly.",
	"Compile-Time Polymorphism is the quiet preparation that leads to loud victories.",
	"Abstract Polymorphism means seeing the shared essence in completely different things.",
	"Safe Casting ensures you never force yourself into a role you don't belong in.",
	"An Abstract Method is an empty promise until you step up and implement it.",
	"An Interface is a contract of honor; sign it and fulfill every method.",
	"Partial Abstraction means acknowledging what you know and leaving the rest for later.",
	"Multiple Contracts can be fulfilled if you manage your time and implementations wisely.",
	"Design First: Map out your Abstractions before you write the messy logic of life.",
	"Default Methods teach us that even strict contracts can provide a helping hand.",
	"Marker Interfaces show that sometimes just being tagged for greatness is enough.",
	"A Concrete Class is fully realized, just like a mind that has found its purpose.",
	"Design by Contract: Set clear expectations for yourself and others.",
	"Dependency Inversion: Rely on high-level visions, not low-level distractions.",
	"Interface Segregation: Don't overload yourself with responsibilities you don't need.",
	"The Adapter Pattern proves that any two differences can be bridged with creativity.",
	"The Observer Pattern teaches us to stay alert and react beautifully to the world.",
	"A Runnable Interface means you are primed, packed, and ready to execute your goals.",
	"A Comparable Interface reminds us to measure our progress against our own standards.",
	"An Iterable Interface means you can take life one step at a time, loop by loop.",
	"The Template Method Pattern gives you a structure, but lets you paint the details.",
	"Information Hiding isn't deceit; it's protecting your core processing power.",
	"Coupling Reduction sets you free from the toxic dependencies of the past.",
	"Abstraction is the Zenith of OOP: Master the concept, and the details will follow."
]

static var OOP_QUOTES: Array[String] = []

# ==============================================================================
# --- NON-REPEATING BACKGROUND SYSTEM ---
# ==============================================================================
const BACKGROUND_FOLDER: String = "res://assets/background/"
static var ALL_BACKGROUNDS: Array[Texture2D] = []
static var UNUSED_BACKGROUNDS: Array[Texture2D] = []

# ==============================================================================
# --- CORE COMBAT VARIABLES ---
# ==============================================================================
var round_count: int = 0
var _previous_music_track: AudioStream = null
var _last_arena: PackedScene 
static var battles_won: int = 0
static var consecutive_losses: int = 0 
static var _current_battle_quote: String = "Debug your mind, compile your future!"

@onready var _battler_roster: BattlerRoster
@onready var _combat_container: = $CenterContainer as CenterContainer
@onready var _transition_delay_timer: = $UI/TransitionDelay as Timer
@onready var _ui: = $UI as UICombat

# --- QUIZ TRACKING VARIABLES ---
var _quiz_ui_node: Control
var _quiz_question_label: Label
var _quiz_progress_label: Label
var _quiz_title_label: Label
var _quiz_buttons: Array[Button] = []
var _quiz_questions: Array = []
var _active_quiz_pool: Array = []
var _current_q_idx: int = 0
var _quiz_score: int = 0

# ==============================================================================
# --- TURN AWARENESS UI (TOP CENTER) ---
# ==============================================================================
func _show_turn_notification(msg: String, color_hex: String) -> void:
	var container = MarginContainer.new()
	container.set_anchors_preset(Control.PRESET_TOP_WIDE)
	container.add_theme_constant_override("margin_top", 60)
	container.z_index = 50
	
	var lbl = Label.new()
	lbl.text = msg
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 86)
	lbl.add_theme_color_override("font_color", Color(color_hex))
	lbl.add_theme_constant_override("outline_size", 20)
	lbl.add_theme_color_override("font_outline_color", Color("#ffffff"))
	container.add_child(lbl)
	
	add_child(container)
	
	var tw = create_tween()
	tw.tween_property(container, "modulate:a", 1.0, 0.2)
	tw.tween_interval(1.2)
	tw.tween_property(container, "modulate:a", 0.0, 0.4)
	tw.tween_callback(container.queue_free)

# ==============================================================================
# --- PROCESS LOOP (CONTINUOUSLY FIXES UI TEXT WRAPPING & ALIGNMENTS) ---
# ==============================================================================
func _process(_delta: float) -> void:
	if not is_inside_tree() or get_tree() == null: return
	
	if is_instance_valid(get_tree().root):
		_replace_dialogic_text_once(get_tree().root)
		
	# Continuously ensure the description label format correctly
	if current_state == CombatState.PLAYER_TURN and is_instance_valid(_ui):
		_fix_dynamic_description_labels(_ui)

func _fix_dynamic_description_labels(node: Node) -> void:
	# CRITICAL SAFETY CHECK: Never modify a node that is queued for deletion!
	if not is_instance_valid(node) or node.is_queued_for_deletion():
		return
		
	if node is Label:
		var n_name = node.name.to_lower()
		var p = node.get_parent()
		
		# Description Box UI Lock
		if "desc" in n_name:
			node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			node.clip_text = false
			if "max_lines_visible" in node:
				node.set("max_lines_visible", -1) 
			
			node.add_theme_font_size_override("font_size", 32) 
			node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER 
			node.custom_minimum_size = Vector2(920, 140) 
			
			if is_instance_valid(p) and p is Control:
				p.clip_contents = false
				p.custom_minimum_size.y = 160 
				
		# Buttons UI Lock
		elif "name" in n_name and is_instance_valid(p) and p.name == "Items":
			node.add_theme_font_size_override("font_size", 18)
			if "text_overrun_behavior" in node:
				node.set("text_overrun_behavior", 0) 
			node.clip_text = false
			
	elif node is Button:
		if current_state == CombatState.PLAYER_TURN and node.text.length() > 0:
			node.add_theme_font_size_override("font_size", 18) 
			node.add_theme_constant_override("h_separation", 10) 
			node.add_theme_constant_override("icon_max_width", 26)
			node.custom_minimum_size = Vector2(500, 55) 
			
			if "icon_alignment" in node: node.set("icon_alignment", 0) 
			if "alignment" in node: node.set("alignment", 0)      
			if "expand_icon" in node: node.set("expand_icon", true)
			if "clip_text" in node: node.set("clip_text", false)  
			if "text_overrun_behavior" in node: node.set("text_overrun_behavior", 0) 
			
	# Safely iterate through children
	for i in range(node.get_child_count()):
		var child = node.get_child(i)
		if is_instance_valid(child) and not child.is_queued_for_deletion():
			_fix_dynamic_description_labels(child)

# ==============================================================================
# --- FSM SYSTEM INITIALIZATION ---
# ==============================================================================
func _ready() -> void:
	hide()
	FieldEvents.combat_triggered.connect(func(arena): 
		_last_arena = arena
		change_state(CombatState.SETUP)
	)
	
	if battles_won == 0:
		if Dialogic.timeline_ended.is_connected(_on_first_dialogue_finished) == false:
			Dialogic.timeline_ended.connect(_on_first_dialogue_finished)

func _on_first_dialogue_finished() -> void:
	if not _mission_shown and battles_won == 0 and current_state == CombatState.INACTIVE:
		_mission_shown = true
		_show_mission_on_map()

# ==============================================================================
# --- INITIAL MISSION POPUP ---
# ==============================================================================
func _show_mission_on_map() -> void:
	await get_tree().create_timer(0.5).timeout
	var go_layer = CanvasLayer.new()
	go_layer.layer = 106 
	get_tree().root.add_child(go_layer)
	
	var bg = ColorRect.new()
	bg.color = Color("#e8dbcb") 
	bg.color.a = 0.98
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	go_layer.add_child(bg)
	
	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.add_child(center)
	
	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 35) 
	center.add_child(vbox)
	
	if ResourceLoader.exists("res://assets/logo.png"):
		var logo_rect = TextureRect.new()
		logo_rect.texture = load("res://assets/logo.png") as Texture2D
		logo_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		logo_rect.custom_minimum_size = Vector2(0, 150) 
		vbox.add_child(logo_rect)

	var title = Label.new()
	title.text = "YOUR MISSION"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 96) 
	title.add_theme_color_override("font_color", Color("#4a3525")) 
	title.add_theme_constant_override("outline_size", 12)
	title.add_theme_color_override("font_outline_color", Color("#f4eadd"))
	vbox.add_child(title)
	
	var panel = PanelContainer.new()
	var p_style = StyleBoxFlat.new()
	p_style.bg_color = Color("#f4eadd")
	p_style.border_color = Color("#8c7361")
	p_style.border_width_left = 6; p_style.border_width_right = 6; p_style.border_width_top = 6; p_style.border_width_bottom = 6
	p_style.corner_radius_top_left = 16; p_style.corner_radius_top_right = 16; p_style.corner_radius_bottom_left = 16; p_style.corner_radius_bottom_right = 16
	p_style.content_margin_left = 50; p_style.content_margin_right = 50; p_style.content_margin_top = 40; p_style.content_margin_bottom = 40
	panel.add_theme_stylebox_override("panel", p_style)
	vbox.add_child(panel)

	var instructions = Label.new()
	instructions.text = "Welcome to the Java OOP Quest!\n\nYour goal is to explore the world, defeat Code Monsters and Complete the Quest.\nYou must prove your programming knowledge to survive.\n\nComplete all battles and modules to unlock the Final Quest!"
	instructions.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	instructions.add_theme_font_size_override("font_size", 42) 
	instructions.add_theme_color_override("font_color", Color("#4a3525"))
	panel.add_child(instructions)
	
	var btn_normal = StyleBoxFlat.new()
	btn_normal.bg_color = Color("#4a3525") 
	btn_normal.corner_radius_top_left = 12; btn_normal.corner_radius_top_right = 12
	btn_normal.corner_radius_bottom_left = 12; btn_normal.corner_radius_bottom_right = 12
	var btn_hover = btn_normal.duplicate(); btn_hover.bg_color = Color("#6b4c3a") 
	
	var btn_start = Button.new(); btn_start.text = "Accept Mission"
	btn_start.custom_minimum_size = Vector2(400, 90) 
	btn_start.focus_mode = Control.FOCUS_ALL 
	btn_start.add_theme_stylebox_override("normal", btn_normal); btn_start.add_theme_stylebox_override("hover", btn_hover); btn_start.add_theme_stylebox_override("pressed", btn_normal)
	btn_start.add_theme_font_size_override("font_size", 42); btn_start.add_theme_color_override("font_color", Color("#f0e6d2")) 
	vbox.add_child(btn_start)

	btn_start.pressed.connect(func():
		go_layer.queue_free()
	)

	await get_tree().create_timer(0.05).timeout
	btn_start.grab_focus()

func change_state(new_state: CombatState) -> void:
	current_state = new_state
	match current_state:
		CombatState.SETUP: _state_setup()
		CombatState.ROUND_START: _state_round_start()
		CombatState.PLAYER_TURN: _state_player_turn()
		CombatState.EXECUTE_ACTION: _state_execute_action()
		CombatState.CHECK_CONDITIONS: _state_check_conditions()
		CombatState.VICTORY: _state_victory()
		CombatState.DEFEAT: _state_defeat()
		CombatState.QUIZ_MODE: _state_quiz_mode()
		CombatState.CLEANUP: _state_cleanup()

# ==============================================================================
# --- PRE-BATTLE: HOW TO PLAY MANUAL ---
# ==============================================================================
func _show_manual_and_wait() -> void:
	var go_layer = CanvasLayer.new()
	go_layer.layer = 105 
	add_child(go_layer)
	
	var bg = ColorRect.new()
	bg.color = Color("#e8dbcb") 
	bg.color.a = 0.95
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	go_layer.add_child(bg)
	
	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.add_child(center)
	
	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 25) 
	center.add_child(vbox)

	if ResourceLoader.exists("res://assets/logo.png"):
		var logo_rect = TextureRect.new()
		logo_rect.texture = load("res://assets/logo.png") as Texture2D
		logo_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		logo_rect.custom_minimum_size = Vector2(0, 150) 
		vbox.add_child(logo_rect)
	
	var title = Label.new()
	title.text = "HOW TO PLAY"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 96) 
	title.add_theme_color_override("font_color", Color("#4a3525")) 
	title.add_theme_constant_override("outline_size", 12)
	title.add_theme_color_override("font_outline_color", Color("#f4eadd"))
	vbox.add_child(title)
	
	var panel = PanelContainer.new()
	var p_style = StyleBoxFlat.new()
	p_style.bg_color = Color("#f4eadd")
	p_style.border_color = Color("#8c7361")
	p_style.border_width_left = 6; p_style.border_width_right = 6; p_style.border_width_top = 6; p_style.border_width_bottom = 6
	p_style.corner_radius_top_left = 12; p_style.corner_radius_top_right = 12; p_style.corner_radius_bottom_left = 12; p_style.corner_radius_bottom_right = 12
	p_style.content_margin_left = 40; p_style.content_margin_right = 40; p_style.content_margin_top = 40; p_style.content_margin_bottom = 40
	panel.add_theme_stylebox_override("panel", p_style)
	vbox.add_child(panel)

	var instructions = Label.new()
	instructions.text = "1. Read the OOP Concept definition at the bottom.\n2. Select the matching term from your Action Menu.\n3. Answer correctly to damage the monster.\n4. Defeat the monster to advance to the next module!"
	instructions.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	instructions.add_theme_font_size_override("font_size", 42) 
	instructions.add_theme_color_override("font_color", Color("#4a3525"))
	panel.add_child(instructions)
	
	var btn_normal = StyleBoxFlat.new()
	btn_normal.bg_color = Color("#4a3525") 
	btn_normal.corner_radius_top_left = 12; btn_normal.corner_radius_top_right = 12
	btn_normal.corner_radius_bottom_left = 12; btn_normal.corner_radius_bottom_right = 12
	var btn_hover = btn_normal.duplicate(); btn_hover.bg_color = Color("#6b4c3a") 
	
	var btn_start = Button.new(); btn_start.text = "Start Battle"
	btn_start.custom_minimum_size = Vector2(400, 90) 
	btn_start.focus_mode = Control.FOCUS_ALL 
	btn_start.add_theme_stylebox_override("normal", btn_normal); btn_start.add_theme_stylebox_override("hover", btn_hover); btn_start.add_theme_stylebox_override("pressed", btn_normal)
	btn_start.add_theme_font_size_override("font_size", 48); btn_start.add_theme_color_override("font_color", Color("#f0e6d2")) 
	vbox.add_child(btn_start)

	btn_start.pressed.connect(func():
		_manual_closed.emit()
		go_layer.queue_free()
	)

	await get_tree().create_timer(0.05).timeout
	btn_start.grab_focus()
	await _manual_closed

# ==============================================================================
# --- FSM STATE: SETUP ---
# ==============================================================================
func _state_setup() -> void:
	if not is_inside_tree(): return
	await Transition.cover(0.2)
	
	if not is_inside_tree() or get_tree() == null: return
	
	_combat_resolved_as_win = false 
	
	show()
	var new_arena := _last_arena.instantiate()
	var combat_arena: CombatArena = new_arena
	
	_apply_unique_background(combat_arena)
	_combat_container.add_child(combat_arena)
	_battler_roster = combat_arena.get_battler_roster()
	
	_merge_and_remove_nutsy()
	
	for player in _battler_roster.get_player_battlers():
		if player.get("stats") != null:
			player.stats.max_health = 300
			player.stats.health = 300
	
	# UPDATED: Scale based on 8 ghosts instead of 6!
	var battle_number = (battles_won % 8) + 1 
	var enemy_tex_path = "res://assets/enemies/e%d.png" % battle_number
	var scale_factor = battles_won 
	
	for enemy in _battler_roster.get_enemy_battlers():
		if ResourceLoader.exists(enemy_tex_path):
			var enemy_tex = load(enemy_tex_path) as Texture2D
			if enemy_tex: _replace_battler_sprite(enemy, enemy_tex)
				
		if enemy.stats:
			# ==================================================================
			# ENEMY BALANCING: Severely reduced HP gain (5%). Zero attack gain.
			# ==================================================================
			var hp_boost = int(enemy.stats.max_health * (0.05 * scale_factor))
			enemy.stats.max_health += hp_boost
			enemy.stats.health = enemy.stats.max_health 
			
			enemy.stats.hit_chance += min(0.5 * scale_factor, 10.0)
	
	if not is_inside_tree() or get_tree() == null: return
	await get_tree().process_frame
	
	if is_instance_valid(_ui):
		_ui.setup(_battler_roster)

	Transition.clear.call_deferred(0.2)
	await Transition.finished
	
	await _show_manual_and_wait()

	if _previous_music_track == null:
		_previous_music_track = Music.get_playing_track()
	Music.play(combat_arena.music)

	CombatEvents.combat_initiated.emit()

	_ui.animation.play("fade_in")
	await _ui.animation.animation_finished
	
	_pick_new_quote_for_battle()
	
	# UPDATED: Handles 8 distinct monsters
	var ghost_index = (battles_won % 8)
	var module_num = ghost_index + 1
	var monster_name = ""
	
	match ghost_index:
		0: monster_name = "Java Constructor Monster"
		1: monster_name = "Basic Java OOP Monster"
		2: monster_name = "Encapsulation Monster"
		3: monster_name = "Inheritance Monster"
		4: monster_name = "Polymorphism Monster"
		5: monster_name = "Abstraction Monster"
		6: monster_name = "Master OOP Monster"
		7: monster_name = "Final Java Boss"
		
	var intro_events: Array[String] = []
	intro_events.append("A wild " + monster_name + " approaches!")
	
	if battles_won >= 8:
		intro_events.append("The Final Quest continues! Defeat the monster to proceed!")
	else:
		intro_events.append("Prepare yourself to be tested on Module " + str(module_num) + "!")
	
	var intro_timeline: DialogicTimeline = DialogicTimeline.new()
	intro_timeline.events = intro_events
	
	Dialogic.start_timeline(intro_timeline)
	await Dialogic.timeline_ended
	
	round_count = 0
	change_state.call_deferred(CombatState.ROUND_START)

# ==============================================================================
# --- FSM STATE: ROUND START ---
# ==============================================================================
func _state_round_start() -> void:
	round_count += 1
	for battler in _battler_roster.find_live_battlers(_battler_roster.get_enemy_battlers()):
		if battler.ai != null:
			battler.ai.select_action(battler)
	
	change_state.call_deferred(CombatState.PLAYER_TURN)

# ==============================================================================
# --- FSM STATE: PLAYER TURN ---
# ==============================================================================
func _state_player_turn() -> void:
	var player_battlers: = _battler_roster.get_player_battlers()
	var remaining_battlers: = _battler_roster.find_battlers_needing_actions(player_battlers)
	
	if remaining_battlers.is_empty():
		CombatEvents.player_battler_selected.emit(null)
		change_state.call_deferred(CombatState.CHECK_CONDITIONS)
		return
	
	var next_player_battler: Battler = remaining_battlers.front()
	
	_show_turn_notification("PLAYER'S TURN!", "#2ecc71")
	
	next_player_battler.action_cached.connect(
		(func _on_selected_battler_action_cached(battler: Battler) -> void:
			if battler.cached_action == null:
				var battlers: = _battler_roster.get_player_battlers()
				var index: = battlers.find(battler)
				if index > 0:
					battlers[index-1].cached_action = null
			
			if not is_instance_valid(battler): return
			await battler.anim.move_to_rest(0.15)
			
			if not is_inside_tree() or get_tree() == null: return
			change_state(CombatState.PLAYER_TURN) 
			).bind(next_player_battler), 
		CONNECT_DEFERRED | CONNECT_ONE_SHOT)
	
	await next_player_battler.anim.move_forward(0.15)
	
	if not next_player_battler.has_meta("full_skill_deck"):
		next_player_battler.set_meta("full_skill_deck", next_player_battler.actions.duplicate())

	var deck = next_player_battler.get_meta("full_skill_deck")
	var temp_deck = deck.duplicate() 
	temp_deck.shuffle()
	
	var fallback_icon = null
	for a in deck:
		if a.get("icon") != null:
			fallback_icon = a.get("icon")
			break

	var pool = []
	# UPDATED: Pulls the correct action pool for all 8 levels!
	var ghost_index = battles_won % 8
	match ghost_index:
		0: pool = BattlerAction.DATASET_CONSTRUCTOR.duplicate()
		1: pool = BattlerAction.DATASET_BASIC_OOP.duplicate()
		2: pool = BattlerAction.DATASET_ENCAPSULATION.duplicate()
		3: pool = BattlerAction.DATASET_INHERITANCE.duplicate()
		4: pool = BattlerAction.DATASET_POLYMORPHISM.duplicate()
		5: pool = BattlerAction.DATASET_ABSTRACTION.duplicate()
		6, 7:
			# Levels 7 and 8 test the player on ALL modules combined!
			pool = BattlerAction.DATASET_CONSTRUCTOR.duplicate()
			pool.append_array(BattlerAction.DATASET_BASIC_OOP)
			pool.append_array(BattlerAction.DATASET_ENCAPSULATION)
			pool.append_array(BattlerAction.DATASET_INHERITANCE)
			pool.append_array(BattlerAction.DATASET_POLYMORPHISM)
			pool.append_array(BattlerAction.DATASET_ABSTRACTION)
	
	pool.shuffle()

	next_player_battler.actions.clear()
	
	for i in range(min(2, temp_deck.size())):
		var act = temp_deck[i] 
		
		if act.get("icon") == null and fallback_icon != null:
			act.set("icon", fallback_icon)
		
		if i < pool.size():
			var full_name = pool[i]["name"]
			act.set("label", full_name)
			act.set("description", pool[i]["desc"])
			act.set("name", full_name)
			act.resource_name = full_name
			
		next_player_battler.actions.append(act)

	CombatEvents.player_battler_selected.emit(next_player_battler)
	_force_ui_focus()

func _force_ui_focus() -> void:
	await get_tree().create_timer(0.05).timeout
	if not is_inside_tree() or get_tree() == null: return
	if not is_instance_valid(_ui): return
	
	var all_buttons = _find_all_buttons(_ui)
	for btn in all_buttons:
		if is_instance_valid(btn) and btn.visible and not btn.disabled:
			btn.focus_mode = Control.FOCUS_ALL 
			btn.grab_focus()
			return

func _find_all_buttons(node: Node) -> Array:
	var btns = []
	if node is BaseButton: 
		btns.append(node)
	for child in node.get_children():
		btns.append_array(_find_all_buttons(child))
	return btns

# ==============================================================================
# --- FSM STATE: CHECK CONDITIONS ---
# ==============================================================================
func _state_check_conditions() -> void:
	if _battler_roster.are_battlers_defeated(_battler_roster.get_player_battlers()):
		change_state.call_deferred(CombatState.DEFEAT)
		return
	elif _battler_roster.are_battlers_defeated(_battler_roster.get_enemy_battlers()):
		change_state.call_deferred(CombatState.VICTORY)
		return

	change_state.call_deferred(CombatState.EXECUTE_ACTION)

# ==============================================================================
# --- FSM STATE: EXECUTE ACTION ---
# ==============================================================================
func _state_execute_action() -> void:
	var next_actor: = _get_next_actor()
	if next_actor == null:
		change_state.call_deferred(CombatState.ROUND_START)
		return
		
	if next_actor in _battler_roster.get_enemy_battlers():
		_show_turn_notification("MONSTER IS ATTACKING!", "#e74c3c")
		await get_tree().create_timer(1.2).timeout
		
	if next_actor.cached_action != null and next_actor in _battler_roster.get_player_battlers():
		var act = next_actor.cached_action
		var s_name = str(act.get_script().resource_path).to_lower() if act.get_script() else ""
		var r_name = str(act.resource_name).to_lower()
		var c_name = str(act.get_class()).to_lower()
		
		var is_power_up = false
		for kw in ["power", "buff", "boost", "enhance", "stat_up"]:
			if kw in s_name or kw in r_name or kw in c_name:
				is_power_up = true
				break
				
		if is_power_up and next_actor.get("stats"):
			next_actor.stats.attack += 100
	
	next_actor.turn_finished.connect(func(): change_state(CombatState.CHECK_CONDITIONS), CONNECT_DEFERRED | CONNECT_ONE_SHOT)
	next_actor.act()

# ==============================================================================
# --- FSM STATE: VICTORY ---
# ==============================================================================
func _state_victory() -> void:
	_combat_resolved_as_win = true 
	
	_ui.animation.play("fade_out")
	await _ui.animation.animation_finished
	
	battles_won += 1
	consecutive_losses = 0
	
	for player in _battler_roster.get_player_battlers():
		if is_instance_valid(player) and player.get("stats"):
			player.stats.max_health += 15 
			player.stats.health = player.stats.max_health 
			if "attack" in player.stats:
				player.stats.attack += 10 
				
	# UPDATED: Checks for all 8 battles won
	if battles_won > 8:
		_current_battle_quote = "Victory! The OOP Modules are fully mastered.\n\nComplete The Final Quest to Finish the game!"
		await _display_combat_results_dialog(true)
		change_state(CombatState.CLEANUP)
	else:
		change_state(CombatState.QUIZ_MODE)

# ==============================================================================
# --- FSM STATE: DEFEAT ---
# ==============================================================================
func _state_defeat() -> void:
	_ui.animation.play("fade_out")
	await _ui.animation.animation_finished
	
	consecutive_losses += 1
	await _display_combat_results_dialog(false)
	
	Transition.clear.call_deferred(0.2)
	_show_game_over_ui()

# ==============================================================================
# --- FSM STATE: MODULE-CENTRIC QUIZ MODE ---
# ==============================================================================
func _state_quiz_mode() -> void:
	_start_dynamic_oop_quiz()

func _start_dynamic_oop_quiz() -> void:
	_quiz_score = 0
	_current_q_idx = 0
	_quiz_questions.clear()
	
	# UPDATED: Setup proper arrays for 8 levels
	var ghost_index = (battles_won - 1) % 8
	var module_title = ""
	
	match ghost_index:
		0: 
			_active_quiz_pool = BattlerAction.DATASET_CONSTRUCTOR.duplicate()
			module_title = "Module 1: Java Constructor"
		1: 
			_active_quiz_pool = BattlerAction.DATASET_BASIC_OOP.duplicate()
			module_title = "Module 2: Basic Java OOP"
		2: 
			_active_quiz_pool = BattlerAction.DATASET_ENCAPSULATION.duplicate()
			module_title = "Module 3: Encapsulation"
		3: 
			_active_quiz_pool = BattlerAction.DATASET_INHERITANCE.duplicate()
			module_title = "Module 4: Inheritance"
		4: 
			_active_quiz_pool = BattlerAction.DATASET_POLYMORPHISM.duplicate()
			module_title = "Module 5: Polymorphism"
		5: 
			_active_quiz_pool = BattlerAction.DATASET_ABSTRACTION.duplicate()
			module_title = "Module 6: Abstraction"
		6:
			_active_quiz_pool = BattlerAction.DATASET_CONSTRUCTOR.duplicate()
			_active_quiz_pool.append_array(BattlerAction.DATASET_BASIC_OOP)
			_active_quiz_pool.append_array(BattlerAction.DATASET_ENCAPSULATION)
			_active_quiz_pool.append_array(BattlerAction.DATASET_INHERITANCE)
			_active_quiz_pool.append_array(BattlerAction.DATASET_POLYMORPHISM)
			_active_quiz_pool.append_array(BattlerAction.DATASET_ABSTRACTION)
			module_title = "Module 7: Advanced Review"
		7:
			_active_quiz_pool = BattlerAction.DATASET_CONSTRUCTOR.duplicate()
			_active_quiz_pool.append_array(BattlerAction.DATASET_BASIC_OOP)
			_active_quiz_pool.append_array(BattlerAction.DATASET_ENCAPSULATION)
			_active_quiz_pool.append_array(BattlerAction.DATASET_INHERITANCE)
			_active_quiz_pool.append_array(BattlerAction.DATASET_POLYMORPHISM)
			_active_quiz_pool.append_array(BattlerAction.DATASET_ABSTRACTION)
			module_title = "Module 8: The Final Exam"

	_active_quiz_pool.shuffle()
	_quiz_questions = _active_quiz_pool.slice(0, 10)
			
	_quiz_ui_node = ColorRect.new(); _quiz_ui_node.color = Color("#e8dbcb"); _quiz_ui_node.color.a = 0.85 
	_quiz_ui_node.modulate.a = 0.0; _quiz_ui_node.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_quiz_ui_node)
	
	create_tween().tween_property(_quiz_ui_node, "modulate:a", 1.0, 0.5)
	
	var margin_container = MarginContainer.new()
	margin_container.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin_container.add_theme_constant_override("margin_left", 20); margin_container.add_theme_constant_override("margin_right", 20)
	margin_container.add_theme_constant_override("margin_top", 10); margin_container.add_theme_constant_override("margin_bottom", 10)
	_quiz_ui_node.add_child(margin_container)
	
	var vbox = VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER; vbox.add_theme_constant_override("separation", 10) 
	margin_container.add_child(vbox)
	
	if ResourceLoader.exists("res://assets/logo.png"):
		var logo_rect = TextureRect.new(); logo_rect.texture = load("res://assets/logo.png")
		logo_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; logo_rect.custom_minimum_size = Vector2(0, 70) 
		vbox.add_child(logo_rect)
	
	_quiz_title_label = Label.new()
	_quiz_title_label.text = "Topic: " + module_title
	_quiz_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; _quiz_title_label.add_theme_font_size_override("font_size", 56) 
	_quiz_title_label.add_theme_color_override("font_color", Color("#4a3525")); _quiz_title_label.add_theme_constant_override("outline_size", 8)
	_quiz_title_label.add_theme_color_override("font_outline_color", Color("#f4eadd"))
	vbox.add_child(_quiz_title_label)
	
	_quiz_progress_label = Label.new(); _quiz_progress_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_quiz_progress_label.add_theme_font_size_override("font_size", 36) 
	_quiz_progress_label.add_theme_color_override("font_color", Color("#4a3525")) 
	_quiz_progress_label.add_theme_constant_override("outline_size", 6); _quiz_progress_label.add_theme_color_override("font_outline_color", Color("#f4eadd"))
	vbox.add_child(_quiz_progress_label)
	
	var q_panel = PanelContainer.new()
	var q_style = StyleBoxFlat.new(); q_style.bg_color = Color("#f4eadd"); q_style.border_color = Color("#8c7361") 
	q_style.border_width_left = 4; q_style.border_width_right = 4; q_style.border_width_top = 4; q_style.border_width_bottom = 4
	q_style.corner_radius_top_left = 12; q_style.corner_radius_top_right = 12; q_style.corner_radius_bottom_left = 12; q_style.corner_radius_bottom_right = 12
	q_style.content_margin_left = 40; q_style.content_margin_right = 40; q_style.content_margin_top = 25; q_style.content_margin_bottom = 25
	q_panel.add_theme_stylebox_override("panel", q_style)
	vbox.add_child(q_panel)
	
	_quiz_question_label = Label.new(); _quiz_question_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_quiz_question_label.custom_minimum_size = Vector2(1100, 240) 
	_quiz_question_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_quiz_question_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; _quiz_question_label.add_theme_font_size_override("font_size", 50) 
	_quiz_question_label.add_theme_color_override("font_color", Color("#4a3525")) 
	q_panel.add_child(_quiz_question_label)
	
	var grid_center = CenterContainer.new(); vbox.add_child(grid_center)
	var grid = GridContainer.new(); grid.columns = 2
	grid.add_theme_constant_override("h_separation", 20); grid.add_theme_constant_override("v_separation", 15) 
	grid_center.add_child(grid)
	
	var btn_normal = StyleBoxFlat.new(); btn_normal.bg_color = Color("#4a3525") 
	btn_normal.corner_radius_top_left = 10; btn_normal.corner_radius_top_right = 10
	btn_normal.corner_radius_bottom_left = 10; btn_normal.corner_radius_bottom_right = 10
	var btn_hover = btn_normal.duplicate(); btn_hover.bg_color = Color("#6b4c3a") 
	
	_quiz_buttons.clear()
	for i in range(4):
		var btn = Button.new(); btn.custom_minimum_size = Vector2(500, 110) 
		btn.focus_mode = Control.FOCUS_ALL 
		btn.add_theme_stylebox_override("normal", btn_normal); btn.add_theme_stylebox_override("hover", btn_hover); btn.add_theme_stylebox_override("pressed", btn_normal)
		btn.add_theme_font_size_override("font_size", 38); btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART 
		btn.add_theme_color_override("font_color", Color("#f0e6d2")); btn.pressed.connect(self._on_quiz_answer.bind(btn))
		grid.add_child(btn); _quiz_buttons.append(btn)
		
	_load_quiz_question()

func _load_quiz_question() -> void:
	if _current_q_idx > 0:
		var out_tween = create_tween().set_parallel(true)
		out_tween.tween_property(_quiz_question_label, "modulate:a", 0.0, 0.15)
		for btn in _quiz_buttons: out_tween.tween_property(btn, "modulate:a", 0.0, 0.15)
		await out_tween.finished
		if not is_inside_tree() or get_tree() == null: return

	_quiz_progress_label.text = "Question " + str(_current_q_idx + 1) + " of 10   |   Score: " + str(_quiz_score) + "   |   (Need 7 to pass)"
	var current_q = _quiz_questions[_current_q_idx]
	_quiz_question_label.text = "Identify this Concept:\n\n\"" + current_q["desc"] + "\""
	
	var all_names = []
	for l in _active_quiz_pool: all_names.append(l["name"])
		
	var wrong_answers = []; all_names.shuffle()
	for n in all_names:
		if n != current_q["name"] and not wrong_answers.has(n):
			wrong_answers.append(n)
			if wrong_answers.size() >= 3: break
				
	var choices = [current_q["name"]]
	choices.append_array(wrong_answers); choices.shuffle()
	for i in range(4): _quiz_buttons[i].text = choices[i]
		
	_quiz_question_label.modulate.a = 0.0
	for btn in _quiz_buttons: btn.modulate.a = 0.0
		
	var in_tween = create_tween().set_parallel(true)
	in_tween.tween_property(_quiz_question_label, "modulate:a", 1.0, 0.3)
	for i in range(4): in_tween.tween_property(_quiz_buttons[i], "modulate:a", 1.0, 0.3).set_delay(i * 0.05)
	
	await in_tween.finished
	if not is_inside_tree() or get_tree() == null: return
	
	if _quiz_buttons.size() > 0 and is_instance_valid(_quiz_buttons[0]):
		_quiz_buttons[0].grab_focus()
		
func _on_quiz_answer(btn: Button) -> void:
	if btn.text == _quiz_questions[_current_q_idx]["name"]: _quiz_score += 1
	_current_q_idx += 1
	
	if _current_q_idx < 10: 
		_load_quiz_question()
	else:
		if is_instance_valid(_quiz_ui_node):
			_quiz_ui_node.queue_free()
		
		var current_level = battles_won
		
		if _quiz_score >= 7:
			# UPDATED: Checks for Level 8 completely to finish the game
			if current_level == 8:
				_current_battle_quote = "LEVEL 8 COMPLETE!\nYou scored %d/10!\n\nComplete The Final Quest to Finish the game!" % [_quiz_score]
			else:
				_current_battle_quote = "LEVEL %d COMPLETE!\nKnowledge is power! You scored %d/10 on this module!" % [current_level, _quiz_score]
			
			await _display_combat_results_dialog(true)
			change_state(CombatState.CLEANUP)
		else:
			battles_won -= 1 
			consecutive_losses += 1
			_current_battle_quote = "You only scored %d/10. Study Level %d carefully and try again!" % [_quiz_score, current_level]
			await _display_combat_results_dialog(false)
			Transition.clear.call_deferred(0.2)
			_show_game_over_ui()

# ==============================================================================
# --- FSM STATE: CLEANUP ---
# ==============================================================================
func _state_cleanup() -> void:
	_battler_roster = null
	_transition_delay_timer.start()
	await _transition_delay_timer.timeout
	
	await Transition.cover(0.2)
	hide()
	
	for child in _combat_container.get_children():
		child.free()

	if Music and _previous_music_track:
		Music.play(_previous_music_track)
	_previous_music_track = null

	CombatEvents.combat_finished.emit(_combat_resolved_as_win)
	current_state = CombatState.INACTIVE

# ==============================================================================
# --- BACKGROUNDS SYSTEM ---
# ==============================================================================
static func _init_backgrounds() -> void:
	if not ALL_BACKGROUNDS.is_empty(): return
	var dir = DirAccess.open(BACKGROUND_FOLDER)
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if not dir.current_is_dir():
				var clean_name = file_name.replace(".import", "")
				var ext = clean_name.get_extension().to_lower()
				if ext in ["png", "jpg", "jpeg", "webp"]:
					var full_path = BACKGROUND_FOLDER + clean_name
					if ResourceLoader.exists(full_path):
						var tex = load(full_path) as Texture2D
						if tex and not ALL_BACKGROUNDS.has(tex): ALL_BACKGROUNDS.append(tex)
			file_name = dir.get_next()

func _apply_unique_background(arena_node: Node) -> void:
	_init_backgrounds()
	if ALL_BACKGROUNDS.is_empty(): return
	if UNUSED_BACKGROUNDS.is_empty():
		UNUSED_BACKGROUNDS = ALL_BACKGROUNDS.duplicate()
		UNUSED_BACKGROUNDS.shuffle()
	var current_bg_texture = UNUSED_BACKGROUNDS.pop_back()
	var bg_node = arena_node.get_node_or_null("Background")
	if bg_node == null: bg_node = arena_node.get_node_or_null("BG")
	if bg_node:
		if bg_node is Sprite2D: bg_node.texture = current_bg_texture
		elif bg_node is TextureRect: bg_node.texture = current_bg_texture

func _pick_new_quote_for_battle() -> void:
	if OOP_QUOTES.is_empty(): OOP_QUOTES = MASTER_OOP_QUOTES.duplicate()
	var index = randi() % OOP_QUOTES.size()
	_current_battle_quote = OOP_QUOTES[index]
	OOP_QUOTES.remove_at(index) 

func _replace_dialogic_text_once(node: Node) -> void:
	if not is_instance_valid(node) or node.is_queued_for_deletion():
		return
		
	if node is Label or node is RichTextLabel:
		var text_lower = node.text.to_lower()
		if "wanted to find some coins" in text_lower or "animasl" in text_lower:
			node.text = _current_battle_quote
			
	for i in range(node.get_child_count()):
		var child = node.get_child(i)
		if is_instance_valid(child) and not child.is_queued_for_deletion():
			_replace_dialogic_text_once(child)

# ==============================================================================
# --- COMBAT LOGIC HELPERS ---
# ==============================================================================
func _get_next_actor() -> Battler:
	var battlers: = _battler_roster.get_battlers()
	var ready_to_act_battlers: = _battler_roster.find_ready_to_act_battlers(battlers)
	if ready_to_act_battlers.is_empty(): return null
	ready_to_act_battlers.sort_custom(Battler.sort)
	return ready_to_act_battlers.front()

func _buff_healing_skills(battler: Node) -> void:
	if not "actions" in battler: return
	var new_heal_amount = 90 + (battles_won * 20) 
	for act in battler.actions:
		var script_name = str(act.get_script().resource_path).to_lower() if act.get_script() else ""
		var res_name = str(act.resource_name).to_lower() if act.resource_name else ""
		var class_name_str = str(act.get_class())
		if "heal" in script_name or "heal" in res_name or "Heal" in class_name_str:
			for prop in ["heal_amount", "amount", "base_amount", "base_heal", "power", "value", "health_restored"]:
				if prop in act: act.set(prop, new_heal_amount) 

func _merge_and_remove_nutsy() -> void:
	var player_battlers = _battler_roster.get_player_battlers()
	var baloo: Node = null
	var nutsy: Node = null
	for battler in player_battlers:
		var b_name = battler.name.to_lower()
		if battler.get("stats") and battler.stats.get("character_name"): b_name += battler.stats.character_name.to_lower()
		if "baloo" in b_name: baloo = battler
		elif "matsy" in b_name or "kate" in b_name or "nutsy" in b_name: nutsy = battler
	if baloo != null and nutsy != null:
		if baloo.get("stats") != null and nutsy.get("stats") != null:
			if "attack" in baloo.stats and "attack" in nutsy.stats: baloo.stats.attack += nutsy.stats.attack
			if "defense" in baloo.stats and "defense" in nutsy.stats: baloo.stats.defense += nutsy.stats.defense
			if "speed" in baloo.stats and "speed" in nutsy.stats: baloo.stats.speed += nutsy.stats.speed
		if "actions" in baloo and "actions" in nutsy:
			for act in nutsy.actions:
				if "battler" in act: act.battler = baloo
				if "source" in act: act.source = baloo
				if not baloo.actions.has(act): baloo.actions.append(act)
			nutsy.actions.clear()
			_buff_healing_skills(baloo)
			baloo.set_meta("full_skill_deck", baloo.actions.duplicate())
		nutsy.queue_free()

func _replace_battler_sprite(node: Node, tex: Texture2D) -> void:
	if node is Sprite2D: node.texture = tex
	for child in node.get_children(): _replace_battler_sprite(child, tex)

# ==============================================================================
# --- DIALOG & GAME OVER UI ---
# ==============================================================================
func _display_combat_results_dialog(is_player_victory: bool):
	var player_party_leader_name: = _battler_roster.get_player_battlers()[0].name
	var events: Array[String] = []
	
	if is_player_victory:
		events.append("%s's party survived the encounter!" % player_party_leader_name)
		events.append(_current_battle_quote)
	else:
		events.append("%s's party failed the Battle!" % player_party_leader_name)
		if consecutive_losses >= 2: 
			events.append("Don't give up! Remember this:\n\n" + _current_battle_quote)
		else:
			events.append(_current_battle_quote)
			
	var combat_rewards_timeline: DialogicTimeline = DialogicTimeline.new()
	combat_rewards_timeline.events = events
	
	Dialogic.start_timeline(combat_rewards_timeline)
	
	var timer = Timer.new()
	timer.wait_time = 0.1
	timer.autostart = true
	timer.timeout.connect(func(): 
		if is_inside_tree() and get_tree() and is_instance_valid(get_tree().root):
			_replace_dialogic_text_once(get_tree().root)
	)
	add_child(timer)
	
	await Dialogic.timeline_ended
	if is_instance_valid(timer):
		timer.queue_free()

func _show_game_over_ui() -> void:
	var go_layer = CanvasLayer.new()
	go_layer.layer = 100 
	get_tree().root.add_child(go_layer)
	
	var bg = ColorRect.new()
	bg.color = Color("#e8dbcb") 
	bg.color.a = 0.65
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	go_layer.add_child(bg)
	
	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.add_child(center)
	
	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 25) 
	center.add_child(vbox)
	
	var logo_path = "res://assets/logo.png"
	if ResourceLoader.exists(logo_path):
		var logo_tex = load(logo_path) as Texture2D
		var logo_rect = TextureRect.new(); logo_rect.texture = logo_tex
		logo_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; logo_rect.custom_minimum_size = Vector2(0, 150) 
		vbox.add_child(logo_rect)
	
	var title = Label.new()
	title.text = "FAILED MODULE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 56) 
	title.add_theme_color_override("font_color", Color("#4a3525")) 
	title.add_theme_constant_override("outline_size", 10)
	title.add_theme_color_override("font_outline_color", Color("#f4eadd"))
	vbox.add_child(title)
	
	var btn_normal = StyleBoxFlat.new()
	btn_normal.bg_color = Color("#4a3525") 
	btn_normal.corner_radius_top_left = 12; btn_normal.corner_radius_top_right = 12
	btn_normal.corner_radius_bottom_left = 12; btn_normal.corner_radius_bottom_right = 12
	
	var btn_hover = btn_normal.duplicate(); btn_hover.bg_color = Color("#6b4c3a") 
	
	# ONLY ONE BUTTON ALLOWED NOW: REMATCH
	var btn_rematch = Button.new(); btn_rematch.text = "Rematch"
	btn_rematch.custom_minimum_size = Vector2(400, 80) 
	btn_rematch.focus_mode = Control.FOCUS_ALL 
	btn_rematch.add_theme_stylebox_override("normal", btn_normal); btn_rematch.add_theme_stylebox_override("hover", btn_hover); btn_rematch.add_theme_stylebox_override("pressed", btn_normal)
	btn_rematch.add_theme_font_size_override("font_size", 32); btn_rematch.add_theme_color_override("font_color", Color("#f0e6d2")) 
	vbox.add_child(btn_rematch)

	btn_rematch.pressed.connect(func():
		go_layer.queue_free()
		Transition.clear.call_deferred(0.1) 
		for child in _combat_container.get_children(): child.free()
		change_state(CombatState.SETUP)
	)
	
	await get_tree().create_timer(0.05).timeout
	if is_instance_valid(btn_rematch):
		btn_rematch.grab_focus()
