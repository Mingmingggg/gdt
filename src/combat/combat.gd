## The Combat class manages combat logic from beginning to end using an FSM.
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

# Anti-cheat and Mission Trackers
var _combat_resolved_as_win: bool = false 
var _mission_shown: bool = false 

# Analytics Trackers
var analytics_http: HTTPRequest
var _battle_start_time: float = 0.0
var _time_taken: int = 0
var _analytics_saved: bool = false 

# ==============================================================================
# --- QUIZ TRACKING VARIABLES ---
# ==============================================================================
var _quiz_ui_node: Control
var _quiz_question_label: Label
var _quiz_progress_label: Label
var _quiz_title_label: Label
var _quiz_buttons: Array[Button] = []
var _quiz_questions: Array = []
var _current_q_idx: int = 0
var _current_module_title: String = ""

# Trackers for the exactly 20-item format (10 desc + 10 coding)
var _quiz_score_part1: int = 0 # Out of 10 items
var _quiz_score_part2: int = 0 # Out of 10 items

var _current_turn_challenge: Dictionary = {}

# ==============================================================================
# --- EXPANDED 20-ITEM DATASET: CODE COMPLETION & BUG FIX ---
# ==============================================================================
var ALL_QUIZ_QUESTIONS: Dictionary = {
	0: [ # Module 1: Java Constructor
		{"type": "Code Completion", "prompt": "public _____() { \n  // constructor body \n}", "answer": "ClassName", "wrong": ["void", "static", "Object"]},
		{"type": "Bug Fix", "prompt": "public void Student() { }\n// What must be removed to make this a valid constructor?", "answer": "void", "wrong": ["public", "Student", "()"]},
		{"type": "Code Completion", "prompt": "_____ this.name = name;\n// Used to call another constructor", "answer": "this();", "wrong": ["super();", "new();", "return;"]},
		{"type": "Bug Fix", "prompt": "Student obj = Student();\n// What keyword is missing?", "answer": "new", "wrong": ["class", "this", "super"]},
		{"type": "Code Completion", "prompt": "public Car(String brand) { \n  _____ = brand;\n}", "answer": "this.brand", "wrong": ["Car.brand", "super.brand", "brand.this"]},
		{"type": "Bug Fix", "prompt": "public Animal { }\n// What is missing in the constructor signature?", "answer": "Parentheses ()", "wrong": ["void", "class", "return"]},
		{"type": "Code Completion", "prompt": "A constructor creates a new _____ of a class.", "answer": "Instance", "wrong": ["Method", "Variable", "Loop"]},
		{"type": "Bug Fix", "prompt": "public static Student() {}\n// Constructors cannot be...", "answer": "static", "wrong": ["public", "private", "empty"]},
		{"type": "Code Completion", "prompt": "To call the parent class constructor, use _____.", "answer": "super()", "wrong": ["this()", "parent()", "base()"]},
		{"type": "Bug Fix", "prompt": "class Box { Box(int w) {} }\nBox b = new Box();\n// Why does this fail?", "answer": "Missing Default Constructor", "wrong": ["Wrong class name", "Syntax error", "Missing return"]},
		{"type": "Code Completion", "prompt": "A obj = _____ A();", "answer": "new", "wrong": ["create", "make", "class"]},
		{"type": "Bug Fix", "prompt": "class A { void A() {} } // Why is this not a constructor?", "answer": "Remove void", "wrong": ["Make private", "Add static", "Rename class"]},
		{"type": "Bug Fix", "prompt": "private A() {} \n// In another class: A obj = new A();", "answer": "Constructor is private", "wrong": ["Missing new", "Syntax Error", "Invalid variable"]},
		{"type": "Code Completion", "prompt": "public _____(int x) { this.x = x; }", "answer": "ClassName", "wrong": ["Constructor", "void", "Object"]},
		{"type": "Bug Fix", "prompt": "super.();", "answer": "Remove dot", "wrong": ["Add this", "Make static", "Missing return"]},
		{"type": "Code Completion", "prompt": "Constructor chaining uses the _____ keyword.", "answer": "this()", "wrong": ["super()", "chain()", "new()"]},
		{"type": "Bug Fix", "prompt": "int x = 5;\nthis();\n// Why does this fail in a constructor?", "answer": "Must be first statement", "wrong": ["x is an int", "Missing return", "Too many lines"]},
		{"type": "Code Completion", "prompt": "The default constructor has _____ parameters.", "answer": "Zero", "wrong": ["One", "Two", "Infinite"]},
		{"type": "Bug Fix", "prompt": "class B { B(int x) {} }\nB obj = new B();\n// Why does this fail?", "answer": "No default constructor", "wrong": ["Class B is private", "Wrong object name", "Syntax error"]},
		{"type": "Code Completion", "prompt": "Constructors do not have a _____ type.", "answer": "Return", "wrong": ["Access", "Modifier", "Class"]}
	],
	1: [ # Module 2: Basic OOP
		{"type": "Code Completion", "prompt": "_____ myObj = new MyClass();", "answer": "MyClass", "wrong": ["Object", "class", "void"]},
		{"type": "Bug Fix", "prompt": "private int age\nSystem.out.println(age)\n// What is missing?", "answer": "Semicolon ;", "wrong": ["Class", "Getter", "Import"]},
		{"type": "Code Completion", "prompt": "An object has state and _____.", "answer": "Behavior", "wrong": ["Syntax", "Loops", "Errors"]},
		{"type": "Bug Fix", "prompt": "int x = 5\n// What is missing?", "answer": "Semicolon ;", "wrong": ["Class", "Import", "Object"]},
		{"type": "Code Completion", "prompt": "Variables inside a class are called _____.", "answer": "Attributes", "wrong": ["Methods", "Classes", "Packages"]},
		{"type": "Bug Fix", "prompt": "public class dog { }\n// Standard naming convention says class names should...", "answer": "Start with Capital Letter", "wrong": ["Be all lowercase", "Have numbers", "Be verbs"]},
		{"type": "Code Completion", "prompt": "Functions inside a class are called _____.", "answer": "Methods", "wrong": ["Attributes", "Objects", "Primitives"]},
		{"type": "Bug Fix", "prompt": "void play() { return 5; }\n// Why does this fail?", "answer": "void cannot return value", "wrong": ["Missing public", "Syntax error", "Missing import"]},
		{"type": "Code Completion", "prompt": "The _____ operator is used to access methods.", "answer": "Dot (.)", "wrong": ["Plus (+)", "Arrow (->)", "Hash (#)"]},
		{"type": "Bug Fix", "prompt": "public void print() { System.out.println(\"Hi\") }\n// Missing?", "answer": "Semicolon ;", "wrong": ["Quotes", "Brackets", "Return"]},
		{"type": "Code Completion", "prompt": "ClassName obj = _____ ClassName();", "answer": "new", "wrong": ["create", "init", "build"]},
		{"type": "Bug Fix", "prompt": "System.out.println(obj.name); // where name is private", "answer": "Use getter", "wrong": ["Missing semicolon", "Object is null", "Wrong print"]},
		{"type": "Code Completion", "prompt": "Objects communicate via _____ passing.", "answer": "Message", "wrong": ["Variable", "Class", "Loop"]},
		{"type": "Bug Fix", "prompt": "int age = \"5\";", "answer": "Type mismatch", "wrong": ["Missing semicolon", "Variable private", "Syntax error"]},
		{"type": "Code Completion", "prompt": "A class is a _____ for objects.", "answer": "Blueprint", "wrong": ["Variable", "Function", "Module"]},
		{"type": "Bug Fix", "prompt": "public Class Car {}", "answer": "Lowercase 'class' keyword", "wrong": ["Missing main", "Missing static", "Invalid name"]},
		{"type": "Code Completion", "prompt": "An object's state is stored in _____.", "answer": "Fields", "wrong": ["Methods", "Packages", "Libraries"]},
		{"type": "Bug Fix", "prompt": "public void run { }", "answer": "Missing parentheses", "wrong": ["Missing void", "Missing public", "Syntax error"]},
		{"type": "Code Completion", "prompt": "Memory for an object is allocated on the _____.", "answer": "Heap", "wrong": ["Stack", "Queue", "Drive"]},
		{"type": "Bug Fix", "prompt": "myObj.method;", "answer": "Missing parentheses ()", "wrong": ["Missing dot", "Missing new", "Not static"]}
	],
	2: [ # Module 3: Encapsulation
		{"type": "Code Completion", "prompt": "_____ int age;\n// Hiding data from other classes", "answer": "private", "wrong": ["public", "protected", "static"]},
		{"type": "Bug Fix", "prompt": "private int age;\nSystem.out.println(age);\n// in another class\n// What is missing to safely access it?", "answer": "Getter Method", "wrong": ["Semicolon", "Class", "Import"]},
		{"type": "Code Completion", "prompt": "public int _____() {\n  return age;\n}", "answer": "getAge", "wrong": ["setAge", "age", "returnAge"]},
		{"type": "Bug Fix", "prompt": "public void setAge(int a) { age = a }\n// Missing?", "answer": "Semicolon ;", "wrong": ["Return type", "this keyword", "Getter"]},
		{"type": "Code Completion", "prompt": "public void setAge(int age) { \n  _____.age = age;\n}", "answer": "this", "wrong": ["super", "class", "object"]},
		{"type": "Bug Fix", "prompt": "public int getAge() { age = 5; }\n// What is wrong?", "answer": "Missing return statement", "wrong": ["Missing parameter", "Should be void", "Wrong name"]},
		{"type": "Code Completion", "prompt": "Encapsulation bundles data and _____ together.", "answer": "Methods", "wrong": ["Classes", "Packages", "Libraries"]},
		{"type": "Bug Fix", "prompt": "private String name = \"John\";\nname = \"Doe\";\n// outside class\n// Why does this fail?", "answer": "Field is private", "wrong": ["Missing semicolon", "Wrong type", "No object"]},
		{"type": "Code Completion", "prompt": "To modify a private variable, use a _____ method.", "answer": "Setter", "wrong": ["Getter", "Constructor", "Static"]},
		{"type": "Bug Fix", "prompt": "public void setName(String n) { return n; }\n// What is wrong?", "answer": "void cannot return", "wrong": ["Wrong variable", "Missing public", "Needs static"]},
		{"type": "Code Completion", "prompt": "Encapsulation provides _____ hiding.", "answer": "Data", "wrong": ["Method", "Class", "Object"]},
		{"type": "Bug Fix", "prompt": "public String password; // Inside user class", "answer": "Should be private", "wrong": ["Should be void", "Missing getter", "Syntax error"]},
		{"type": "Code Completion", "prompt": "Use a _____ to safely modify a private field.", "answer": "Setter", "wrong": ["Getter", "Constructor", "Scanner"]},
		{"type": "Bug Fix", "prompt": "public void getAge() { return age; }", "answer": "Missing return type", "wrong": ["Missing this", "Should be static", "Variable hidden"]},
		{"type": "Code Completion", "prompt": "Use a _____ to safely read a private field.", "answer": "Getter", "wrong": ["Setter", "Scanner", "System"]},
		{"type": "Bug Fix", "prompt": "public int setAge(int age) { this.age = age; }", "answer": "Should be void", "wrong": ["Missing return", "Missing this", "Syntax error"]},
		{"type": "Code Completion", "prompt": "The _____ keyword restricts access to the exact same class.", "answer": "private", "wrong": ["protected", "public", "final"]},
		{"type": "Bug Fix", "prompt": "this.age = age; // Inside a static method", "answer": "Cannot use this in static", "wrong": ["Missing semicolon", "Missing return", "Invalid name"]},
		{"type": "Code Completion", "prompt": "Java uses _____ to refer to current object fields to resolve shadowing.", "answer": "this", "wrong": ["super", "self", "me"]},
		{"type": "Bug Fix", "prompt": "public void setName(String name) { name = name; }", "answer": "Missing this.name", "wrong": ["Cannot return", "Missing semicolon", "Should be public"]}
	],
	3: [ # Module 4: Inheritance
		{"type": "Code Completion", "prompt": "class Student _____ Person { }", "answer": "extends", "wrong": ["implements", "inherits", "super"]},
		{"type": "Bug Fix", "prompt": "class A extends B, C { }\n// Why does this fail in Java?", "answer": "No Multiple Inheritance", "wrong": ["Missing semicolon", "Wrong keyword", "Syntax error"]},
		{"type": "Code Completion", "prompt": "The class being inherited from is the _____.", "answer": "Superclass", "wrong": ["Subclass", "Interface", "Object"]},
		{"type": "Bug Fix", "prompt": "class Dog extends Animal { public Dog() { parent(); } }\n// How do you call the parent constructor?", "answer": "super()", "wrong": ["this()", "Animal()", "base()"]},
		{"type": "Code Completion", "prompt": "Inheritance represents an _____ relationship.", "answer": "IS-A", "wrong": ["HAS-A", "USES-A", "WAS-A"]},
		{"type": "Bug Fix", "prompt": "final class Bird {}\nclass Parrot extends Bird {}\n// Why does this fail?", "answer": "Cannot extend final class", "wrong": ["Missing public", "Wrong keyword", "Syntax error"]},
		{"type": "Code Completion", "prompt": "The class that inherits is called the _____.", "answer": "Subclass", "wrong": ["Superclass", "Parent", "Base"]},
		{"type": "Bug Fix", "prompt": "class Fish extends Animal { void move() {} }\n// Parent method must exist to use...", "answer": "@Override", "wrong": ["extends", "super", "this"]},
		{"type": "Code Completion", "prompt": "Java uses _____ inheritance for classes.", "answer": "Single", "wrong": ["Multiple", "Dual", "Parallel"]},
		{"type": "Bug Fix", "prompt": "private void eat() {}\nclass Dog extends Animal { void eat() {} }\n// Can you override a private method?", "answer": "No", "wrong": ["Yes", "Only with super", "Only if static"]},
		{"type": "Code Completion", "prompt": "Inheritance prevents code _____.", "answer": "Duplication", "wrong": ["Execution", "Compilation", "Overloading"]},
		{"type": "Bug Fix", "prompt": "class A extends B, C {}", "answer": "No multiple class inheritance", "wrong": ["Missing super", "Syntax error", "Missing this"]},
		{"type": "Code Completion", "prompt": "Use the _____ keyword to call a parent's method.", "answer": "super", "wrong": ["this", "parent", "base"]},
		{"type": "Bug Fix", "prompt": "class Child implements Parent {} // Where Parent is a class", "answer": "Must use extends", "wrong": ["Must use interface", "Syntax Error", "Missing void"]},
		{"type": "Code Completion", "prompt": "All classes implicitly inherit from _____.", "answer": "Object", "wrong": ["Main", "System", "Class"]},
		{"type": "Bug Fix", "prompt": "Overriding a 'final' method.", "answer": "Cannot override final", "wrong": ["Missing @Override", "Syntax error", "Requires super"]},
		{"type": "Code Completion", "prompt": "A subclass inherits _____ and methods from its superclass.", "answer": "Fields", "wrong": ["Constructors", "Private data", "Libraries"]},
		{"type": "Bug Fix", "prompt": "super(); // Called outside constructor", "answer": "Only valid in constructor", "wrong": ["Missing dot", "Syntax error", "Needs arguments"]},
		{"type": "Code Completion", "prompt": "A _____ class cannot be extended.", "answer": "final", "wrong": ["static", "public", "private"]},
		{"type": "Bug Fix", "prompt": "Accessing a 'private' superclass field directly in subclass.", "answer": "Use getter", "wrong": ["Use super", "Use this", "Make public"]}
	],
	4: [ # Module 5: Polymorphism
		{"type": "Code Completion", "prompt": "Method _____ allows the same method name with different parameters.", "answer": "Overloading", "wrong": ["Overriding", "Hiding", "Casting"]},
		{"type": "Bug Fix", "prompt": "class Cat extends Animal { void speak() {} }\n// What annotation should go above speak()?", "answer": "@Override", "wrong": ["@Overload", "@Super", "@Main"]},
		{"type": "Code Completion", "prompt": "Method _____ provides a specific implementation in a subclass.", "answer": "Overriding", "wrong": ["Overloading", "Casting", "Binding"]},
		{"type": "Bug Fix", "prompt": "Animal a = new Animal();\nDog d = (Dog) a;\n// What exception happens at runtime?", "answer": "ClassCastException", "wrong": ["NullPointer", "SyntaxError", "IOException"]},
		{"type": "Code Completion", "prompt": "Assigning a subclass object to a superclass reference: _____.", "answer": "Upcasting", "wrong": ["Downcasting", "Overloading", "Hiding"]},
		{"type": "Bug Fix", "prompt": "public void add(int a) {}\npublic int add(int a) { return a; }\n// Why does this fail to overload?", "answer": "Return type alone cannot overload", "wrong": ["Missing super", "Syntax error", "Needs static"]},
		{"type": "Code Completion", "prompt": "Assigning a superclass reference back to a subclass: _____.", "answer": "Downcasting", "wrong": ["Upcasting", "Overriding", "Static Binding"]},
		{"type": "Bug Fix", "prompt": "final void run() {}\nclass Fast extends Base { void run() {} }\n// Why does this fail?", "answer": "Cannot override final", "wrong": ["Missing public", "No return", "Wrong params"]},
		{"type": "Code Completion", "prompt": "Dynamic Method _____ resolves overridden methods at runtime.", "answer": "Dispatch", "wrong": ["Overload", "Static", "Casting"]},
		{"type": "Bug Fix", "prompt": "static void jump() {}\nclass High extends Jump { void jump() {} }\n// Why does this fail?", "answer": "Cannot override static", "wrong": ["Missing @Override", "Needs void", "Needs public"]},
		{"type": "Code Completion", "prompt": "Compile-time polymorphism is method _____.", "answer": "Overloading", "wrong": ["Overriding", "Dispatch", "Casting"]},
		{"type": "Bug Fix", "prompt": "Overloading by changing ONLY the return type.", "answer": "Must change parameters", "wrong": ["Must change name", "Must change class", "Valid in Java"]},
		{"type": "Code Completion", "prompt": "Runtime polymorphism is method _____.", "answer": "Overriding", "wrong": ["Overloading", "Dispatch", "Casting"]},
		{"type": "Bug Fix", "prompt": "Missing @Override when spelling a method incorrectly.", "answer": "Compiler won't catch typo", "wrong": ["Throws Exception", "Runs perfectly", "Crashes JVM"]},
		{"type": "Code Completion", "prompt": "Parent p = new Child(); is an example of _____.", "answer": "Upcasting", "wrong": ["Downcasting", "Overriding", "Overloading"]},
		{"type": "Bug Fix", "prompt": "Child c = new Parent();", "answer": "Downcasting requires cast", "wrong": ["Valid syntax", "Missing super", "Missing this"]},
		{"type": "Code Completion", "prompt": "The _____ operator checks a type before downcasting.", "answer": "instanceof", "wrong": ["typeof", "check", "is"]},
		{"type": "Bug Fix", "prompt": "Overriding a 'static' method.", "answer": "Static methods hide, not override", "wrong": ["Valid in Java", "Syntax error", "Missing @Override"]},
		{"type": "Code Completion", "prompt": "Changing parameter order can _____ a method.", "answer": "Overload", "wrong": ["Override", "Hide", "Destroy"]},
		{"type": "Bug Fix", "prompt": "Lowering method visibility while overriding.", "answer": "Cannot reduce visibility", "wrong": ["Valid in Java", "Must use super", "Requires @Override"]}
	],
	5: [ # Module 6: Abstraction
		{"type": "Code Completion", "prompt": "_____ class Shape { }", "answer": "abstract", "wrong": ["interface", "virtual", "hidden"]},
		{"type": "Bug Fix", "prompt": "abstract class Car { }\nCar c = new Car();\n// Why does this fail?", "answer": "Cannot instantiate abstract class", "wrong": ["Missing params", "Needs static", "Wrong name"]},
		{"type": "Code Completion", "prompt": "class Circle _____ Drawable { } // Drawable is an interface", "answer": "implements", "wrong": ["extends", "inherits", "uses"]},
		{"type": "Bug Fix", "prompt": "abstract void draw() { System.out.println(\"Draw\"); }\n// Why does this fail?", "answer": "Abstract methods have no body", "wrong": ["Missing public", "Needs static", "Missing class"]},
		{"type": "Code Completion", "prompt": "An _____ contains only abstract methods and constants.", "answer": "Interface", "wrong": ["Abstract Class", "Object", "Array"]},
		{"type": "Bug Fix", "prompt": "interface Flyable { void fly(); }\nclass Bird implements Flyable {}\n// What must Bird do?", "answer": "Implement fly()", "wrong": ["Use super", "Be abstract", "Extend Flyable"]},
		{"type": "Code Completion", "prompt": "A class that implements all abstract methods is a _____ class.", "answer": "Concrete", "wrong": ["Abstract", "Base", "Virtual"]},
		{"type": "Bug Fix", "prompt": "interface A {}\ninterface B {}\nclass C implements A, B {}\n// Is this allowed in Java?", "answer": "Yes (Multiple Interfaces)", "wrong": ["No", "Only extends", "Only if abstract"]},
		{"type": "Code Completion", "prompt": "Abstract classes provide _____ abstraction.", "answer": "Partial", "wrong": ["100%", "Zero", "Dynamic"]},
		{"type": "Bug Fix", "prompt": "abstract class Animal { void eat(); }\n// What is wrong with eat()?", "answer": "Missing abstract keyword", "wrong": ["Needs body", "Needs public", "Syntax error"]},
		{"type": "Code Completion", "prompt": "A class with an abstract method must be marked _____.", "answer": "abstract", "wrong": ["interface", "final", "public"]},
		{"type": "Bug Fix", "prompt": "abstract class A { abstract void print() { } }", "answer": "Abstract methods have no body", "wrong": ["Valid code", "Missing static", "Missing public"]},
		{"type": "Code Completion", "prompt": "Interfaces contain _____ methods by default.", "answer": "abstract", "wrong": ["static", "final", "concrete"]},
		{"type": "Bug Fix", "prompt": "Shape s = new Shape(); // Shape is abstract", "answer": "Cannot instantiate", "wrong": ["Missing arguments", "Needs new", "Valid code"]},
		{"type": "Code Completion", "prompt": "Implementing an interface requires providing _____ for its methods.", "answer": "Implementation", "wrong": ["Variables", "Constructors", "Packages"]},
		{"type": "Bug Fix", "prompt": "interface A implements B {}", "answer": "Interfaces use extends", "wrong": ["Valid syntax", "Missing abstract", "Missing body"]},
		{"type": "Code Completion", "prompt": "Interface fields are implicitly public, static, and _____.", "answer": "final", "wrong": ["abstract", "private", "protected"]},
		{"type": "Bug Fix", "prompt": "private abstract void run();", "answer": "Abstract methods cannot be private", "wrong": ["Valid syntax", "Missing body", "Missing class"]},
		{"type": "Code Completion", "prompt": "Java 8+ interfaces can have _____ methods with bodies.", "answer": "default", "wrong": ["abstract", "final", "private"]},
		{"type": "Bug Fix", "prompt": "class A extends B, C {}", "answer": "Classes can only extend one class", "wrong": ["Valid syntax", "Missing implements", "Missing semicolon"]}
	]
}

