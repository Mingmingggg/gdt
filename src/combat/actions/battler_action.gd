## Discrete actions that a [Battler] may take on its turn.
@abstract
class_name BattlerAction extends Resource

enum TargetScope { SELF, SINGLE, ALL }

static var difficulty_action_counter: int = 0

# ==============================================================================
# --- FOCUSED LECTURE EXTRACTIONS (ALIGNED TO THE 6 GHOSTS) ---
# ==============================================================================

static var DATASET_CONSTRUCTOR: Array[Dictionary] = [
	{"name": "Java Constructor", "desc": "Special types of methods used to initialize an object when it is created."},
	{"name": "Constructor Name Rule", "desc": "A constructor must have the exact same name as the class in which it is defined."},
	{"name": "No Return Type", "desc": "Constructors have no explicit return type, not even void."},
	{"name": "Constructor Overload", "desc": "Having more than one constructor in a class with different parameter lists."},
	{"name": "The this() Keyword", "desc": "Used to call another constructor within the same class."},
	{"name": "The super() Keyword", "desc": "Used to call the constructor of the superclass."},
	{"name": "Default Constructor", "desc": "Automatically created by the Java compiler if we do not create any constructor."},
	{"name": "Parameterized Constructor", "desc": "A constructor that takes arguments to initialize objects with specific values."},
	{"name": "Constructor Invocation", "desc": "Automatically invoked when you create an object using the 'new' keyword."},
	{"name": "Copy Constructor", "desc": "Creates a new object as a copy of an existing object."}
]

static var DATASET_BASIC_OOP: Array[Dictionary] = [
	{"name": "OOP Model", "desc": "Organizes software design around data, or objects, rather than functions and logic."},
	{"name": "Object", "desc": "An instance of a class containing state and behavior."},
	{"name": "Class", "desc": "A blueprint that defines what attributes and behaviors the objects of that type will have."},
	{"name": "Attributes", "desc": "Variables inside a class that hold the state of an object."},
	{"name": "Methods", "desc": "Functions defined within a class that describe object behavior."},
	{"name": "Instantiation", "desc": "The process of creating an object from a class using the 'new' keyword."},
	{"name": "Procedural Programming", "desc": "Structures a program around procedures or functions instead of objects."},
	{"name": "Naming Conventions", "desc": "A set of guidelines that developers follow to write clear and readable code."},
	{"name": "Readability", "desc": "Consistent naming makes it easier for developers to read and understand code."},
	{"name": "Avoiding Ambiguity", "desc": "Clear, descriptive names reduce confusion about what a class, method, or variable does."}
]

static var DATASET_ENCAPSULATION: Array[Dictionary] = [
	{"name": "Encapsulation", "desc": "The bundling of data and methods into a single unit to protect internal states."},
	{"name": "Data Hiding", "desc": "Restricting direct access to an object's fields by making them private."},
	{"name": "Getter Method", "desc": "A public method used to safely read the value of a private field."},
	{"name": "Setter Method", "desc": "A public method used to safely modify the value of a private field."},
	{"name": "private", "desc": "Access modifier ensuring a field cannot be accessed outside its own class."},
	{"name": "public", "desc": "Access modifier allowing methods or fields to be accessed from anywhere."},
	{"name": "Variable Shadowing", "desc": "Occurs when a method parameter shares the exact same name as a class field."},
	{"name": "The 'this' Keyword", "desc": "A reference to the current object, used to clarify shadowed variables."},
	{"name": "Scanner Class", "desc": "Used in Java to accept user input (e.g., Scanner input = new Scanner(System.in))."},
	{"name": "Read-Only Class", "desc": "A class that provides getters but no setters for its fields."}
]

static var DATASET_INHERITANCE: Array[Dictionary] = [
	{"name": "Inheritance", "desc": "A mechanism where a new class acquires the properties and methods of an existing class."},
	{"name": "Superclass", "desc": "The base class whose properties and methods are inherited."},
	{"name": "Subclass", "desc": "The class that inherits from another class and can add its own features."},
	{"name": "extends", "desc": "The keyword used in Java to declare that a class inherits from another."},
	{"name": "Code Reusability", "desc": "The main advantage of inheritance, preventing code duplication."},
	{"name": "IS-A Relationship", "desc": "The logical relationship inheritance represents (e.g., Dog IS-A Animal)."},
	{"name": "Single Inheritance", "desc": "Subclasses inherit the features of one superclass."},
	{"name": "Multiple Inheritance", "desc": "Not supported by Java through classes (prevents the Diamond Problem)."},
	{"name": "Multilevel Inheritance", "desc": "A derived class inherits a base class and acts as a base to another class."},
	{"name": "Hierarchical Inheritance", "desc": "One class serves as a superclass for more than one subclass."}
]

