extends SceneTree

func _initialize() -> void:
	call_deferred("verify")

func verify() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	game.progress_path="res://tools/qa_music.cfg"
	root.add_child(game)
	game.set_physics_process(false)
	await process_frame
	var ok: bool=game.music.stream is AudioStreamMP3 and game.music.stream.loop and not game.music.playing
	var music_player: AudioStreamPlayer=game.music
	game.start_race()
	ok=ok and game.music==music_player and game.music.playing and game.music!=game.sound
	game.show_menu()
	ok=ok and not game.music.playing
	game.start_race()
	ok=ok and game.music.playing
	print("MUSIC: SILENT MENU / RACE START / LOOP / RESTART: ","PASS" if ok else "FAIL")
	game.queue_free()
	await process_frame
	quit(0 if ok else 1)
