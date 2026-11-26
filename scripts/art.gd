class_name KartArt
extends RefCounted

static var materials: Dictionary = {}

static func material(color: Color, glow: float = 0.0) -> StandardMaterial3D:
	var key := str(color)+":"+str(glow)
	if materials.has(key):
		return materials[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.48
	if glow > 0:
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = glow
	materials[key]=m
	return m

static func mesh(parent: Node3D, shape: Mesh, pos: Vector3, color: Color) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = shape
	n.position = pos
	n.material_override = material(color)
	parent.add_child(n)
	return n

static func box(parent: Node3D, pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var s := BoxMesh.new()
	s.size = size
	return mesh(parent, s, pos, color)

static func ball(parent: Node3D, pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var s := SphereMesh.new()
	s.radius = 0.5
	s.height = 1.0
	s.radial_segments=20
	s.rings=10
	var n := mesh(parent, s, pos, color)
	n.scale = size
	return n

static func cylinder(parent: Node3D, pos: Vector3, radius: float, height: float, color: Color, top: float = -1.0) -> MeshInstance3D:
	var s := CylinderMesh.new()
	s.bottom_radius = radius
	s.top_radius = radius if top < 0 else top
	s.height = height
	s.radial_segments = 16
	return mesh(parent, s, pos, color)

static func label(parent: Node3D, words: String, pos: Vector3, size: int = 64) -> Label3D:
	var n := Label3D.new()
	n.text = words
	n.position = pos
	n.font_size = size
	n.outline_size = 10
	n.modulate = Color("fff5ce")
	parent.add_child(n)
	return n
