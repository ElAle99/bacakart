extends SceneTree

var failures: Array[String]=[]
var report: Array[String]=[]
const SAVE := "res://tools/qa_career_v040.cfg"

func _initialize() -> void:
	call_deferred("run_tests")

func check(ok: bool, message: String) -> void:
	if not ok:
		failures.append(message)
		push_error(message)

func log_line(message: String) -> void:
	print(message)
	report.append(message)

func run_tests() -> void:
	seed(30105)
	if FileAccess.file_exists(SAVE):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	var career := CareerProgress.new(SAVE)
	check(career.unlocked==1,"Fresh career must only unlock level 1")
	check(career.record_result(0,4,200)==OK,"Save non-podium result")
	check(CareerProgress.new(SAVE).unlocked==1,"Fourth place must not unlock level 2")
	check(career.record_result(0,3,190)==OK,"Save first podium")
	check(CareerProgress.new(SAVE).unlocked==2,"Level 2 unlock persists")
	check(career.record_result(1,2,260)==OK,"Save second podium")
	check(CareerProgress.new(SAVE).unlocked==3,"Level 3 unlock persists")
	check(career.record_result(2,1,300)==OK,"Save final podium")
	check(CareerProgress.new(SAVE).cup_won,"Cup win persists")
	check(career.record_result(3,1,100)==ERR_INVALID_PARAMETER,"Invalid course rejected")
	log_line("PASS: podium thresholds, atomic save, reload and cup persistence")
	var game = load("res://scenes/main.tscn").instantiate()
	game.progress_path=SAVE
	root.add_child(game)
	game.set_physics_process(false)
	await process_frame
	game.career.unlocked=1
	check(not game.select_course(1),"Locked course cannot be selected")
	game.career.unlocked=3
	for id in 3:
		check(game.select_course(id),"Select unlocked scene %d" % id)
		await process_frame
		var track: LagoonTrack=game.track
		check(track.length_m>=1500 and track.length_m<=2500,"Course length outside 1.5–2.5 km")
		check(track.checkpoint_indices.size()>=24,"Too few checkpoints")
		var baseline: float=[1637.897976,2113.460073,2466.145115][id]
		check(absf(track.length_m-baseline)/baseline<0.03,"Course length changed more than 3 percent")
		var min_radius := INF
		var min_width := INF
		var max_width := 0.0
		for i in track.COUNT:
			min_width=minf(min_width,track.width_at(i))
			max_width=maxf(max_width,track.width_at(i))
			var angle := track.direction_at(posmod(i-1,track.COUNT)).angle_to(track.direction_at((i+1)%track.COUNT))
			min_radius=minf(min_radius,2*track.spacing/maxf(angle,0.0001))
		check(min_width>=13.99 and max_width<=16.01,"Main road width must be 14–16 m")
		check(min_radius>12,"Tight curve must be softened to prevent inner edge folding")
		log_line("WIDTH %d: %.2f–%.2f m; minimum radius %.2f m; length change %.2f percent" % [id+1,min_width,max_width,min_radius,100*(track.length_m-baseline)/baseline])
		var min_gap := INF
		var max_gap := 0.0
		for i in track.COUNT:
			var gap := track.points[i].distance_to(track.points[(i+1)%track.COUNT])
			min_gap=minf(min_gap,gap)
			max_gap=maxf(max_gap,gap)
		check(min_gap>2.5 and max_gap<4.5,"Disconnected road sampling")
		var crossings := 0
		var clearance := INF
		for i in track.COUNT:
			var a := Vector2(track.points[i].x,track.points[i].z)
			var b := Vector2(track.points[(i+1)%track.COUNT].x,track.points[(i+1)%track.COUNT].z)
			for j in range(i+12,track.COUNT):
				if track.COUNT-j+i<12:
					continue
				var c := Vector2(track.points[j].x,track.points[j].z)
				var d := Vector2(track.points[(j+1)%track.COUNT].x,track.points[(j+1)%track.COUNT].z)
				if Geometry2D.segment_intersects_segment(a,b,c,d)!=null:
					crossings+=1
				clearance=minf(clearance,a.distance_to(Geometry2D.get_closest_point_to_segment(a,c,d)))
		check(crossings==0,"Ambiguous crossing in course %d" % id)
		check(clearance>14,"Nonlocal road shoulders overlap in course %d" % id)
		for p in track.building_positions:
			check(track.decoration_clear(p,5.4),"Building intrudes into racing corridor")
		log_line("GEOMETRY %d: %.2f m; %d gates; gaps %.2f–%.2f m; crossings %d; nonlocal clearance %.2f m" % [id+1,track.length_m,track.checkpoint_indices.size(),min_gap,max_gap,crossings,clearance])
		game.start_race()
		game.countdown=0
		game.player.player=false
		for a in game.racers.size():
			var racer: MagicKart=game.racers[a]
			check(racer.vehicle_visual.spins.size()==4 and racer.front_wheels.size()==2,"GLB wheel binding failed")
			check(absf(racer.pace_bias-(a%3-1)*0.55)<0.001,"Pilot pace bias changed")
			for b in range(a+1,game.racers.size()):
				check(game.kart_overlap(racer,game.racers[b]).length()<0.001,"Starting grid vehicles overlap")
		var complete := false
		var elapsed_steps := 0
		for step in 42000:
			game.track._process(1.0/60)
			game._physics_process(1.0/60)
			if game.racers.all(func(r): return r.finished):
				complete=true
				elapsed_steps=step+1
				break
			if step%180==0:
				await process_frame
			if step%6000==5999:
				print("SIMULATION ",id+1," ",step/60,"s laps=",game.racers.map(func(r): return r.lap)," checkpoints=",game.racers.map(func(r): return r.checkpoint))
		check(complete,"Six racers did not finish course %d" % id)
		for r: MagicKart in game.racers:
			var offroad_ratio := float(r.offroad_frames)/maxi(1,r.driving_frames)
			check(offroad_ratio<0.02,"AI repeatedly leaves road: %s course %d" % [r.pilot,id])
			log_line("RACER %d %s: laps=%d; offroad=%.3f%%; max lateral=%.2f m; jumps=%d" % [id+1,r.pilot,r.lap,100*offroad_ratio,r.max_road_error,r.jump_count])
		log_line("RACE %d: all six finished=%s; %.2f simulated seconds" % [id+1,str(complete),elapsed_steps/60.0])
		if id==2:
			check(game.racers.all(func(r): return r.jump_count>=3),"Jump ramps not triggered")
		game.start_race()
		var kart: MagicKart=game.player
		var original_progress := kart.progress
		kart.position=track.points[int(track.COUNT*0.55)]
		kart.drive(1.0/60,true)
		check(kart.checkpoint==1 and kart.lap==1 and kart.progress==original_progress,"Teleport shortcut accepted")
		kart.reset_to_road()
		check(kart.position.distance_to(track.points[kart.last_index])<0.2,"Recovery must use trusted route position")
		kart.position=track.points[0]
		kart.last_index=track.COUNT-1
		kart.checkpoint=1
		kart.update_race_progress(0,0.016,true)
		check(kart.lap==1,"Finish without gates counted")
		kart.last_index=1
		kart.position=track.points[1]+Vector3.UP*0.12
		kart.heading=atan2(-track.direction_at(1).x,-track.direction_at(1).z)
		Input.action_press("accelerate")
		for step in 90:
			kart.drive(1.0/60,true)
		Input.action_release("accelerate")
		check(kart.speed>12,"Player acceleration broken")
		Input.action_press("brake")
		for step in 90:
			kart.drive(1.0/60,true)
		Input.action_release("brake")
		check(kart.speed<1,"Player braking broken")
		kart.last_index=int(50/track.spacing)
		kart.position=track.points[kart.last_index]+Vector3.UP*0.12
		var direction := track.direction_at(kart.last_index)
		kart.heading=atan2(-direction.x,-direction.z)
		kart.speed=22
		kart.velocity=direction*22
		kart.boost=0
		kart.drift_charge=0
		Input.action_press("accelerate")
		Input.action_press("left",0.18)
		Input.action_press("drift")
		for step in 60:
			kart.drive(1.0/60,true)
		check(kart.drift_charge>0.7,"Held drift input must accumulate charge")
		Input.action_release("accelerate")
		Input.action_release("left")
		Input.action_release("drift")
		kart.drive(0.016,true)
		check(kart.boost>0,"Drift release must grant boost")
		for power in 5:
			kart.item=power
			game.use_power(kart)
			check(kart.item==-1,"Power not consumed")
		check(kart.shield>0 and game.traps.size()==1,"Shield or flower broken")
		kart.item=-1
		kart.position=track.boxes[0].position
		track.box_cooldowns[0]=0
		game.collect_item(kart)
		check(kart.item>=0 and track.box_cooldowns[0]>0,"Magic pickup broken")
		log_line("PASS %d: anti-teleport, ordered gates, recovery, controls, drift, five powers and pickups" % [id+1])
		if id==1:
			for p in track.alternate:
				check(track.road_sample(p).distance<0.05,"Alternate road not driveable")
		game.show_menu()
		await process_frame
	log_line("FAILURES: %d" % failures.size())
	var output := FileAccess.open("res://tools/v040_tests.txt",FileAccess.WRITE)
	output.store_string("\n".join(report)+"\n"+"\n".join(failures))
	game.queue_free()
	await process_frame
	quit(0 if failures.is_empty() else 1)