const BACKGROUND_FOLDER: String = "res://assets/background/"
static var ALL_BACKGROUNDS: Array[Texture2D] = []
static var UNUSED_BACKGROUNDS: Array[Texture2D] = []

var round_count: int = 0
var _previous_music_track: AudioStream = null
var _last_arena: PackedScene 
static var battles_won: int = 0
static var consecutive_losses: int = 0 
static var _current_battle_quote: String = "Debug your code, compile your future!"

@onready var _battler_roster: BattlerRoster
@onready var _combat_container: = $CenterContainer as CenterContainer
@onready var _transition_delay_timer: = $UI/TransitionDelay as Timer
@onready var _ui: = $UI as UICombat

# --- TURN AWARENESS UI (TOP CENTER) QUEUE SYSTEM ---
var _notification_queue: Array = []
var _is_showing_notification: bool = false

# ==============================================================================
# --- CORE HELPER FUNCTIONS ---
# ==============================================================================
func _get_player_name() -> String:
	if FileAccess.file_exists("user://active_user.txt"):
		var f = FileAccess.open("user://active_user.txt", FileAccess.READ)
		if f:
			var txt = f.get_as_text().strip_edges()
			f.close() 
			if txt != "": return txt
			
	var root = get_tree().root
	if root.has_node("GameFlowManager"): return root.get_node("GameFlowManager").player_name
	if root.has_node("Global"): return root.get_node("Global").player_name
	
	return "Guest"