static var DATASET_POLYMORPHISM: Array[Dictionary] = [
	{"name": "Polymorphism", "desc": "The ability of an object to take on many forms or respond differently to the same method."},
	{"name": "Method Overriding", "desc": "When a subclass provides a specific implementation for a method defined in its parent."},
	{"name": "Method Overloading", "desc": "Having multiple methods with the same name but different parameters in one class."},
	{"name": "Compile-Time Polymorphism", "desc": "Achieved through method overloading (Static Binding)."},
	{"name": "Runtime Polymorphism", "desc": "Achieved through method overriding (Dynamic Binding)."},
	{"name": "Upcasting", "desc": "Assigning a subclass object to a superclass reference variable."},
	{"name": "@Override", "desc": "An annotation indicating a method is meant to replace a parent method."},
	{"name": "Dynamic Method Dispatch", "desc": "The process where a call to an overridden method is resolved at runtime."},
	{"name": "Method Signature", "desc": "The method name and its parameter list, which must match exactly when overriding."},
	{"name": "Downcasting", "desc": "Casting a superclass reference back to a subclass reference (requires explicit cast)."}
]

static var DATASET_ABSTRACTION: Array[Dictionary] = [
	{"name": "Abstraction", "desc": "Hiding complex implementation details and showing only the essential features."},
	{"name": "Abstract Class", "desc": "A class declared with the 'abstract' keyword that cannot be instantiated."},
	{"name": "Abstract Method", "desc": "A method without a body that MUST be implemented by subclasses."},
	{"name": "Interface", "desc": "A completely abstract contract containing abstract methods and constants."},
	{"name": "implements", "desc": "The keyword used by a class to fulfill the contract defined by an interface."},
	{"name": "Instantiation Error", "desc": "Occurs if you try to use 'new' directly on an abstract class or interface."},
	{"name": "Partial Abstraction", "desc": "Achieved using Abstract Classes (can have both abstract and concrete methods)."},
	{"name": "100% Abstraction", "desc": "Traditionally achieved using Interfaces."},
	{"name": "Multiple Interfaces", "desc": "Java allows a class to implement many of these, bypassing single inheritance limits."},
	{"name": "Concrete Class", "desc": "A regular class that provides full implementation for all inherited abstract methods."}
]

static var SHOWN_LESSONS: Array = []

@export_group("UI")
@export var icon: Texture2D
@export var label: String = "Base action"
@export var description: String = "A combat action."
@export var name: String = "Base action" 

@export_group("Targets")
@export var target_scope: = TargetScope.SINGLE
@export var targets_friendlies: = false
@export var targets_enemies: = false

@export_group("")
@export var element: = Elements.Types.NONE
@export_range(0, 10) var energy_cost: = 0
@export_range(0.0, 100.0) var readiness_saved: = 0.0

var cached_targets: Array[Battler] = []
var source: Battler
var battler_roster: BattlerRoster

func can_execute() -> bool:
	if source == null or source.stats.health <= 0 or source.stats.energy < energy_cost: return false
	return !get_possible_targets().is_empty()

func is_target_valid(target: Battler) -> bool:
	return target.is_selectable and target.stats.health > 0

@abstract
func execute() -> void

func get_possible_targets() -> Array[Battler]:
	var possible_targets: Array[Battler] = []
	if target_scope == TargetScope.SELF: possible_targets.append(source)
	elif source.is_player:
		if targets_friendlies: possible_targets.append_array(battler_roster.get_player_battlers())
		if targets_enemies: possible_targets.append_array(battler_roster.get_enemy_battlers())
	else:
		if targets_friendlies: possible_targets.append_array(battler_roster.get_enemy_battlers())
		elif targets_enemies: possible_targets.append_array(battler_roster.get_player_battlers())
	
	possible_targets = battler_roster.find_live_battlers(possible_targets)
	return possible_targets

func can_target_battler(target: Battler) -> bool:
	return target.is_selectable and target.stats.health > 0

func targets_all() -> bool:
	return target_scope == TargetScope.ALL
