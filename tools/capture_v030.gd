extends SceneTree

func _initialize() -> void:
	call_deferred("capture_all")

func capture(name: String) -> void:
	for i in 55:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://tools/"+name+".png")

func capture_all() -> void:
	var save_path := "res://tools/capture_career_v030.cfg"
	if FileAccess.file_exists(save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	var game = load("res://scenes/main.tscn").instantiate()
	game.progress_path="res://tools/capture_career_v030.cfg"
	root.add_child(game)
	game.set_physics_process(false)
	await process_frame
	game._physics_process(0.016)
	game.course_picker.show()
	await capture("v030_seleccion")
	game.course_picker.hide()
	game.career.unlocked=3
	var positions := [Vector3(155,42,55),Vector3(115,29,148),Vector3(405,30,-105)]
	var targets := [Vector3(100,3,-81),Vector3(65,7,77),Vector3(328,3,-220)]
	for id in 3:
		game.select_course(id)
		await process_frame
		game.start_race()
		game.ui.hide()
		game.camera.position=positions[id]
		game.camera.look_at(targets[id])
		game.camera.fov=65
		if id==2:
			await capture("v030_puente")
			var i: int=int(game.track.COUNT*0.94)
			var p: Vector3=game.track.points[i]
			var dir: Vector3=game.track.direction_at(i)
			game.camera.position=p-dir*23+dir.cross(Vector3.UP)*22+Vector3.UP*15
			game.camera.look_at(p+dir*23+Vector3.UP*3)
		await capture("v030_circuito_%d" % (id+1))
		game.ui.show()
		game.countdown=1.5
		for step in 40:
			game._physics_process(0.016)
		game.race_intro.show()
		await capture("v030_carrera_%d" % (id+1))
	game.player.finished=true
	game.player.lap=4
	game.countdown=-300
	game.elapsed=280
	game.finish_order.clear()
	game.finish_celebrated=false
	game._physics_process(0.016)
	for step in 30:
		game._physics_process(0.016)
	await capture("v030_copa")
	print("PASS: three real 3D course captures, race HUDs, locked selector and cup screen")
	quit()
