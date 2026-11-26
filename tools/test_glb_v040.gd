extends SceneTree

var failures: Array[String]=[]
var lines: Array[String]=[]

func _initialize() -> void:
	call_deferred("run_checks")

func check(ok: bool,message: String) -> void:
	if not ok:
		failures.append(message)
		push_error(message)

func run_checks() -> void:
	for action in ["accelerate","brake","left","right","drift"]:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
	var track := load(CourseCatalog.SCENES[2]).instantiate() as LagoonTrack
	root.add_child(track)
	await process_frame
	for pilot in ["KAI","LILA","TUKO","BUBI","NEREA","ROKO"]:
		var kart := MagicKart.new()
		kart.pilot=pilot
		kart.track=track
		root.add_child(kart)
		await process_frame
		var model := kart.vehicle_visual
		check(model.spins.size()==4 and model.steering.size()==2,"Four wheel groups and two steering mounts required")
		check(model.imported.scale.is_equal_approx(Vector3.ONE),"GLB must retain metre scale 1.0")
		check(absf(model.source_bounds.size.x-2.384)<0.01,"Unexpected GLB width")
		check(model.seat_bounds.size.y>0.5,"Seat geometry inspection failed")
		var surfaces := 0
		for child in model.imported.find_children("*","MeshInstance3D",true,false):
			for surface in child.mesh.get_surface_count():
				check(child.get_active_material(surface)!=null,"Imported material missing")
				surfaces+=1
		var minimum := INF
		var maximum := 0.0
		for fraction in [0.0,0.05,0.061,0.20,0.225,0.275,0.295,0.83]:
			var index := int(fraction*track.COUNT)
			var direction := track.direction_at(index)
			kart.position=track.points[index]+Vector3.UP*0.12
			kart.heading=atan2(-direction.x,-direction.z)
			kart.rotation.y=kart.heading
			kart.body.rotation.x=atan((track.points[(index+1)%track.COUNT].y-track.points[index].y)/track.spacing)
			kart.body.rotation.z=0.03
			for steering in model.steering:
				steering.rotation.y=0.35
			for wheel in model.spins:
				wheel.rotation.x=fraction*80
			model.settle_wheels(track,index,false)
			for wheel in model.spins:
				var clearance := INF
				for child in wheel.find_children("*","MeshInstance3D",true,false):
					for surface in child.mesh.get_surface_count():
						var vertices: PackedVector3Array=child.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]
						for v in vertices:
							var p: Vector3=child.global_transform*v
							var road := track.road_sample(p,index)
							clearance=minf(clearance,p.y-float(road.height)-0.03)
				minimum=minf(minimum,clearance)
				maximum=maxf(maximum,clearance)
		check(minimum>=-0.005,"Tyre intersects road on slope or under steering")
		check(maximum<0.12,"Tyre floats too high above road")
		var before := model.spins[0].rotation.x
		for mount in model.steering:
			mount.rotation.y=0
		kart.position=track.points[0]+Vector3.UP*0.12
		kart.last_index=0
		kart.speed=20
		kart.player=true
		Input.action_press("accelerate")
		Input.action_press("left",0.4)
		kart.drive(0.016,true)
		Input.action_release("accelerate")
		Input.action_release("left")
		check(not is_equal_approx(model.spins[0].rotation.x,before),"Wheel did not spin")
		check(model.steering[0].rotation.y>0,"Front wheel did not steer")
		var renamed := load(model.source_path).instantiate() as Node3D
		for node in renamed.find_children("*","Node3D",true,false):
			if not node is MeshInstance3D:
				node.name="Group_"+str(node.get_instance_id())
		var rebound := VehicleVisual.new()
		root.add_child(rebound)
		rebound.configure(pilot,renamed)
		check(rebound.spins.size()==4 and rebound.steering.size()==2,"Binding must survive renamed wheel and steering groups")
		rebound.queue_free()
		var line := "%s: GLB loaded; %d material surfaces; 4 wheels, 2 steering mounts; tyre clearance %.4f–%.4f m" % [pilot,surfaces,minimum,maximum]
		print(line)
		lines.append(line)
		kart.queue_free()
		await process_frame
	print("GLB FAILURES: ",failures.size())
	var file := FileAccess.open("res://tools/v040_glb_tests.txt",FileAccess.WRITE)
	file.store_string("\n".join(lines)+"\nFAILURES: "+str(failures.size())+"\n"+"\n".join(failures))
	track.queue_free()
	await process_frame
	quit(0 if failures.is_empty() else 1)