func _get_real_name() -> String:
	if FileAccess.file_exists("user://real_name.txt"):
		var f = FileAccess.open("user://real_name.txt", FileAccess.READ)
		if f:
			var txt = f.get_as_text().strip_edges()
			f.close()
			if txt != "": return txt
	return _get_player_name()

func _show_turn_notification(msg: String, color_hex: String) -> void:
	_notification_queue.append({"msg": msg, "color": color_hex})
	if not _is_showing_notification:
		_process_notification_queue()

func _process_notification_queue() -> void:
	if _notification_queue.is_empty():
		_is_showing_notification = false
		return
		
	_is_showing_notification = true
	var next_notif = _notification_queue.pop_front()
	
	var container = MarginContainer.new()
	container.set_anchors_preset(Control.PRESET_TOP_WIDE)
	container.add_theme_constant_override("margin_top", 60)
	container.z_index = 50
	container.modulate.a = 0.0 
	
	var lbl = Label.new()
	lbl.text = next_notif["msg"]
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 86)
	lbl.add_theme_color_override("font_color", Color(next_notif["color"]))
	lbl.add_theme_constant_override("outline_size", 20)
	lbl.add_theme_color_override("font_outline_color", Color("#ffffff"))
	container.add_child(lbl)
	
	add_child(container)
	
	var tw = create_tween()
	tw.tween_property(container, "modulate:a", 1.0, 0.2)
	tw.tween_interval(1.2)
	tw.tween_property(container, "modulate:a", 0.0, 0.4)
	tw.tween_callback(container.queue_free)
	
	tw.finished.connect(func():
		if is_inside_tree():
			_process_notification_queue()
	)

