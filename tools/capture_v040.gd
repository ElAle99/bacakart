extends SceneTree

func _initialize() -> void:
	call_deferred("capture_all")

func capture(name: String) -> void:
	for i in 65:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://tools/"+name+".png")

func capture_all() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	game.progress_path="res://tools/capture_career_v040.cfg"
	root.add_child(game)
	game.set_physics_process(false)
	await process_frame
	for i in 6:
		game.select_pilot(i)
		for frame in 30:
			game._physics_process(0.016)
		await capture("v040_vehiculo_%02d_%s" % [i+1,game.PILOTS[i]])
	game.career.unlocked=3
	var positions := [Vector3(155,42,55),Vector3(115,30,185),Vector3(405,30,-105)]
	var targets := [Vector3(100,3,-81),Vector3(60,7,112),Vector3(328,3,-220)]
	for id in 3:
		game.select_course(id)
		await process_frame
		game.start_race()
		game.ui.hide()
		game.camera.position=positions[id]
		game.camera.look_at(targets[id])
		game.camera.fov=65
		if id==2:
			await capture("v040_puente")
			var index: int=int(game.track.COUNT*0.94)
			var p: Vector3=game.track.points[index]
			var dir: Vector3=game.track.direction_at(index)
			game.camera.position=p-dir*23+dir.cross(Vector3.UP)*22+Vector3.UP*15
			game.camera.look_at(p+dir*23+Vector3.UP*3)
		await capture("v040_circuito_%d" % (id+1))
		game.ui.show()
		game.countdown=1.5
		for frame in 50:
			game._physics_process(0.016)
		await capture("v040_carrera_%d" % (id+1))
	print("PASS: six actual GLB menu previews, three widened courses and race grids rendered")
	quit()
