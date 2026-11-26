class_name VehicleVisual
extends Node3D

const FILES := {
	"KAI":"01_KAI_Aventurero_Naranja.glb",
	"LILA":"02_LILA_Nebulosa_Violeta.glb",
	"TUKO":"03_TUKO_Turquesa_Tropical.glb",
	"BUBI":"04_BUBI_Inventor_Amarillo.glb",
	"NEREA":"05_NEREA_Ola_Celeste.glb",
	"ROKO":"06_ROKO_Rojo_Guerrero.glb"
}
var imported: Node3D
var spins: Array[Node3D] = []
var steering: Array[Node3D] = []
var wheel_data: Array[Dictionary] = []
var source_bounds := AABB()
var seat_bounds := AABB()
var source_path := ""
var seat_offset := Vector3(0,0.02,0.15)
var exhaust_position := Vector3(-0.42,1,1.5)

func configure(pilot: String, scene_override: Node3D = null) -> void:
	source_path="res://assets/veiculos/models/"+str(FILES[pilot])
	imported=load(source_path).instantiate() as Node3D if scene_override==null else scene_override
	imported.name="ImportedGLB"
	add_child(imported)
	source_bounds=mesh_bounds(imported,imported)
	var candidates: Array[Node3D]=[]
	for node in imported.find_children("*","Node3D",true,false):
		if node is MeshInstance3D:
			continue
		var group := node as Node3D
		var box := mesh_bounds(group,imported)
		var center := box.get_center()
		var pivot := imported.to_local(group.global_position)
		# Detect complete wheel subtrees by geometry, axle aspect, position and pivot.
		# Names are retained for reports, but are not the binding mechanism.
		if box.size.x>0.2 and box.size.x<0.85 and box.size.y>0.7 and box.size.y<1.3 and absf(box.size.y-box.size.z)<0.12 and absf(center.x)>0.6 and absf(center.z)>0.6 and center.distance_to(pivot)<0.06:
			candidates.append(group)
	var groups: Array[Node3D]=[]
	for node in candidates:
		var deepest := true
		for other in candidates:
			if node!=other and node.is_ancestor_of(other):
				deepest=false
		if deepest:
			groups.append(node)
	groups.sort_custom(func(a: Node3D,b: Node3D):
		var pa := imported.to_local(a.global_position)
		var pb := imported.to_local(b.global_position)
		return pa.z<pb.z if absf(pa.z-pb.z)>0.1 else pa.x<pb.x)
	assert(groups.size()==4,"GLB must expose four geometrically validated wheel pivots")
	var low := INF
	for spin in groups:
		var box := mesh_bounds(spin,imported)
		low=minf(low,box.position.y)
		var pivot := imported.to_local(spin.global_position)
		var front := pivot.z<source_bounds.get_center().z
		var mount := spin.get_parent() as Node3D
		var existing_mount := front and mesh_bounds(mount,imported).size.distance_to(box.size)<0.03 and mount.global_position.distance_to(spin.global_position)<0.03
		if not existing_mount:
			mount=Node3D.new()
			mount.name="WheelSuspension"
			spin.get_parent().add_child(mount)
			mount.global_transform=spin.global_transform
			spin.reparent(mount,true)
		var radius := 0.0
		var half_width := 0.0
		for mesh_node in spin.find_children("*","MeshInstance3D",true,false):
			var mesh := mesh_node as MeshInstance3D
			var transform_to_spin := spin.global_transform.affine_inverse()*mesh.global_transform
			for surface in mesh.mesh.get_surface_count():
				var vertices: PackedVector3Array=mesh.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]
				for v in vertices:
					var p := transform_to_spin*v
					radius=maxf(radius,Vector2(p.y,p.z).length())
					half_width=maxf(half_width,absf(p.x))
		spins.append(spin)
		if front:
			steering.append(mount)
		wheel_data.append({"spin":spin,"mount":mount,"rest":mount.position,"radius":radius,"half_width":half_width,"front":front,"source_pivot":pivot})
	# Root physics still sits 0.12 m above centerline; settle the imported tyres
	# 0.025 m above the actual road mesh, without enlarging the original GLB.
	imported.position.y=0.03+0.025-0.12-low
	for mesh_node in imported.find_children("*","MeshInstance3D",true,false):
		var mesh := mesh_node as MeshInstance3D
		if "seat" in str(mesh.name).to_lower():
			seat_bounds=(imported.global_transform.affine_inverse()*mesh.global_transform)*mesh.get_aabb()
		if "exhaust" in str(mesh.name).to_lower():
			var box: AABB=(global_transform.affine_inverse()*mesh.global_transform)*mesh.get_aabb()
			exhaust_position=Vector3(box.get_center().x,box.get_center().y,box.end.z+0.1)

static func mesh_bounds(node: Node3D, relative_to: Node3D) -> AABB:
	var result := AABB()
	var first := true
	for child in node.find_children("*","MeshInstance3D",true,false):
		var mesh := child as MeshInstance3D
		if not mesh.mesh:
			continue
		var box: AABB=(relative_to.global_transform.affine_inverse()*mesh.global_transform)*mesh.get_aabb()
		result=box if first else result.merge(box)
		first=false
	return result

func settle_wheels(track: LagoonTrack, index: int, airborne: bool) -> void:
	for data in wheel_data:
		var mount: Node3D=data.mount
		mount.position=data.rest
		if airborne:
			continue
		var at := mount.global_position
		var axle: Vector3=data.spin.global_basis.x.normalized()
		var projected_radius: float=data.radius*sqrt(maxf(0,1-axle.y*axle.y))+data.half_width*absf(axle.y)
		var road := track.road_sample(at,index)
		at.y=road.height+0.03+projected_radius+0.025
		mount.global_position=at
