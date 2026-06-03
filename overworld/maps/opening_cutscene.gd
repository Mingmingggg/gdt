extends Cutscene

@export var timeline: DialogicTimeline

func _get_player_name() -> String:
	if FileAccess.file_exists("user://active_user.txt"):
		var f = FileAccess.open("user://active_user.txt", FileAccess.READ)
		if f:
			var txt = f.get_as_text().strip_edges()
			f.close() 
			if txt != "": return txt
			
	if get_tree().root.has_node("Global"): 
		return get_tree().root.get_node("Global").player_name
	
	return "Guest"

func _execute() -> void:
	var p_name = _get_player_name().strip_edges()
	
	# Check if THIS specific player has seen the opening cutscene before
	if FileAccess.file_exists("user://intro_cutscene_seen_" + p_name + ".txt"):
		Music.play(load("res://assets/music/Apple Cider.mp3"))
		queue_free.call_deferred()
		return
		
	# Save that the intro has been seen so it doesn't play on the 2nd time
	var f = FileAccess.open("user://intro_cutscene_seen_" + p_name + ".txt", FileAccess.WRITE)
	if f:
		f.store_string("true")
		f.close()

	$Background/ColorRect.show()
	
	Dialogic.start_timeline(timeline)
	await Dialogic.timeline_ended
	
	await Transition.cover()
	$Background/ColorRect.hide()
	
	Music.play(load("res://assets/music/Apple Cider.mp3"))
	await Transition.clear(2.0)
	
	queue_free.call_deferred()
