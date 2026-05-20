class_name HealBattlerAction extends BattlerAction

const JUMP_DISTANCE: = 250.0
@export var heal_amount: int = 50

func execute() -> void:
	BattlerAction.difficulty_action_counter += 1
	var diff_multiplier: float = 1.0
	
	if not is_instance_valid(source) or source.get_tree() == null: return
	
	if not source.is_player:
		diff_multiplier = 1.0 + (BattlerAction.difficulty_action_counter * 0.01)

	assert(not cached_targets.is_empty(), "An attack action requires a target.")

	await source.get_tree().create_timer(0.1).timeout
	if not is_instance_valid(source) or source.get_tree() == null: return

	var origin: = source.position

	var tween: = source.create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(source, "position", origin + Vector2(0, -JUMP_DISTANCE), 0.15)
	await tween.finished
	if not is_instance_valid(source) or source.get_tree() == null: return
	
	await source.get_tree().create_timer(0.1).timeout
	if not is_instance_valid(source) or source.get_tree() == null: return
	
	tween = source.create_tween().set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(source, "position", origin, 0.15)
	await tween.finished
	if not is_instance_valid(source) or source.get_tree() == null: return

	await source.get_tree().create_timer(0.1).timeout
	if not is_instance_valid(source) or source.get_tree() == null: return
	
	var hit: = BattlerHit.new(-(heal_amount * diff_multiplier), 100.0)
	for target in cached_targets:
		if not is_instance_valid(target): continue
		target.take_hit(hit)
		await source.get_tree().create_timer(0.1).timeout
		if not is_instance_valid(source) or source.get_tree() == null: return

	await source.get_tree().create_timer(0.1).timeout
