extends SceneTree

func _initialize() -> void:
	call_deferred("benchmark")

func benchmark() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.start_race()
	game.countdown=0
	game.player.player=false
	for i in 100:
		await process_frame
	var samples: Array[float]=[]
	var calls := 0.0
	for i in 480:
		var before := Time.get_ticks_usec()
		await process_frame
		samples.append((Time.get_ticks_usec()-before)/1000.0)
		calls+=Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	var total := 0.0
	for ms in samples:
		total+=ms
	samples.sort()
	var result := "480 rendered frames, 1280x720, six AI racers. Average %.1f FPS; mean %.2f ms; p95 %.2f ms; average draw calls %.0f. Renderer: %s" % [480000/total,total/480,samples[456],calls/480,RenderingServer.get_current_rendering_method()]
	print(result)
	var file := FileAccess.open("res://tools/benchmark.txt",FileAccess.WRITE)
	file.store_string(result+"\nShort automated sample; not a full-race performance guarantee.\n")
	quit()