func change_state(new_state: CombatState) -> void:
	var start_time = Time.get_ticks_msec()
	var old_state = current_state
	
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

	var fsm_time = Time.get_ticks_msec() - start_time
	print("COMBAT FSM: %s -> %s | Exec Time: %d ms" % [CombatState.keys()[old_state], CombatState.keys()[new_state], fsm_time])

# ==============================================================================
# --- PROCESS LOOP (CONTINUOUSLY FIXES UI TEXT WRAPPING & ALIGNMENTS) ---
# ==============================================================================
func _process(_delta: float) -> void:
	if not is_inside_tree() or get_tree() == null: return
	
	if is_instance_valid(get_tree().root):
		_replace_dialogic_text_once(get_tree().root)
		
	if current_state == CombatState.PLAYER_TURN and is_instance_valid(_ui):
		_fix_dynamic_description_labels(_ui)

func _fix_dynamic_description_labels(node: Node) -> void:
	if not is_instance_valid(node) or node.is_queued_for_deletion():
		return
		
	if node is Label:
		var n_name = node.name.to_lower()
		var p = node.get_parent()
		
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
			
	for i in range(node.get_child_count()):
		var child = node.get_child(i)
		if is_instance_valid(child) and not child.is_queued_for_deletion():
			_fix_dynamic_description_labels(child)

# ==============================================================================
# --- SYSTEM INITIALIZATION ---
# ==============================================================================
func _ready() -> void:
	hide()
	
	# --- ADDED FLEE / RETURN TO MAIN MENU BUTTON IN COMBAT ---
	var menu_btn = Button.new()
	menu_btn.text = "Back"
	menu_btn.add_theme_font_size_override("font_size", 28)
	var style = StyleBoxFlat.new()
	style.bg_color = Color("#c0392b")
	style.corner_radius_top_left = 8
	style.corner_radius_top_right = 8
	style.corner_radius_bottom_left = 8
	style.corner_radius_bottom_right = 8
	style.content_margin_left = 20
	style.content_margin_right = 20
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	menu_btn.add_theme_stylebox_override("normal", style)
	menu_btn.add_theme_stylebox_override("hover", style)
	menu_btn.add_theme_stylebox_override("pressed", style)
	menu_btn.position = Vector2(20, 20)
	menu_btn.z_index = 100
	menu_btn.pressed.connect(_go_to_main_menu)
	add_child(menu_btn)
	
	analytics_http = HTTPRequest.new()
	add_child(analytics_http)
	
	FieldEvents.combat_triggered.connect(func(arena): 
		_last_arena = arena
		change_state(CombatState.SETUP)
	)
	
	if battles_won == 0:
		if Dialogic.timeline_ended.is_connected(_on_first_dialogue_finished) == false:
			Dialogic.timeline_ended.connect(_on_first_dialogue_finished)

func _exit_tree() -> void:
	if not _analytics_saved and _battle_start_time > 0.0:
		_record_abandoned_analytics()

func _on_first_dialogue_finished() -> void:
	if not _mission_shown and battles_won == 0 and current_state == CombatState.INACTIVE:
		_mission_shown = true
		_show_mission_on_map()

# ==============================================================================
# --- INITIAL MISSION POPUP ---
# ==============================================================================
func _show_mission_on_map() -> void:
	var p_name = _get_player_name().strip_edges()
	if FileAccess.file_exists("user://combat_mission_seen_" + p_name + ".txt"):
		return
		
	await get_tree().create_timer(0.05).timeout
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
	p_style.border_width_left = 6
	p_style.border_width_right = 6
	p_style.border_width_top = 6
	p_style.border_width_bottom = 6
	p_style.corner_radius_top_left = 16
	p_style.corner_radius_top_right = 16
	p_style.corner_radius_bottom_left = 16
	p_style.corner_radius_bottom_right = 16
	p_style.content_margin_left = 50
	p_style.content_margin_right = 50
	p_style.content_margin_top = 40
	p_style.content_margin_bottom = 40
	panel.add_theme_stylebox_override("panel", p_style)
	vbox.add_child(panel)

	var instructions = Label.new()
	instructions.text = "Welcome to the Java OOP Quest!\n\nYour goal is to explore the world and defeat the 7 Code Monsters.\nYou must prove your programming knowledge to survive.\n\nComplete all battles and modules to unlock the Final Quest!"
	instructions.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	instructions.add_theme_font_size_override("font_size", 42) 
	instructions.add_theme_color_override("font_color", Color("#4a3525"))
	panel.add_child(instructions)
	
	var btn_normal = StyleBoxFlat.new()
	btn_normal.bg_color = Color("#4a3525") 
	btn_normal.corner_radius_top_left = 12
	btn_normal.corner_radius_top_right = 12
	btn_normal.corner_radius_bottom_left = 12
	btn_normal.corner_radius_bottom_right = 12
	var btn_hover = btn_normal.duplicate()
	btn_hover.bg_color = Color("#6b4c3a") 
	
	var btn_start = Button.new()
	btn_start.text = "Accept Mission"
	btn_start.custom_minimum_size = Vector2(400, 90) 
	btn_start.focus_mode = Control.FOCUS_ALL 
	btn_start.add_theme_stylebox_override("normal", btn_normal)
	btn_start.add_theme_stylebox_override("hover", btn_hover)
	btn_start.add_theme_stylebox_override("pressed", btn_normal)
	btn_start.add_theme_font_size_override("font_size", 42)
	btn_start.add_theme_color_override("font_color", Color("#f0e6d2")) 
	vbox.add_child(btn_start)

	btn_start.pressed.connect(func():
		var f = FileAccess.open("user://combat_mission_seen_" + p_name + ".txt", FileAccess.WRITE)
		if f:
			f.store_string("true")
			f.close()
		go_layer.queue_free()
	)

	await get_tree().create_timer(0.05).timeout
	btn_start.grab_focus()

