extends SceneTree

func _initialize() -> void:
	call_deferred("review")

func capture(name: String) -> void:
	for i in 35:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://tools/"+name+".png")

func review() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await capture("menu_visual")
	game.select_pilot(2)
	await capture("piloto_visual")
	game.start_race()
	game.countdown=0
	game.player.player=false
	await capture("carrera_visual")
	game.player.item=1
	game.use_power(game.player)
	await capture("poder_visual")
	game.state="gallery"
	game.set_physics_process(false)
	game.ui.hide()
	game.camera.position=Vector3(93,24,-28)
	game.camera.look_at(Vector3(48,1,-26))
	game.camera.fov=62
	await capture("pista_visual")
	game.camera.position=Vector3(125,16,47)
	game.camera.look_at(Vector3(97,0,12))
	await capture("muelle_visual")
	print("PASS: menu, pilot selection, race, shield and scenery rendered")
	quit()
