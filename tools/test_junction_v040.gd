extends SceneTree

func _initialize() -> void:
	call_deferred("verify")

func verify() -> void:
	var track := load(CourseCatalog.SCENES[1]).instantiate() as LagoonTrack
	root.add_child(track)
	await process_frame
	var overlaps := 0
	var missing := 0
	var overlap_area := 0.0
	for i in range(0,track.alternate_triangles.size(),3):
		var triangle := PackedVector2Array()
		for k in 3:
			var v := track.alternate_triangles[i+k]
			triangle.append(Vector2(v.x,v.z))
		for j in track.COUNT:
			var quad := track.main_quad(j)
			if not track.polygon_bounds(triangle).intersects(track.polygon_bounds(quad),true):
				continue
			for intersection in Geometry2D.intersect_polygons(triangle,quad):
				var area := 0.0
				for k in intersection.size():
					area+=intersection[k].cross(intersection[(k+1)%intersection.size()])
				area=absf(area)*0.5
				if area>0.001:
					overlaps+=1
					overlap_area+=area
	for i in track.alternate.size():
		var before := maxi(0,i-1)
		var after := mini(track.alternate.size()-1,i+1)
		var side := (track.alternate[after]-track.alternate[before]).normalized().cross(Vector3.UP)
		for offset in [-5.7,0,5.7]:
			var at: Vector3=track.alternate[i]+side*offset
			var p := Vector2(at.x,at.z)
			var covered := false
			for j in track.COUNT:
				if Geometry2D.is_point_in_polygon(p,track.main_quad(j)):
					covered=true
					break
			if not covered:
				for j in range(0,track.alternate_triangles.size(),3):
					var triangle := PackedVector2Array()
					for k in 3:
						var v := track.alternate_triangles[j+k]
						triangle.append(Vector2(v.x,v.z))
					if Geometry2D.is_point_in_polygon(p,triangle):
						covered=true
						break
			if not covered:
				missing+=1
	var message := "MARKET JUNCTION: %d emitted triangles; %d geometric overlaps >0.001 m2; %.6f m2 overlap area; %d missing surface samples across 12 m alternative" % [track.alternate_triangles.size()/3,overlaps,overlap_area,missing]
	print(message)
	var output := FileAccess.open("res://tools/v040_junction_tests.txt",FileAccess.WRITE)
	output.store_string(message+"\n")
	track.queue_free()
	await process_frame
	quit(0 if overlaps==0 and missing==0 else 1)
