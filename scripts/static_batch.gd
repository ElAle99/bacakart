class_name StaticBatch
extends RefCounted

static func build(root: Node3D, exclusions: Array[Node3D], chunk_size: float = 0) -> void:
	var groups: Dictionary={}
	collect(root,root,exclusions,groups,chunk_size)
	for key in groups:
		var group: Array=groups[key]
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var anchor := Vector3.ZERO
		if chunk_size>0:
			var first: MeshInstance3D=group[0]
			var p: Vector3=root.to_local(first.global_transform*first.mesh.get_aabb().get_center())
			anchor=Vector3((floor(p.x/chunk_size)+0.5)*chunk_size,0,(floor(p.z/chunk_size)+0.5)*chunk_size)
		for instance: MeshInstance3D in group:
			st.append_from(instance.mesh,0,Transform3D(Basis.IDENTITY,-anchor)*root.global_transform.affine_inverse()*instance.global_transform)
		var batch := MeshInstance3D.new()
		batch.mesh=st.commit()
		batch.material_override=group[0].material_override
		batch.name="StaticSceneryBatch"
		batch.position=anchor
		if chunk_size>0:
			var landmark := false
			for instance: MeshInstance3D in group:
				if instance.mesh.get_aabb().size.length()>60 or instance.global_position.y>35:
					landmark=true
			if not landmark:
				batch.visibility_range_end=300
				batch.visibility_range_end_margin=30
		root.add_child(batch)
		for instance: MeshInstance3D in group:
			instance.queue_free()

static func collect(node: Node, root: Node3D, exclusions: Array[Node3D], groups: Dictionary, chunk_size: float) -> void:
	if node in exclusions:
		return
	if node is MeshInstance3D and node.mesh and node.material_override:
		var key: String=str(node.material_override.get_instance_id())
		if chunk_size>0:
			var p: Vector3=root.to_local(node.global_transform*node.mesh.get_aabb().get_center())
			key+=":"+str(floori(p.x/chunk_size))+":"+str(floori(p.z/chunk_size))
		if not groups.has(key):
			groups[key]=[]
		groups[key].append(node)
	for child in node.get_children():
		collect(child,root,exclusions,groups,chunk_size)
