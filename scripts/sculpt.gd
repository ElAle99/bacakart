class_name Sculpt
extends RefCounted
static var paints: Dictionary = {}

# Original mesh modelling tools. Rings are swept into smooth continuous hulls;
# ribbons form curved palm fronds instead of intersecting primitive leaves.
static func paint(color: Color, metal: float = 0.2, rough: float = 0.25) -> StandardMaterial3D:
	var key := str(color)+":"+str(metal)+":"+str(rough)
	if paints.has(key):
		return paints[key]
	var m := KartArt.material(color).duplicate() as StandardMaterial3D
	m.metallic=metal
	m.roughness=rough
	m.clearcoat_enabled=true
	m.clearcoat=0.65
	m.clearcoat_roughness=0.16
	paints[key]=m
	return m

static func hull(parent: Node3D, rings: Array, color: Color) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var count := 20
	for r in range(rings.size()-1):
		for s in count:
			var vertices: Array[Vector3]=[]
			for pair in [Vector2i(r,s),Vector2i(r+1,s),Vector2i(r,s+1),Vector2i(r,s+1),Vector2i(r+1,s),Vector2i(r+1,s+1)]:
				var ring: Vector4=rings[pair.x]
				var a: float = TAU*pair.y/count
				vertices.append(Vector3(cos(a)*ring.y,ring.w+sin(a)*ring.z,ring.x))
			for v in vertices:
				st.add_vertex(v)
	st.generate_normals()
	var n := MeshInstance3D.new()
	n.mesh=st.commit()
	n.material_override=paint(color)
	# Swept surfaces are closed with small end rings; double-sided for robustness.
	n.material_override.cull_mode=BaseMaterial3D.CULL_DISABLED
	parent.add_child(n)
	return n

static func tube(parent: Node3D, a: Vector3, b: Vector3, radius: float, color: Color, top: float = -1) -> MeshInstance3D:
	var n := KartArt.cylinder(parent,(a+b)*0.5,radius,a.distance_to(b),color,top)
	if absf((b-a).normalized().dot(Vector3.UP))<0.999:
		n.quaternion=Quaternion(Vector3.UP,(b-a).normalized())
	return n

static func torus(parent: Node3D, pos: Vector3, inner: float, outer: float, color: Color) -> MeshInstance3D:
	var shape := TorusMesh.new()
	shape.inner_radius=inner
	shape.outer_radius=outer
	shape.rings=16
	shape.ring_segments=12
	return KartArt.mesh(parent,shape,pos,color)

static func frond(parent: Node3D, origin: Vector3, angle: float, length: float, color: Color) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var dir := Vector3(sin(angle),0,cos(angle))
	var side := dir.cross(Vector3.UP)
	for i in 9:
		for k in [Vector2i(i,0),Vector2i(i+1,0),Vector2i(i,1),Vector2i(i+1,0),Vector2i(i+1,1),Vector2i(i,1)]:
			var t := float(k.x)/9
			var width := sin(PI*t)*0.56*(1.0 if k.x%2==0 else 0.76)
			var p := origin+dir*length*t+Vector3.UP*(sin(t*PI)*0.8-t*t*1.2)
			p+=side*width*(-1 if k.y==0 else 1)
			st.add_vertex(p)
	st.generate_normals()
	var leaf := MeshInstance3D.new()
	leaf.mesh=st.commit()
	leaf.material_override=KartArt.material(color)
	leaf.material_override.cull_mode=BaseMaterial3D.CULL_DISABLED
	parent.add_child(leaf)

static func palm(parent: Node3D, p: Vector3, h: float) -> void:
	var bend := Vector3(0.8,0,-0.35)
	for i in 7:
		var a := p+Vector3.UP*h*i/7+bend*pow(float(i)/7,2)
		var b := p+Vector3.UP*h*(i+1)/7+bend*pow(float(i+1)/7,2)
		tube(parent,a,b,0.22-i*0.016,Color("997055") if i%2 else Color("ba9065"),0.2-i*0.016)
	var crown := p+Vector3.UP*h+bend
	for i in 9:
		frond(parent,crown,i*TAU/9,3.4+(i%3)*0.3,Color("258751") if i%2 else Color("63b94c"))
	for i in 3:
		KartArt.ball(parent,crown+Vector3(sin(i*2)*0.3,-0.2,cos(i*2)*0.3),Vector3.ONE*0.38,Color("795333"))

static func shrub(parent: Node3D, p: Vector3, size: float = 1) -> void:
	for i in 5:
		var a := i*TAU/5
		var leaf := KartArt.ball(parent,p+Vector3(sin(a)*0.35,0.35,cos(a)*0.35)*size,Vector3(0.35,1.1,0.5)*size,Color("338b50") if i%2 else Color("70b94e"))
		leaf.rotation=Vector3(cos(a)*0.6,0,-sin(a)*0.6)
	for i in 3:
		KartArt.ball(parent,p+Vector3(sin(i*2)*0.4,0.65,cos(i*2)*0.4)*size,Vector3.ONE*0.2*size,Color("ff7596"))

