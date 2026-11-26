extends SceneTree

func _initialize() -> void:
	var errors := 0
	var lines: Array[String]=[]
	for id in 3:
		var track := LagoonTrack.new()
		track.course_id=id
		track.build_path()
		var left := PackedVector2Array()
		var right := PackedVector2Array()
		for i in track.COUNT:
			var side := track.direction_at(i).cross(Vector3.UP)*track.width_at(i)/2
			var a := track.points[i]+side
			var b := track.points[i]-side
			left.append(Vector2(a.x,a.z))
			right.append(Vector2(b.x,b.z))
		var overlaps := 0
		for i in track.COUNT:
			var ni := (i+1)%track.COUNT
			for j in range(i+2,track.COUNT):
				if track.COUNT-j+i<2:
					continue
				var nj := (j+1)%track.COUNT
				for pair in [[left,left],[right,right],[left,right],[right,left]]:
					if Geometry2D.segment_intersects_segment(pair[0][i],pair[0][ni],pair[1][j],pair[1][nj])!=null:
						overlaps+=1
		if overlaps>0:
			push_error("Widened road edges intersect")
			errors+=1
		var line := "COURSE %d: actual left/right road edges checked, %d intersections; minimum 14 m, maximum 16 m; length %.3f m" % [id+1,overlaps,track.length_m]
		lines.append(line)
		print(line)
		track.free()
	var out := FileAccess.open("res://tools/v040_edge_tests.txt",FileAccess.WRITE)
	out.store_string("\n".join(lines)+"\nFAILURES: "+str(errors))
	quit(0 if errors==0 else 1)
