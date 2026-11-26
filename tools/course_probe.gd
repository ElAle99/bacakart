extends SceneTree

func _initialize() -> void:
	call_deferred("probe")

func probe() -> void:
	for id in 3:
		var track := load(CourseCatalog.SCENES[id]).instantiate() as LagoonTrack
		root.add_child(track)
		await process_frame
		print("COURSE ",id,": ",track.display_name," length=",track.length_m," samples=",track.COUNT," gates=",track.checkpoint_indices.size())
		track.queue_free()
		await process_frame
	quit()
