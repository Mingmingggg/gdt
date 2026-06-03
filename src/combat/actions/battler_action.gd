## Discrete actions that a [Battler] may take on its turn.
@abstract
class_name BattlerAction extends Resource

enum TargetScope { SELF, SINGLE, ALL }

static var difficulty_action_counter: int = 0

# ==============================================================================
# --- FOCUSED LECTURE EXTRACTIONS (ALIGNED TO THE 6 GHOSTS - 20 PER MODULE) ---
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
	{"name": "Copy Constructor", "desc": "Creates a new object as a copy of an existing object."},
	{"name": "Constructor Chaining", "desc": "Calling one constructor from another constructor within the same class using this()."},
	{"name": "Private Constructor", "desc": "Prevents other classes from instantiating the class, often used in Singleton patterns."},
	{"name": "Implicit super() Call", "desc": "The compiler automatically inserts a no-arg super() call if no explicit constructor call is made."},
	{"name": "Instance Initialization Block", "desc": "A block of code run before constructors whenever an object is created."},
	{"name": "Static Initialization Block", "desc": "A block of code run once when the class is loaded into memory, before any objects are made."},
	{"name": "Memory Allocation", "desc": "Constructors don't allocate memory themselves; the 'new' keyword does, then the constructor initializes it."},
	{"name": "Constructor vs Method", "desc": "Constructors have no return type and match the class name; methods must have a return type."},
	{"name": "Final Constructor", "desc": "Constructors cannot be marked 'final', 'abstract', or 'static' in Java."},
	{"name": "Copying Objects", "desc": "Unlike C++, Java doesn't provide a default copy constructor; you must write it yourself manually."},
	{"name": "Recursive Constructor Invocation", "desc": "A compile-time error in Java when constructors call each other in an infinite loop."}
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
	{"name": "Avoiding Ambiguity", "desc": "Clear, descriptive names reduce confusion about what a class, method, or variable does."},
	{"name": "State", "desc": "The data or values stored in an object's fields at any given time."},
	{"name": "Behavior", "desc": "The actions an object can perform, defined by its methods."},
	{"name": "Static Keyword", "desc": "Belongs to the class rather than instances; shared among all objects of a class."},
	{"name": "Local Variable", "desc": "A variable declared inside a method, accessible only within that method's scope."},
	{"name": "Instance Variable", "desc": "A non-static field declared in a class, unique to each object instance."},
	{"name": "Method Signature", "desc": "Comprises the method name and its parameter types (but not the return type)."},
	{"name": "Garbage Collection", "desc": "Java's automatic process of freeing up memory by destroying unreferenced objects."},
	{"name": "POJO", "desc": "Plain Old Java Object; a simple object not bound by any special restriction other than Java conventions."},
	{"name": "Message Passing", "desc": "How objects interact and communicate with each other by invoking methods."},
	{"name": "Null Reference", "desc": "A reference variable that does not point to any actual object in memory."}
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
	{"name": "Read-Only Class", "desc": "A class that provides getters but no setters for its fields."},
	{"name": "Package-Private", "desc": "The default access level in Java when no modifier is specified; visible within the same package."},
	{"name": "Protected Modifier", "desc": "Access level allowing visibility to classes in the same package and subclasses in other packages."},
	{"name": "Immutability", "desc": "An object whose state cannot be modified after it is created, achieved by making fields private and final without setters."},
	{"name": "Data Validation", "desc": "A key benefit of setters, allowing checks (like ensuring age > 0) before modifying internal data."},
	{"name": "Loose Coupling", "desc": "A design goal aided by encapsulation, where classes depend less on the internal workings of other classes."},
	{"name": "Information Hiding", "desc": "The practice of concealing implementation details from users of a class."},
	{"name": "JavaBean", "desc": "A standard for writing classes involving a public no-arg constructor, private properties, and public getters/setters."},
	{"name": "Read-Write Access", "desc": "Controlled by providing both getter (read) and setter (write) methods for a private field."},
	{"name": "Write-Only Class", "desc": "A class that provides setter methods but no getter methods, though this is rare."},
	{"name": "API Contract", "desc": "Public methods of an encapsulated class form a contract, keeping internal changes from breaking external code."}
]

