extends SceneTree

func _initialize() -> void:
	for id in [1,2]:
		var original := CourseCatalog.anchors(id)
		var variants: Array[PackedVector3Array]=[original]
		var tails := [PackedVector3Array([Vector3(45,0,65),Vector3(-15,0,35),Vector3(0,0,0)]),PackedVector3Array([Vector3(45,0,70),Vector3(-25,0,40),Vector3(-20,0,0)]),PackedVector3Array([Vector3(40,0,65),Vector3(-35,0,35),Vector3(-25,0,-5)])]
		for tail in tails:
			var anchors := original.duplicate()
			anchors[0]=Vector3(50,0,0)
			anchors.append_array(tail)
			variants.append(anchors)
		for v in variants.size():
			var track := LagoonTrack.new()
			track.course_id=id
			track.build_path(variants[v])
			var minimum := INF
			var at := 0
			for i in track.COUNT:
				var angle := track.direction_at(posmod(i-1,track.COUNT)).angle_to(track.direction_at((i+1)%track.COUNT))
				var radius := 2*track.spacing/maxf(angle,0.0001)
				if radius<minimum:
					minimum=radius
					at=i
			print("VARIANT course=",id," variant=",v," length=",track.length_m," min_radius=",minimum," at=",track.points[at])
			track.free()
	quit()
