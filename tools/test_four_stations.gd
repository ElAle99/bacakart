extends SceneTree

func _initialize() -> void:
	call_deferred("verify")

func verify() -> void:
	var errors := 0
	for id in 3:
		var track := LagoonTrack.new()
		track.course_id=id
		root.add_child(track)
		var locations: Array[int]=[]
		for box in track.boxes:
			var index := track.nearest(box.position)
			if not locations.has(index):
				locations.append(index)
		if track.boxes.size()!=12 or locations.size()!=4:
			push_error("Expected four stations with three boxes each")
			errors+=1
		print("COURSE ",id+1,": stations=",locations.size()," boxes=",track.boxes.size())
		track.queue_free()
		await process_frame
	quit(0 if errors==0 else 1)
