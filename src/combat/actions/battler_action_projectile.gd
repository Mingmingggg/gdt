class_name RangedBattlerAction extends BattlerAction

@export var attack_distance: = 350.0
@export var attack_time: = 0.25
@export var return_time: = 0.25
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

	assert(not cached_targets.is_empty(), "A ranged attack action requires a target.")
	var first_target: = cached_targets[0]

	await source.get_tree().create_timer(0.1).timeout
	if not is_instance_valid(source) or source.get_tree() == null: return

	var origin: = source.position
	var attack_direction: float = sign(first_target.position.x - source.position.x)
	var destination: = origin + Vector2(attack_distance*attack_direction, 0)

	var tween: = source.create_tween().set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_BACK)
	tween.tween_property(source, "position", destination, attack_time)
	await tween.finished
	if not is_instance_valid(source) or source.get_tree() == null: return

	await source.get_tree().create_timer(0.1).timeout
	if not is_instance_valid(source) or source.get_tree() == null: return
	
	for target in cached_targets:
		if not is_instance_valid(target): continue
		var final_damage = (base_damage + base_damage_boost) * diff_multiplier
		var final_hit = (hit_chance * diff_multiplier) + hit_boost
		
		var hit: = BattlerHit.new(final_damage, final_hit)
		target.take_hit(hit)
		
		await source.get_tree().create_timer(0.1).timeout
		if not is_instance_valid(source) or source.get_tree() == null: return
	
	await source.get_tree().create_timer(0.4).timeout
	if not is_instance_valid(source) or source.get_tree() == null: return

	tween = source.create_tween().set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(source, "position", origin, return_time)
	await tween.finished
	if not is_instance_valid(source) or source.get_tree() == null: return

	await source.get_tree().create_timer(0.1).timeout
