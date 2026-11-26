extends SceneTree

var errors := 0

func _initialize() -> void:
	call_deferred("verify")

func check(ok: bool,message: String) -> void:
	if not ok:
		push_error(message)
		errors+=1

func verify() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	game.progress_path="res://tools/collision_career_v040.cfg"
	root.add_child(game)
	game.set_physics_process(false)
	game.career.unlocked=3
	await process_frame
	for id in 3:
		game.select_course(id)
		game.start_race()
		await process_frame
		var track: LagoonTrack=game.track
		var index := int(70/track.spacing)
		var p := track.points[index]
		var dir := track.direction_at(index)
		var side := dir.cross(Vector3.UP)
		for i in 3:
			var r: MagicKart=game.racers[i]
			r.position=p+side*(i-1)*3.4+Vector3.UP*0.12
			r.heading=atan2(-dir.x,-dir.z)
			r.rotation.y=r.heading
		for a in 3:
			for b in range(a+1,3):
				check(game.kart_overlap(game.racers[a],game.racers[b]).length()<0.001,"Three abreast overlap")
		var kart: MagicKart=game.player
		for sign_side in [-1,1]:
			kart.position=p+side*(track.width_at(index)/2+1)*sign_side+Vector3.UP*0.12
			kart.heading=atan2(-dir.x,-dir.z)
			kart.speed=0
			kart.velocity=Vector3.ZERO
			kart.drive(0.016,false)
			var road := track.road_sample(kart.position)
			check(road.distance+kart.collision_half_extents.x<=road.width/2+0.12,"Widened boundary ignores full vehicle footprint")
		var other: MagicKart=game.racers[1]
		if other==kart:
			other=game.racers[2]
		kart.position=p+Vector3.UP*0.12
		other.position=kart.position+side
		other.heading=kart.heading
		check(game.kart_overlap(kart,other).length()>0.1,"Overlapping models must collide")
		game.resolve_kart_contact(kart,other)
		check(game.kart_overlap(kart,other).length()<0.001,"Vehicle contact must separate models")
		if id==1:
			check(track.ALTERNATE_WIDTH>=12,"Market alternative narrower than 12 m")
			check(not track.obstacles.is_empty(),"Urban cones missing")
			if track.obstacles.is_empty():
				game.queue_free()
				quit(1)
				return
			var cone: Dictionary=track.obstacles[0]
			kart.position=cone.position+Vector3.UP*0.12
			kart.speed=20
			check(kart.resolve_obstacle(cone,dir),"Visible cone must collide even at exact center")
			check(kart.speed<20,"Cone contact must preserve braking response")
			check(not kart.resolve_obstacle(cone,dir),"Cone overlap unresolved")
		print("PASS COLLISIONS ",id+1,": three abreast, both widened edges, oriented GLB footprints and visible obstacles")
	game.queue_free()
	await process_frame
	print("COLLISION FAILURES: ",errors)
	quit(0 if errors==0 else 1)