# ==============================================================================
# --- PRE-BATTLE: HOW TO PLAY MANUAL ---
# ==============================================================================
func _show_manual_and_wait() -> void:
	var p_name = _get_player_name().strip_edges()
	if FileAccess.file_exists("user://combat_manual_seen_" + p_name + ".txt") or battles_won > 0:
		await get_tree().create_timer(0.1).timeout
		_manual_closed.emit()
		return
		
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
	p_style.border_width_left = 6
	p_style.border_width_right = 6
	p_style.border_width_top = 6
	p_style.border_width_bottom = 6
	p_style.corner_radius_top_left = 12
	p_style.corner_radius_top_right = 12
	p_style.corner_radius_bottom_left = 12
	p_style.corner_radius_bottom_right = 12
	p_style.content_margin_left = 40
	p_style.content_margin_right = 40
	p_style.content_margin_top = 40
	p_style.content_margin_bottom = 40
	panel.add_theme_stylebox_override("panel", p_style)
	vbox.add_child(panel)

	var instructions = Label.new()
	instructions.text = "1. Select an OOP concept from your Action Menu to attack.\n2. Read the concept descriptions carefully to learn them.\n3. Defeat the monster using your programming knowledge.\n4. After the battle, pass the 20-question Quiz to advance!"
	instructions.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	instructions.add_theme_font_size_override("font_size", 42) 
	instructions.add_theme_color_override("font_color", Color("#4a3525"))
	panel.add_child(instructions)
	
	var btn_normal = StyleBoxFlat.new()
	btn_normal.bg_color = Color("#4a3525") 
	btn_normal.corner_radius_top_left = 12
	btn_normal.corner_radius_top_right = 12
	btn_normal.corner_radius_bottom_left = 12
	btn_normal.corner_radius_bottom_right = 12
	var btn_hover = btn_normal.duplicate()
	btn_hover.bg_color = Color("#6b4c3a") 
	
	var btn_start = Button.new()
	btn_start.text = "Start Battle"
	btn_start.custom_minimum_size = Vector2(400, 90) 
	btn_start.focus_mode = Control.FOCUS_ALL 
	btn_start.add_theme_stylebox_override("normal", btn_normal)
	btn_start.add_theme_stylebox_override("hover", btn_hover)
	btn_start.add_theme_stylebox_override("pressed", btn_normal)
	btn_start.add_theme_font_size_override("font_size", 48)
	btn_start.add_theme_color_override("font_color", Color("#f0e6d2")) 
	vbox.add_child(btn_start)

	btn_start.pressed.connect(func():
		var f = FileAccess.open("user://combat_manual_seen_" + p_name + ".txt", FileAccess.WRITE)
		if f:
			f.store_string("true")
			f.close()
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
	_analytics_saved = false 
	_battle_start_time = Time.get_unix_time_from_system() 
	
	show()
	var new_arena := _last_arena.instantiate()
	var combat_arena: CombatArena = new_arena
	
	_apply_unique_background(combat_arena)
	_combat_container.add_child(combat_arena)
	_battler_roster = combat_arena.get_battler_roster()
	
	_merge_and_remove_nutsy()
	
	var real_player_name = _get_real_name()
	
	for player in _battler_roster.get_player_battlers():
		if player.get("stats") != null:
			var p_name_check = player.name.to_lower()
			if player.stats.get("character_name"): 
				p_name_check += player.stats.character_name.to_lower()
				
			# If the character is the sidekick, leave them alone. Otherwise, they are the MAIN CHARACTER!
			if "matsy" in p_name_check or "kate" in p_name_check or "nutsy" in p_name_check:
				player.stats.max_health = 300
				player.stats.health = 300
			else:
				# Apply Real Name and 500 HP to the Main Character (formerly Baloo)
				player.name = real_player_name.replace(" ", "_")
				# Safely assign character_name only if the property exists on the Battler node
				if "character_name" in player:
					player.set("character_name", real_player_name)
				player.stats.max_health = 500
				player.stats.health = 500
	
	var battle_number = (battles_won % 7) + 1 
	var enemy_tex_path = "res://assets/enemies/e%d.png" % battle_number
	var scale_factor = battles_won 
	
	for enemy in _battler_roster.get_enemy_battlers():
		if ResourceLoader.exists(enemy_tex_path):
			var enemy_tex = load(enemy_tex_path) as Texture2D
			if enemy_tex: _replace_battler_sprite(enemy, enemy_tex)
				
		if enemy.stats:
			enemy.stats.max_health = 600 + (scale_factor * 150)
			enemy.stats.health = enemy.stats.max_health 
			
			enemy.stats.attack = int(1 + (scale_factor * 0.1)) 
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
	
	var ghost_index = (battles_won % 7)
	var module_num = ghost_index + 1
	var monster_name = ""
	
	match ghost_index:
		0: monster_name = "Java Constructor Monster"
		1: monster_name = "Basic Java OOP Monster"
		2: monster_name = "Encapsulation Monster"
		3: monster_name = "Inheritance Monster"
		4: monster_name = "Polymorphism Monster"
		5: monster_name = "Abstraction Monster"
		6: monster_name = "Final Java Boss"
		
	var intro_events: Array[String] = []
	
	# NEW NARRATIVE PRE-BATTLE MONOLOGUE 
	if ghost_index == 0:
		intro_events.append("How many system cycles have I been waiting in the shadows?! You were programmed for ONE JOB: to face me in the digital woods! Did your memory leak? Why are your combat routines only booting up now?")
		intro_events.append("I am the spark of creation itself! In this realm, Java Constructors are special types of methods used to initialize an object when it is created. Without me, nothing begins!")
		intro_events.append("Look at you... did your own Constructor forget to build your defenses? You're completely blank, an uninstantiated mess! You don't even have a proper identifier! Remember, if you want to survive in this code, a constructor must have the exact same name as the class in which it is defined.")
		intro_events.append("And don't try to throw a return type at me to escape this battle. Real constructors do not have a return type—not even 'void'. Draw your weapon, programmer! It's time to initialize your doom!")
	else:
		intro_events.append("A wild " + monster_name + " approaches!")
		if battles_won >= 6:
			intro_events.append("The Final Quest continues!\nDefeat the monster to proceed!")
		else:
			intro_events.append("Prepare yourself to be tested on Module " + str(module_num) + "!")
	
	var p_name = _get_player_name().strip_edges()
	var skip_intro = FileAccess.file_exists("user://combat_dialogue_seen_" + p_name + ".txt") and battles_won == 0
	if not skip_intro:
		var intro_timeline: DialogicTimeline = DialogicTimeline.new()
		intro_timeline.events = intro_events
		Dialogic.start_timeline(intro_timeline)
		
		var f = FileAccess.open("user://combat_dialogue_seen_" + p_name + ".txt", FileAccess.WRITE)
		if f:
			f.store_string("true")
			f.close()
			
		await Dialogic.timeline_ended
	
	round_count = 0
	change_state.call_deferred(CombatState.ROUND_START)

func _state_round_start() -> void:
	round_count += 1
	for battler in _battler_roster.find_live_battlers(_battler_roster.get_enemy_battlers()):
		if battler.ai != null:
			battler.ai.select_action(battler)
	
	change_state.call_deferred(CombatState.PLAYER_TURN)

func _get_random_concept_for_module(module_index: int) -> Dictionary:
	var dataset: Array = []
	match module_index:
		0: dataset = BattlerAction.DATASET_CONSTRUCTOR
		1: dataset = BattlerAction.DATASET_BASIC_OOP
		2: dataset = BattlerAction.DATASET_ENCAPSULATION
		3: dataset = BattlerAction.DATASET_INHERITANCE
		4: dataset = BattlerAction.DATASET_POLYMORPHISM
		5: dataset = BattlerAction.DATASET_ABSTRACTION
		6:
			dataset = []
			dataset.append_array(BattlerAction.DATASET_CONSTRUCTOR)
			dataset.append_array(BattlerAction.DATASET_BASIC_OOP)
			dataset.append_array(BattlerAction.DATASET_ENCAPSULATION)
			dataset.append_array(BattlerAction.DATASET_INHERITANCE)
			dataset.append_array(BattlerAction.DATASET_POLYMORPHISM)
			dataset.append_array(BattlerAction.DATASET_ABSTRACTION)
	
	if dataset.is_empty():
		return {"name": "Keep Coding", "desc": "A bug in your code is just a puzzle waiting to be solved!"}
	
	return dataset.pick_random()

# ==============================================================================
# --- FSM STATE: PLAYER TURN (DYNAMIC ACTION POPULATION) ---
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
			
			if not battler.has_meta("base_attack"):
				battler.set_meta("base_attack", battler.stats.attack)
				
			var base_atk = battler.get_meta("base_attack")
			battler.stats.attack = base_atk 

			var chosen_attack_name = str(battler.cached_action.resource_name)
			_show_turn_notification("USED " + chosen_attack_name.to_upper() + "!", "#2ecc71")
			
			change_state(CombatState.EXECUTE_ACTION) 
			).bind(next_player_battler), 
		CONNECT_DEFERRED | CONNECT_ONE_SHOT)
	
	await next_player_battler.anim.move_forward(0.15)
	
	if not next_player_battler.has_meta("full_skill_deck"):
		next_player_battler.set_meta("full_skill_deck", next_player_battler.actions.duplicate())

	var deck = next_player_battler.get_meta("full_skill_deck")
	var temp_deck = deck.duplicate() 
	
	var fallback_icon = null
	for a in deck:
		if a.get("icon") != null:
			fallback_icon = a.get("icon")
			break

	var ghost_index = battles_won % 7
	var dataset = []
	match ghost_index:
		0: dataset = BattlerAction.DATASET_CONSTRUCTOR.duplicate()
		1: dataset = BattlerAction.DATASET_BASIC_OOP.duplicate()
		2: dataset = BattlerAction.DATASET_ENCAPSULATION.duplicate()
		3: dataset = BattlerAction.DATASET_INHERITANCE.duplicate()
		4: dataset = BattlerAction.DATASET_POLYMORPHISM.duplicate()
		5: dataset = BattlerAction.DATASET_ABSTRACTION.duplicate()
		6:
			dataset.append_array(BattlerAction.DATASET_CONSTRUCTOR)
			dataset.append_array(BattlerAction.DATASET_BASIC_OOP)
			dataset.append_array(BattlerAction.DATASET_ENCAPSULATION)
			dataset.append_array(BattlerAction.DATASET_INHERITANCE)
			dataset.append_array(BattlerAction.DATASET_POLYMORPHISM)
			dataset.append_array(BattlerAction.DATASET_ABSTRACTION)

	next_player_battler.actions.clear()
	
	var dataset_size = max(1, dataset.size())
	var deck_size = max(1, temp_deck.size())
	
	# CYCLE ALGORITHM: Load EXACTLY 2 at a time, then load the OTHER 2 next round
	var offset = ((round_count - 1) * 2) % deck_size
	var concept_offset = ((round_count - 1) * 2) % dataset_size

	for i in range(min(2, deck_size)):
		if dataset.is_empty(): break
		
		# Get action at rotating index
		var act_idx = (offset + i) % deck_size
		var act = temp_deck[act_idx] 
		
		var concept = dataset[(concept_offset + i) % dataset_size]
		
		if act.get("icon") == null and fallback_icon != null:
			act.set("icon", fallback_icon)
		
		var full_name = concept["name"]
		act.set("label", full_name)
		act.set("description", concept["desc"]) 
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
		
	next_actor.turn_finished.connect(func(): change_state(CombatState.CHECK_CONDITIONS), CONNECT_DEFERRED | CONNECT_ONE_SHOT)
	
	next_actor.act() 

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
			
			if player.has_meta("base_attack"):
				var b_atk = player.get_meta("base_attack")
				player.stats.attack = b_atk + 10
				player.set_meta("base_attack", b_atk + 10)
				
	# Always go to Quiz Mode, even for Level 7!
	change_state(CombatState.QUIZ_MODE)

