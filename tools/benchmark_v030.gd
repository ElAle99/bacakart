extends SceneTree

func _initialize() -> void:
	call_deferred("measure")

func measure() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	game.progress_path="res://tools/benchmark_career_v030.cfg"
	root.add_child(game)
	game.career.unlocked=3
	var lines: Array[String]=[]
	for id in 3:
		game.select_course(id)
		game.start_race()
		game.countdown=0
		game.player.player=false
		for i in 120:
			await process_frame
		var samples: Array[float]=[]
		var calls := 0.0
		for i in 360:
			var start := Time.get_ticks_usec()
			await process_frame
			samples.append((Time.get_ticks_usec()-start)/1000.0)
			calls+=Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
		var total := 0.0
		for ms in samples:
			total+=ms
		samples.sort()
		var line := "%d %s: %.1f FPS mean; %.2f ms p95; %.0f draw calls; %d rendered frames, 1280x720 Forward+ RTX 3050 Laptop" % [id+1,game.track.display_name,360000/total,samples[342],calls/360,360]
		print(line)
		lines.append(line)
	var file := FileAccess.open("res://tools/v030_benchmark.txt",FileAccess.WRITE)
	file.store_string("\n".join(lines)+"\nShort samples at the beginning of each course, not a sustained full-race guarantee.\n")
	quit()
