extends SceneTree

func _initialize() -> void:
	call_deferred("run_checks")

func run_checks() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	game.progress_path="res://tools/qa_visual_models.cfg"
	root.add_child(game)
	await process_frame
	for i in 6:
		game.select_pilot(i)
		await process_frame
		assert(game.showcase.pilot==game.PILOTS[i])
		assert(is_instance_valid(game.showcase.pilot_model.head))
		assert(game.pilot_title.text==game.PILOTS[i])
	print("PASS: six pilots, articulated models and menu selection")
	game.start_race()
	await process_frame
	assert(game.racers.size()==6)
	for kart in game.racers:
		assert(kart.wheels.size()==4 and kart.front_wheels.size()==2)
		for wheel in kart.wheels:
			assert(is_instance_valid(wheel))
		kart.drive(0.016,true)
	game.player.boost=2
	game.player.shield=2
	game.player.drive(0.016,true)
	assert(game.player.bubble.visible)
	assert(game.player.exhausts[0].visible)
	game.paused=true
	var before_pause: Vector3=game.player.position
	var time_before_pause: float=game.elapsed
	game._physics_process(0.5)
	assert(game.player.position==before_pause and game.elapsed==time_before_pause)
	game.paused=false
	print("PASS: pause freezes vehicle and race timer")
	print("PASS: animated wheel pivots survive batching; shield and boost visible")
	game.player.finished=true
	game._physics_process(0.016)
	assert(game.finish_order.has(game.player))
	assert(game.result_panel.visible)
	print("PASS: finish celebration and results HUD")
	game.show_menu()
	assert(game.menu.visible and not game.hud.visible)
	game.start_race()
	await process_frame
	assert(game.finish_order.is_empty())
	assert(not game.player.finished)
	print("PASS: return to menu and restart retains race lifecycle")
	game.queue_free()
	await process_frame
	quit()