func _state_defeat() -> void:
	_ui.animation.play("fade_out")
	await _ui.animation.animation_finished
	
	consecutive_losses += 1
	
	await _display_combat_results_dialog(false)
	
	Transition.clear.call_deferred(0.2)
	await _record_analytics(false) 
	_show_game_over_ui()

# ==============================================================================
# --- FSM STATE: MODULE-CENTRIC 20-ITEM QUIZ MODE ---
# ==============================================================================
func _state_quiz_mode() -> void:
	_start_dynamic_oop_quiz()

func _start_dynamic_oop_quiz() -> void:
	_quiz_score_part1 = 0
	_quiz_score_part2 = 0
	_current_q_idx = 0
	_quiz_questions.clear()
	
	var ghost_index = (battles_won - 1) % 7
	
	var concept_dataset = []
	var code_pool = []
	
	# Only shuffle between the questions corresponding to the currently fought module
	match ghost_index:
		0: 
			concept_dataset = BattlerAction.DATASET_CONSTRUCTOR.duplicate()
			code_pool = ALL_QUIZ_QUESTIONS[0].duplicate()
			_current_module_title = "Module 1: Java Constructor"
		1: 
			concept_dataset = BattlerAction.DATASET_BASIC_OOP.duplicate()
			code_pool = ALL_QUIZ_QUESTIONS[1].duplicate()
			_current_module_title = "Module 2: Basic Java OOP"
		2: 
			concept_dataset = BattlerAction.DATASET_ENCAPSULATION.duplicate()
			code_pool = ALL_QUIZ_QUESTIONS[2].duplicate()
			_current_module_title = "Module 3: Encapsulation"
		3: 
			concept_dataset = BattlerAction.DATASET_INHERITANCE.duplicate()
			code_pool = ALL_QUIZ_QUESTIONS[3].duplicate()
			_current_module_title = "Module 4: Inheritance"
		4: 
			concept_dataset = BattlerAction.DATASET_POLYMORPHISM.duplicate()
			code_pool = ALL_QUIZ_QUESTIONS[4].duplicate()
			_current_module_title = "Module 5: Polymorphism"
		5: 
			concept_dataset = BattlerAction.DATASET_ABSTRACTION.duplicate()
			code_pool = ALL_QUIZ_QUESTIONS[5].duplicate()
			_current_module_title = "Module 6: Abstraction"
		6:
			concept_dataset.append_array(BattlerAction.DATASET_CONSTRUCTOR)
			concept_dataset.append_array(BattlerAction.DATASET_BASIC_OOP)
			concept_dataset.append_array(BattlerAction.DATASET_ENCAPSULATION)
			concept_dataset.append_array(BattlerAction.DATASET_INHERITANCE)
			concept_dataset.append_array(BattlerAction.DATASET_POLYMORPHISM)
			concept_dataset.append_array(BattlerAction.DATASET_ABSTRACTION)
			for i in range(6):
				code_pool.append_array(ALL_QUIZ_QUESTIONS[i])
			_current_module_title = "Level 7: The Final Exam"

	# --- PART 1: CONCEPT MATCHING QUIZ (10 QUESTIONS) ---
	concept_dataset.shuffle()
	var slice_end = min(10, concept_dataset.size())
	var selected_concepts = concept_dataset.slice(0, slice_end)
	var concept_questions = []
	
	for concept in selected_concepts:
		var wrong_answers = []
		var temp_dataset = concept_dataset.duplicate()
		temp_dataset.shuffle()
		
		for t in temp_dataset:
			if t["name"] != concept["name"] and wrong_answers.size() < 3:
				wrong_answers.append(t["name"])
		
		while wrong_answers.size() < 3:
			wrong_answers.append("Unknown Concept")
			
		concept_questions.append({
			"type": "Concept Match",
			"prompt": "Identify the concept for this definition:\n\n\"" + concept["desc"] + "\"",
			"answer": concept["name"],
			"wrong": wrong_answers
		})

	# --- PART 2: CODE CHALLENGE QUIZ (10 QUESTIONS) ---
	code_pool.shuffle()
	var code_slice_end = min(10, code_pool.size())
	var code_questions = code_pool.slice(0, code_slice_end)
	
	# Combine them! 20 questions total.
	_quiz_questions = concept_questions
	_quiz_questions.append_array(code_questions)
			
	_quiz_ui_node = ColorRect.new()
	_quiz_ui_node.color = Color("#e8dbcb")
	_quiz_ui_node.color.a = 0.85 
	_quiz_ui_node.modulate.a = 0.0
	_quiz_ui_node.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_quiz_ui_node)
	
	create_tween().tween_property(_quiz_ui_node, "modulate:a", 1.0, 0.5)
	
	var margin_container = MarginContainer.new()
	margin_container.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin_container.add_theme_constant_override("margin_left", 20)
	margin_container.add_theme_constant_override("margin_right", 20)
	margin_container.add_theme_constant_override("margin_top", 10)
	margin_container.add_theme_constant_override("margin_bottom", 10)
	_quiz_ui_node.add_child(margin_container)
	
	var vbox = VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 10) 
	margin_container.add_child(vbox)
	
	if ResourceLoader.exists("res://assets/logo.png"):
		var logo_rect = TextureRect.new()
		logo_rect.texture = load("res://assets/logo.png")
		logo_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		logo_rect.custom_minimum_size = Vector2(0, 70) 
		vbox.add_child(logo_rect)
	
	_quiz_title_label = Label.new()
	_quiz_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_quiz_title_label.add_theme_font_size_override("font_size", 56) 
	_quiz_title_label.add_theme_color_override("font_color", Color("#4a3525"))
	_quiz_title_label.add_theme_constant_override("outline_size", 8)
	_quiz_title_label.add_theme_color_override("font_outline_color", Color("#f4eadd"))
	vbox.add_child(_quiz_title_label)
	
	_quiz_progress_label = Label.new()
	_quiz_progress_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_quiz_progress_label.add_theme_font_size_override("font_size", 36) 
	_quiz_progress_label.add_theme_color_override("font_color", Color("#4a3525")) 
	_quiz_progress_label.add_theme_constant_override("outline_size", 6)
	_quiz_progress_label.add_theme_color_override("font_outline_color", Color("#f4eadd"))
	vbox.add_child(_quiz_progress_label)
	
	var q_panel = PanelContainer.new()
	var q_style = StyleBoxFlat.new()
	q_style.bg_color = Color("#f4eadd")
	q_style.border_color = Color("#8c7361") 
	q_style.border_width_left = 4; q_style.border_width_right = 4;
	q_style.border_width_top = 4; q_style.border_width_bottom = 4
	q_style.corner_radius_top_left = 12; q_style.corner_radius_top_right = 12;
	q_style.corner_radius_bottom_left = 12; q_style.corner_radius_bottom_right = 12
	q_style.content_margin_left = 40;
	q_style.content_margin_right = 40; q_style.content_margin_top = 25; q_style.content_margin_bottom = 25
	q_panel.add_theme_stylebox_override("panel", q_style)
	vbox.add_child(q_panel)
	
	_quiz_question_label = Label.new()
	_quiz_question_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_quiz_question_label.custom_minimum_size = Vector2(1100, 240) 
	_quiz_question_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_quiz_question_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_quiz_question_label.add_theme_font_size_override("font_size", 42) 
	_quiz_question_label.add_theme_color_override("font_color", Color("#4a3525")) 
	q_panel.add_child(_quiz_question_label)
	
	var grid_center = CenterContainer.new()
	vbox.add_child(grid_center)
	var grid = GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 20)
	grid.add_theme_constant_override("v_separation", 15) 
	grid_center.add_child(grid)
	
	var btn_normal = StyleBoxFlat.new()
	btn_normal.bg_color = Color("#4a3525") 
	btn_normal.corner_radius_top_left = 10;
	btn_normal.corner_radius_top_right = 10
	btn_normal.corner_radius_bottom_left = 10;
	btn_normal.corner_radius_bottom_right = 10
	var btn_hover = btn_normal.duplicate()
	btn_hover.bg_color = Color("#6b4c3a") 
	
	_quiz_buttons.clear()
	for i in range(4):
		var btn = Button.new()
		btn.custom_minimum_size = Vector2(500, 110) 
		btn.focus_mode = Control.FOCUS_ALL 
		btn.add_theme_stylebox_override("normal", btn_normal)
		btn.add_theme_stylebox_override("hover", btn_hover)
		btn.add_theme_stylebox_override("pressed", btn_normal)
		btn.add_theme_font_size_override("font_size", 38)
		btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART 
		btn.add_theme_color_override("font_color", Color("#f0e6d2"))
		btn.pressed.connect(self._on_quiz_answer.bind(btn))
		grid.add_child(btn)
		_quiz_buttons.append(btn)
		
	_load_quiz_question()