static func roof(parent: Node3D, pos: Vector3, width: float, depth: float) -> void:
	for side in [-1,1]:
		var tile := KartArt.box(parent,pos+Vector3(side*width/4,0,0),Vector3(width*0.57,0.18,depth),Color("b95b3f"))
		tile.rotation.z=side*-0.37
		for row in 7:
			var z := (float(row)/6-0.5)*depth
			tube(parent,pos+Vector3(0,width*0.1,z),pos+Vector3(side*width*0.51,-width*0.09,z),0.065,Color("de8555"))

static func kart(parent: Node3D, tint: Color) -> Dictionary:
	var chrome := Color("c0d4d8")
	var dark := Color("142b3c")
	var body := Node3D.new()
	parent.add_child(body)
	hull(body,[Vector4(-1.42,0.02,0.02,0.48),Vector4(-1.15,0.5,0.22,0.5),Vector4(-0.6,0.75,0.29,0.58),Vector4(0.3,0.71,0.2,0.5),Vector4(1.0,0.72,0.25,0.5),Vector4(1.22,0.05,0.03,0.5)],tint)
	# Sculpted nose, side pods, cockpit, rear aerodynamic surfaces.
	hull(body,[Vector4(-1.42,0.02,0.02,0.51),Vector4(-1.02,0.32,0.08,0.74),Vector4(-0.42,0.31,0.07,0.86),Vector4(-0.15,0.02,0.02,0.74)],tint.lightened(0.18))
	for side in [-1,1]:
		var pod := hull(body,[Vector4(-0.4,0.02,0.02,0.45),Vector4(-0.2,0.22,0.22,0.48),Vector4(0.68,0.24,0.25,0.49),Vector4(0.94,0.02,0.02,0.5)],tint)
		pod.position.x=side*0.67
		tube(body,Vector3(side*0.5,0.38,-1.18),Vector3(side*0.9,0.38,-1),0.09,chrome)
		var lamp := KartArt.ball(body,Vector3(side*0.45,0.64,-1.12),Vector3(0.28,0.24,0.14),Color("c4ffff"))
		lamp.material_override=KartArt.material(Color("84f5ff"),1.8)
		for z in [0.9,1.13]:
			tube(body,Vector3(side*0.4,0.48,z),Vector3(side*0.4,0.5,z+0.2),0.14,dark)
		tube(body,Vector3(side*0.66,0.5,0.83),Vector3(side*0.66,1.04,1.05),0.055,chrome)
	var wing := KartArt.box(body,Vector3(0,1.1,1.12),Vector3(1.95,0.12,0.4),tint)
	wing.material_override=paint(tint)
	for x in [-0.94,0.94]:
		KartArt.box(body,Vector3(x,1.16,1.1),Vector3(0.09,0.3,0.5),dark)
	KartArt.ball(body,Vector3(0,0.76,0.27),Vector3(0.7,0.75,0.66),dark)
	var wheels: Array[Node3D]=[]
	var steering: Array[Node3D]=[]
	for x in [-0.94,0.94]:
		for z in [-0.85,0.82]:
			var pivot := Node3D.new()
			body.add_child(pivot)
			pivot.position=Vector3(x,0.43,z)
			if z<0:
				steering.append(pivot)
			var spin := Node3D.new()
			pivot.add_child(spin)
			wheels.append(spin)
			var tire := torus(spin,Vector3.ZERO,0.27,0.48,Color("17212d"))
			tire.rotation.z=PI/2
			tire.scale.y=1.18
			for side in [-1,1]:
				var rim := KartArt.cylinder(spin,Vector3(side*0.2,0,0),0.28,0.04,dark)
				rim.rotation.z=PI/2
				var lip := torus(spin,Vector3(side*0.23,0,0),0.23,0.28,tint.lightened(0.3))
				lip.rotation.z=PI/2
				lip.material_override=paint(tint,0.6)
				for k in 5:
					var spoke := KartArt.box(spin,Vector3(side*0.24,0,0),Vector3(0.045,0.43,0.065),chrome)
					spoke.rotation.x=k*PI/5
			for k in 16:
				var a := k*TAU/16
				var tread := KartArt.box(spin,Vector3(0,sin(a)*0.455,cos(a)*0.455),Vector3(0.33,0.025,0.06),Color("273442"))
				tread.rotation.x=-a
			StaticBatch.build(spin,[])
	return {"body":body,"wheels":wheels,"steering":steering}
