extends SceneTree

func _initialize() -> void:
	call_deferred("inspect")

func bounds_of(node: Node3D, root_node: Node3D) -> AABB:
	var result := AABB()
	var first := true
	for child in node.find_children("*","MeshInstance3D",true,false):
		var mesh := child as MeshInstance3D
		var box: AABB=(root_node.global_transform.affine_inverse()*mesh.global_transform)*mesh.get_aabb()
		result=box if first else result.merge(box)
		first=false
	return result

func inspect() -> void:
	var lines: Array[String]=[]
	for file in DirAccess.get_files_at("res://assets/veiculos/models"):
		if not file.ends_with(".glb"):
			continue
		var model := load("res://assets/veiculos/models/"+file).instantiate() as Node3D
		root.add_child(model)
		await process_frame
		lines.append("\nMODEL "+file+" bounds="+str(bounds_of(model,model)))
		for child in model.find_children("*","Node3D",true,false):
			if child is MeshInstance3D:
				continue
			lines.append("GROUP "+str(model.get_path_to(child))+" origin="+str(model.to_local(child.global_position))+" bounds="+str(bounds_of(child,model)))
		for child in model.find_children("*","MeshInstance3D",true,false):
			var mesh := child as MeshInstance3D
			if "seat" in str(mesh.name).to_lower() or "exhaust" in str(mesh.name).to_lower() or "rubber" in str(mesh.name).to_lower():
				var box: AABB=(model.global_transform.affine_inverse()*mesh.global_transform)*mesh.get_aabb()
				lines.append("MESH "+str(model.get_path_to(mesh))+" bounds="+str(box))
		model.queue_free()
		await process_frame
	for id in 3:
		var track := LagoonTrack.new()
		track.course_id=id
		track.build_path()
		var minimum := INF
		var at := 0
		for i in track.COUNT:
			var angle := track.direction_at(posmod(i-1,track.COUNT)).angle_to(track.direction_at((i+1)%track.COUNT))
			var radius := 2*track.spacing/maxf(angle,0.0001)
			if radius<minimum:
				minimum=radius
				at=i
		lines.append("COURSE %d length %.3f minimum radius %.3f at index %d position %s" % [id,track.length_m,minimum,at,str(track.points[at])])
		track.free()
	var out := FileAccess.open("res://tools/glb_inspection.txt",FileAccess.WRITE)
	out.store_string("\n".join(lines))
	for line in lines:
		print(line)
	quit()
