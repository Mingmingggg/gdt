class_name AttackBattlerAction extends BattlerAction

const ATTACK_DISTANCE: = 350.0

@export var hit_chance: float = 100.0
@export var base_damage: int = 50


func execute() -> void:
	BattlerAction.difficulty_action_counter += 1
	var diff_multiplier: float = 1.0
	var hit_boost: float = 0.0
	var base_damage_boost: float = 0.0
	
	if not is_instance_valid(source) or source.get_tree() == null: return
	
	if not source.is_player:
		diff_multiplier = 1.0 + (BattlerAction.difficulty_action_counter * 0.01) 
		base_damage_boost = 5.0 
		hit_boost = 30.0 + (BattlerAction.difficulty_action_counter * 0.5) 

	assert(not cached_targets.is_empty(), "An attack action requires a target.")
	var first_target: = cached_targets[0]

	await source.get_tree().create_timer(0.1).timeout
	if not is_instance_valid(source) or source.get_tree() == null: return

	var origin: = source.position
	var attack_normal: float = sign(source.position.x - first_target.position.x)
	var destination: = first_target.position + Vector2(ATTACK_DISTANCE*attack_normal, 0)

	var tween: = source.create_tween().set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(source, "position", destination, 0.25)
	await tween.finished
	if not is_instance_valid(source) or source.get_tree() == null: return

	await source.get_tree().create_timer(0.1).timeout
	if not is_instance_valid(source) or source.get_tree() == null: return
	
	for target in cached_targets:
		if not is_instance_valid(target): continue
		
		var modified_damage: float = base_damage + source.stats.attack + base_damage_boost
		var damage_dealt: float = (modified_damage + (randf()-0.5)*0.2 * modified_damage) * diff_multiplier
		
		var to_hit: float = (hit_chance * (source.stats.hit_chance / 100.0)) * diff_multiplier + hit_boost
		
		var hit: = BattlerHit.new(damage_dealt, to_hit)
		target.take_hit(hit)
		
		await source.get_tree().create_timer(0.1).timeout
		if not is_instance_valid(source) or source.get_tree() == null: return
	
	await source.get_tree().create_timer(0.1).timeout
	if not is_instance_valid(source) or source.get_tree() == null: return

	tween = source.create_tween().set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(source, "position", origin, 0.25)
	await tween.finished
	if not is_instance_valid(source) or source.get_tree() == null: return

	await source.get_tree().create_timer(0.1).timeout