static var DATASET_INHERITANCE: Array[Dictionary] = [
	{"name": "Inheritance", "desc": "A mechanism where a new class acquires the properties and methods of an existing class."},
	{"name": "Superclass", "desc": "The base class whose properties and methods are inherited."},
	{"name": "Subclass", "desc": "The class that inherits from another class and can add its own features."},
	{"name": "extends", "desc": "The keyword used in Java to declare that a class inherits from another."},
	{"name": "Code Reusability", "desc": "The main advantage of inheritance, preventing code duplication."},
	{"name": "IS-A Relationship", "desc": "The logical relationship inheritance represents (e.g., Dog IS-A Animal)."},
	{"name": "Single Inheritance", "desc": "Subclasses inherit the features of exactly one superclass."},
	{"name": "Multiple Inheritance", "desc": "Not supported by Java through classes (prevents the Diamond Problem)."},
	{"name": "Multilevel Inheritance", "desc": "A derived class inherits a base class and acts as a base to another class."},
	{"name": "Hierarchical Inheritance", "desc": "One class serves as a superclass for more than one subclass."},
	{"name": "java.lang.Object", "desc": "The root class of the Java class hierarchy; every class implicitly inherits from it."},
	{"name": "instanceof Operator", "desc": "Used to test if an object is an instance of a specific class or subclass."},
	{"name": "Method Hiding", "desc": "Occurs when a subclass defines a static method with the same signature as a static method in the superclass."},
	{"name": "Constructor Execution Order", "desc": "In an inheritance chain, parent class constructors complete execution before subclass constructors."},
	{"name": "final Class", "desc": "A class that cannot be extended or inherited by any other class."},
	{"name": "Fragile Base Class", "desc": "A problem where seemingly safe modifications to a base class cause derived classes to malfunction."},
	{"name": "super.method()", "desc": "Syntax used inside a subclass method to explicitly invoke the overridden method from its parent class."},
	{"name": "Object Casting", "desc": "Converting a reference of one type to another within an inheritance hierarchy (Upcasting/Downcasting)."},
	{"name": "IS-A vs HAS-A", "desc": "Inheritance models 'IS-A', whereas Composition models 'HAS-A' (e.g., Car has-a Engine)."},
	{"name": "Subtyping", "desc": "The principle that an instance of a subclass can be used anywhere an instance of the superclass is expected."}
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
	{"name": "Downcasting", "desc": "Casting a superclass reference back to a subclass reference (requires explicit cast)."},
	{"name": "Covariant Return Type", "desc": "Allows an overridden method in a subclass to return a more specific type than the parent method."},
	{"name": "Static Binding", "desc": "Also known as early binding; method calls are resolved at compile time (used for overloaded, static, and private methods)."},
	{"name": "Dynamic Binding", "desc": "Also known as late binding; the JVM determines the actual method implementation to invoke at runtime."},
	{"name": "Varargs Overloading", "desc": "Overloading methods using variable-length arguments (e.g., int... numbers)."},
	{"name": "Type Promotion", "desc": "In method overloading, if an exact parameter match isn't found, Java implicitly promotes smaller primitive types to larger ones."},
	{"name": "Object Type vs Reference Type", "desc": "In 'Animal a = new Dog()', Animal is the reference type, Dog is the actual object type determining runtime behavior."},
	{"name": "Virtual Method Invocation", "desc": "The mechanism by which Java resolves overridden methods at runtime based on object type."},
	{"name": "Overload Resolution", "desc": "The compiler's process of determining which version of an overloaded method to call."},
	{"name": "ClassCastException", "desc": "A runtime error thrown when trying to downcast an object to a type it is not actually an instance of."},
	{"name": "Compile-Time vs Runtime", "desc": "Overloading is resolved at Compile-Time; Overriding is resolved at Runtime."}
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
	{"name": "Concrete Class", "desc": "A regular class that provides full implementation for all inherited abstract methods."},
	{"name": "Default Methods", "desc": "Methods in an interface with a body, introduced in Java 8 to allow adding new methods without breaking implementing classes."},
	{"name": "Static Interface Methods", "desc": "Utility methods inside interfaces that belong to the interface class itself, not instances."},
	{"name": "Functional Interface", "desc": "An interface containing exactly one abstract method, commonly used with lambda expressions."},
	{"name": "Marker Interface", "desc": "An empty interface (no methods or fields) used to signal to the JVM that a class has a special property."},
	{"name": "Interface Inheritance", "desc": "An interface can extend another interface (or multiple interfaces) using the 'extends' keyword."},
	{"name": "Abstract Constructor", "desc": "Abstract classes can have constructors, which are called when a concrete subclass is instantiated."},
	{"name": "Total Abstraction", "desc": "Prior to Java 8, interfaces provided 100% abstraction as they could not contain any method bodies."},
	{"name": "public static final", "desc": "By default, all fields declared in a Java interface are implicitly public, static, and final."},
	{"name": "Loose vs Strict Contract", "desc": "Abstract classes allow sharing state (fields), while interfaces define a strict behavior contract without state."},
	{"name": "Multiple Inheritance of Type", "desc": "Java achieves this by allowing a single class to implement multiple interfaces simultaneously."}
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