func _load_quiz_question() -> void:
	if _current_q_idx > 0:
		var out_tween = create_tween().set_parallel(true)
		out_tween.tween_property(_quiz_question_label, "modulate:a", 0.0, 0.15)
		for btn in _quiz_buttons: out_tween.tween_property(btn, "modulate:a", 0.0, 0.15)
		await out_tween.finished
		if not is_inside_tree() or get_tree() == null: return

	if _current_q_idx < 10:
		_quiz_title_label.text = _current_module_title + "\nPart 1: Concepts"
	else:
		_quiz_title_label.text = _current_module_title + "\nPart 2: Code Challenges"

	var final_score = _quiz_score_part1 + _quiz_score_part2
	
	_quiz_progress_label.text = "Question " + str(_current_q_idx + 1) + " of 20   |   Score: " + str(final_score) + "/20   |   (Need 14 to pass)"
	var current_q = _quiz_questions[_current_q_idx]
	
	var challenge_type = current_q.get("type", "Knowledge")
	_quiz_question_label.text = challenge_type + " Challenge:\n\n" + current_q["prompt"]
	
	var choices = [current_q["answer"]]
	choices.append_array(current_q["wrong"])
	choices.shuffle()
	
	for i in range(4): 
		_quiz_buttons[i].text = choices[i]
		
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
	if btn.text == _quiz_questions[_current_q_idx]["answer"]: 
		if _current_q_idx < 10:
			_quiz_score_part1 += 1
		else:
			_quiz_score_part2 += 1
		
	_current_q_idx += 1
	
	if _current_q_idx < 20: 
		_load_quiz_question()
	else:
		if is_instance_valid(_quiz_ui_node):
			_quiz_ui_node.queue_free()
		
		var final_score = _quiz_score_part1 + _quiz_score_part2
		var current_level = battles_won
		
		if final_score >= 14:
			if current_level == 7:
				_current_battle_quote = "LEVEL 7 COMPLETE!\nYou scored %d/20!\n\nYou have fully mastered Java OOP!" % [final_score]
			else:
				_current_battle_quote = "LEVEL %d COMPLETE!\nKnowledge is power! You scored %d/20 on this module!" % [current_level, final_score]
			
			await _display_combat_results_dialog(true)
			await _record_analytics(true) 
			change_state(CombatState.CLEANUP)
		else:
			battles_won -= 1 
			consecutive_losses += 1
			_current_battle_quote = "You only scored %d/20. Study carefully and try again!" % [final_score]
			
			await _display_combat_results_dialog(false)
			
			Transition.clear.call_deferred(0.2)
			await _record_analytics(false) 
			_show_game_over_ui()

# ==============================================================================
# --- ANALYTICS AND DATABASE INTEGRATION ---
# ==============================================================================
func _record_analytics(is_victory: bool) -> void:
	if _analytics_saved: return
	_analytics_saved = true
	
	_time_taken = int(Time.get_unix_time_from_system() - _battle_start_time)
	var p_name = _get_player_name()
	if p_name == "Guest" or p_name == "": 
		print("Analytics Aborted: User is Guest.")
		return
	
	var attempting_level = battles_won
	if is_victory: attempting_level = battles_won - 1 
		
	var ghost_index = attempting_level % 7
	var topic = "Unknown"
	
	match ghost_index:
		0: topic = "Module 1: Java Constructor"
		1: topic = "Module 2: Basic Java OOP"
		2: topic = "Module 3: Encapsulation"
		3: topic = "Module 4: Inheritance"
		4: topic = "Module 5: Polymorphism"
		5: topic = "Module 6: Abstraction"
		6: topic = "Level 7: The Final Exam"
		
	var final_score = _quiz_score_part1 + _quiz_score_part2
	var total_correct = final_score
	var total_qs = _current_q_idx
	
	var xp_earned = final_score * 25
	var badge_bug_hunter = "false"
	var badge_speed_coder = "false"
	
	if is_victory:
		if consecutive_losses == 0:
			xp_earned += 50
		if _time_taken < 120:
			xp_earned += 100
			badge_speed_coder = "true"
		if final_score >= 20: 
			badge_bug_hunter = "true"
			xp_earned += 100

	# Ensure highest_level correctly reflects if the game is fully beaten
	var true_highest_level = battles_won if is_victory else attempting_level
	var game_completed_flag = "true" if (true_highest_level >= 7 and is_victory) else "false"

	var data = {
		"username": p_name,
		"highest_level": str(true_highest_level),
		"is_victory": "true" if is_victory else "false",
		"module_id": str(ghost_index),
		"topic_name": topic,
		"correct_answers": str(total_correct),
		"total_questions": str(total_qs),
		"score": str(final_score),
		"time_taken": str(_time_taken),
		"xp_earned": str(xp_earned),
		"badge_bug_hunter": badge_bug_hunter,
		"badge_speed_coder": badge_speed_coder,
		"game_completed": game_completed_flag
	}
	
	var q = ""
	for k in data.keys(): 
		if q != "": q += "&"
		q += k.uri_encode() + "=" + data[k].uri_encode()
	
	var http = HTTPRequest.new()
	get_tree().root.add_child(http)
	http.request_completed.connect(func(_res, _code, _hdrs, bd):
		print("SAVE PROGRESS RESPONSE: ", bd.get_string_from_utf8())
		http.queue_free()
	)
	http.request("http://127.0.0.1/game_api/save_progress.php", ["Content-Type: application/x-www-form-urlencoded"], HTTPClient.METHOD_POST, q)
	await http.request_completed 

func _record_abandoned_analytics() -> void:
	if _analytics_saved: return
	_analytics_saved = true
	_time_taken = int(Time.get_unix_time_from_system() - _battle_start_time)
	var p_name = _get_player_name()
	if p_name == "Guest" or p_name == "": return
	
	var attempting_level = battles_won
	var ghost_index = attempting_level % 7
	var topic = "Unknown"
	
	match ghost_index:
		0: topic = "Module 1: Java Constructor"
		1: topic = "Module 2: Basic Java OOP"
		2: topic = "Module 3: Encapsulation"
		3: topic = "Module 4: Inheritance"
		4: topic = "Module 5: Polymorphism"
		5: topic = "Module 6: Abstraction"
		6: topic = "Level 7: The Final Exam"
		
	var final_score = _quiz_score_part1 + _quiz_score_part2
	var total_correct = final_score
	var total_qs = _current_q_idx
		
	var data = {
		"username": p_name,
		"highest_level": str(attempting_level),
		"is_victory": "false",
		"module_id": str(ghost_index),
		"topic_name": topic,
		"correct_answers": str(total_correct),
		"total_questions": str(total_qs),
		"score": str(final_score),
		"time_taken": str(_time_taken),
		"xp_earned": "0",
		"badge_bug_hunter": "false",
		"badge_speed_coder": "false",
		"game_completed": "false"
	}
	
	var q = ""
	for k in data.keys(): 
		if q != "": q += "&"
		q += k.uri_encode() + "=" + data[k].uri_encode()
	
	var http = HTTPRequest.new()
	var root = Engine.get_main_loop().root
	if root:
		root.call_deferred("add_child", http)
		http.request_completed.connect(func(_res, _code, _hdrs, bd): http.queue_free())
		http.call_deferred("request", "http://127.0.0.1/game_api/save_progress.php", ["Content-Type: application/x-www-form-urlencoded"], HTTPClient.METHOD_POST, q)

func _go_to_main_menu() -> void:
	if Music: Music.stop()
	
	# HIDE AND CLEAN UP COMBAT SO IT SAFELY EXITS
	hide()
	for child in _combat_container.get_children(): 
		child.free()
	current_state = CombatState.INACTIVE
	CombatEvents.combat_finished.emit(false) 
	
	var gfm = get_node_or_null("/root/GameFlowManager")
	if gfm != null:
		gfm.change_state(0) 
	else:
		var p_name = _get_player_name()
		var menu_paths = [
			"res://login_screen.tscn",
			"res://src/login_screen.tscn",
			"res://src/ui/login_screen.tscn",
			"res://src/ui/main_menu.tscn",
			"res://src/menu/login_screen.tscn",
			"res://src/scenes/login_screen.tscn"
		]
		var loaded_scene = null
		for path in menu_paths:
			if ResourceLoader.exists(path):
				loaded_scene = load(path)
				break
		if loaded_scene:
			var menu_instance = loaded_scene.instantiate()
			menu_instance.set("current_player_username", p_name)
			menu_instance.set("is_login_mode", false)
			get_tree().root.add_child(menu_instance)
			if get_tree().current_scene:
				get_tree().current_scene.queue_free()
			get_tree().current_scene = menu_instance
			menu_instance.call_deferred("show_main_menu")
		else:
			change_state(CombatState.CLEANUP) 

func _state_cleanup() -> void:
	var p_name = _get_player_name().strip_edges()
	var f = FileAccess.open("user://has_played_before_" + p_name + ".txt", FileAccess.WRITE)
	if f:
		f.store_string("true")
		f.close()

	_notification_queue.clear()
	_is_showing_notification = false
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
	
	var gfm = get_node_or_null("/root/GameFlowManager")
	if gfm != null:
		gfm.change_state(3) 
	else:
		var root = get_tree().root
		for i in range(root.get_child_count()):
			var node = root.get_child(i)
			if node.has_method("show_main_menu"):
				node.show_main_menu()
				break
				
	Transition.clear.call_deferred(0.2)

# ==============================================================================
# --- HELPER FUNCTIONS ---
# ==============================================================================
static var ALL_BACKGROUNDS_INITIALIZED: bool = false
static func _init_backgrounds() -> void:
	if ALL_BACKGROUNDS_INITIALIZED: return
	ALL_BACKGROUNDS_INITIALIZED = true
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
	
	var battle_dimmer = ColorRect.new()
	battle_dimmer.color = Color(0.0, 0.0, 0.0, 0.70) 
	
	if arena_node is Control:
		battle_dimmer.set_anchors_preset(Control.PRESET_FULL_RECT)
	else:
		battle_dimmer.custom_minimum_size = Vector2(8000, 8000)
		battle_dimmer.position = Vector2(-4000, -4000)
		
	battle_dimmer.z_index = -5
	arena_node.add_child(battle_dimmer)

	if ALL_BACKGROUNDS.is_empty(): return
	
	if UNUSED_BACKGROUNDS.is_empty(): 
		UNUSED_BACKGROUNDS = ALL_BACKGROUNDS.duplicate()
		UNUSED_BACKGROUNDS.shuffle()
		
	var current_bg_texture = UNUSED_BACKGROUNDS.pop_back()
	var bg_node = arena_node.get_node_or_null("Background")
	
	if bg_node == null: 
		bg_node = arena_node.get_node_or_null("BG")
		
	if bg_node:
		if bg_node is Sprite2D: 
			bg_node.texture = current_bg_texture
			bg_node.modulate.a = 0.25 
		elif bg_node is TextureRect: 
			bg_node.texture = current_bg_texture
			bg_node.modulate.a = 0.25 

func _pick_new_quote_for_battle() -> void:
	var ghost_index = battles_won % 7
	var concept = _get_random_concept_for_module(ghost_index)
	_current_battle_quote = concept["name"] + " - " + concept["desc"]

func _replace_dialogic_text_once(node: Node) -> void:
	if not is_instance_valid(node) or node.is_queued_for_deletion(): return
	if node is Label or node is RichTextLabel:
		var text_lower = node.text.to_lower()
		if "wanted to find some coins" in text_lower or "animasl" in text_lower: node.text = _current_battle_quote
	for i in range(node.get_child_count()):
		var child = node.get_child(i)
		if is_instance_valid(child) and not child.is_queued_for_deletion(): _replace_dialogic_text_once(child)

func _get_next_actor() -> Battler:
	var battlers: = _battler_roster.get_battlers()
	var ready_to_act_battlers: = _battler_roster.find_ready_to_act_battlers(battlers)
	if ready_to_act_battlers.is_empty(): return null
	ready_to_act_battlers.sort_custom(Battler.sort)
	return ready_to_act_battlers.front()

func _buff_healing_skills(battler: Node) -> void:
	if not "actions" in battler: return
	
	# ==========================================
	# INCREASED BASE HEAL AMOUNT TO 200
	# ==========================================
	var new_heal_amount = 200 + (battles_won * 20) 
	
	for act in battler.actions:
		var script_name = str(act.get_script().resource_path).to_lower() if act.get_script() else ""
		var res_name = str(act.resource_name).to_lower() if act.resource_name else ""
		var class_name_str = str(act.get_class())
		if "heal" in script_name or "heal" in res_name or "Heal" in class_name_str:
			for prop in ["heal_amount", "amount", "base_amount", "base_heal", "power", "value", "health_restored"]:
				if prop in act: act.set(prop, new_heal_amount) 

func _merge_and_remove_nutsy() -> void:
	var player_battlers = _battler_roster.get_player_battlers()
	var main_char: Node = null
	var nutsy: Node = null
	
	for battler in player_battlers:
		var b_name = battler.name.to_lower()
		if battler.get("stats") and battler.stats.get("character_name"): 
			b_name += battler.stats.character_name.to_lower()
			
		if "matsy" in b_name or "kate" in b_name or "nutsy" in b_name: 
			nutsy = battler
		else:
			main_char = battler # Assign to the main character cleanly instead of searching for baloo!
			
	if main_char != null and nutsy != null:
		if main_char.get("stats") != null and nutsy.get("stats") != null:
			if "attack" in main_char.stats and "attack" in nutsy.stats: main_char.stats.attack += nutsy.stats.attack
			if "defense" in main_char.stats and "defense" in nutsy.stats: main_char.stats.defense += nutsy.stats.defense
			if "speed" in main_char.stats and "speed" in nutsy.stats: main_char.stats.speed += nutsy.stats.speed
		if "actions" in main_char and "actions" in nutsy:
			for act in nutsy.actions:
				if "battler" in act: act.battler = main_char
				if "source" in act: 
					act.source = main_char
				if not main_char.actions.has(act): main_char.actions.append(act)
			nutsy.actions.clear()
			_buff_healing_skills(main_char)
			main_char.set_meta("full_skill_deck", main_char.actions.duplicate())
		nutsy.queue_free()

func _replace_battler_sprite(node: Node, tex: Texture2D) -> void:
	if node is Sprite2D: node.texture = tex
	for child in node.get_children(): _replace_battler_sprite(child, tex)

func _display_combat_results_dialog(is_player_victory: bool):
	var player_party_leader_name: = _battler_roster.get_player_battlers()[0].name.replace("_", " ")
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
	timer.timeout.connect(func(): if is_inside_tree() and get_tree() and is_instance_valid(get_tree().root): _replace_dialogic_text_once(get_tree().root))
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
	
	if ResourceLoader.exists("res://assets/logo.png"):
		var logo_rect = TextureRect.new()
		logo_rect.texture = load("res://assets/logo.png") as Texture2D
		logo_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		logo_rect.custom_minimum_size = Vector2(0, 150)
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
	btn_normal.corner_radius_top_left = 12
	btn_normal.corner_radius_top_right = 12
	btn_normal.corner_radius_bottom_left = 12
	btn_normal.corner_radius_bottom_right = 12
	var btn_hover = btn_normal.duplicate()
	btn_hover.bg_color = Color("#6b4c3a") 
	
	var btn_rematch = Button.new()
	btn_rematch.text = "Rematch"
	btn_rematch.custom_minimum_size = Vector2(400, 80)
	btn_rematch.focus_mode = Control.FOCUS_ALL 
	btn_rematch.add_theme_stylebox_override("normal", btn_normal)
	btn_rematch.add_theme_stylebox_override("hover", btn_hover)
	btn_rematch.add_theme_stylebox_override("pressed", btn_normal)
	btn_rematch.add_theme_font_size_override("font_size", 32)
	btn_rematch.add_theme_color_override("font_color", Color("#f0e6d2"))
	vbox.add_child(btn_rematch)

	var btn_back = Button.new()
	btn_back.text = "Back" # CHANGED
	btn_back.custom_minimum_size = Vector2(400, 80)
	btn_back.focus_mode = Control.FOCUS_ALL 
	btn_back.add_theme_stylebox_override("normal", btn_normal)
	btn_back.add_theme_stylebox_override("hover", btn_hover)
	btn_back.add_theme_stylebox_override("pressed", btn_normal)
	btn_back.add_theme_font_size_override("font_size", 32)
	btn_back.add_theme_color_override("font_color", Color("#f0e6d2"))
	vbox.add_child(btn_back)

	btn_rematch.pressed.connect(func(): go_layer.queue_free(); Transition.clear.call_deferred(0.1); for child in _combat_container.get_children(): child.free(); change_state(CombatState.SETUP))
	btn_back.pressed.connect(func(): go_layer.queue_free(); Transition.clear.call_deferred(0.1); _go_to_main_menu())
	await get_tree().create_timer(0.05).timeout; if is_instance_valid(btn_rematch): btn_rematch.grab_focus()
