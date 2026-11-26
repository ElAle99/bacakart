class_name Scenery
extends RefCounted

static func ground(parent: Node3D, radius: float, ratio: float, top: float, color: Color) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var fractions := [0.0,0.65,0.95,1.02]
	for ring in 3:
		for i in 96:
			for pair in [Vector2i(ring,i),Vector2i(ring,i+1),Vector2i(ring+1,i),Vector2i(ring+1,i),Vector2i(ring,i+1),Vector2i(ring+1,i+1)]:
				var a: float=TAU*pair.y/96
				var r: float=(radius+sin(a*3)*radius*0.025+cos(a*7)*radius*0.015)*fractions[pair.x]
				var y := top
				if pair.x==3:
					y-=0.65
				st.add_vertex(Vector3(sin(a)*r,y,cos(a)*r*ratio))
	st.generate_normals()
	var n := MeshInstance3D.new()
	n.mesh=st.commit()
	n.material_override=KartArt.material(color)
	n.material_override.cull_mode=BaseMaterial3D.CULL_DISABLED
	parent.add_child(n)
	return n

static func decorate(track: LagoonTrack) -> void:
	var detail := Node3D.new()
	detail.name="BacalarScenery"
	track.add_child(detail)
	for i in 100:
		var t := i*TAU/100
		var p := track.point(t)
		var side := track.tangent(t).cross(Vector3.UP)
		Sculpt.shrub(detail,p+side*(8.2+(i%4)*0.9),0.8+(i%3)*0.2)
		if i%4==0:
			var inner := p-side*9
			KartArt.cylinder(detail,inner+Vector3.UP*0.25,0.7,0.5,Color("b9ae89"))
			Sculpt.shrub(detail,inner+Vector3.UP*0.5,1.25)
		if i%5==0:
			lamp(detail,p+side*7.4)
		if i%2==0:
			var a := p+side*7.3
			var nt := t+TAU/100
			var b := track.point(nt)+track.tangent(nt).cross(Vector3.UP)*7.3
			for q in [a,b]:
				Sculpt.tube(detail,q,q+Vector3.UP*0.95,0.09,Color("e6d4ac"))
			Sculpt.tube(detail,a+Vector3.UP*0.75,b+Vector3.UP*0.75,0.055,Color("ba966c"))
	for i in 12:
		var t := 0.4+i*TAU/12
		var side := track.tangent(t).cross(Vector3.UP)
		var p := track.point(t)-side*8
		var sign_node := Node3D.new()
		detail.add_child(sign_node)
		sign_node.position=p
		sign_node.rotation.y=atan2(-track.tangent(t).x,-track.tangent(t).z)
		Sculpt.tube(sign_node,Vector3.ZERO,Vector3.UP*2.8,0.08,Color("d8d9c7"))
		KartArt.box(sign_node,Vector3(0,2.6,0),Vector3(1.6,0.8,0.12),Color("087d88"))
		KartArt.label(sign_node,"› › ›",Vector3(0,2.65,-0.08),60).rotation.y=PI
	for i in 36:
		var a := i*2.399
		var radius := 10.0+sqrt(float(i)/36)*27
		var p := Vector3(sin(a)*radius,0,cos(a)*radius*0.62)
		if i%4==0:
			tree(detail,p,3.0+i%3)
		else:
			Sculpt.shrub(detail,p,1.5)
	# Limestone waterfront plaza and small San Joaquin inspired church.
	church(detail,Vector3(17,0,-20))
	# Extruded tourist lettering and hand-built kayaks on the waterfront.
	var letters := "BACALAR"
	var sign_pos := track.point(1.15)-track.tangent(1.15).cross(Vector3.UP)*11
	var sign_root := Node3D.new()
	detail.add_child(sign_root)
	sign_root.position=sign_pos
	sign_root.rotation.y=atan2(track.tangent(1.15).x,track.tangent(1.15).z)
	KartArt.box(sign_root,Vector3(0,0.18,0),Vector3(10.2,0.35,1),Color("e8d3ac"))
	for i in letters.length():
		var text := TextMesh.new()
		text.text=letters[i]
		text.font_size=64
		text.pixel_size=0.025
		text.depth=0.16
		KartArt.mesh(sign_root,text,Vector3((i-3)*1.35,0.5,0),[Color("f3985a"),Color("1cbfba"),Color("a17be3"),Color("f2c956")][i%4])
	for i in 5:
		var p := Vector3(96+i*2,-0.25,-8+i*4)
		var kayak := Sculpt.hull(detail,[Vector4(-2,0.01,0.01,0),Vector4(-1.3,0.36,0.12,0),Vector4(0,0.43,0.13,0),Vector4(1.3,0.32,0.1,0),Vector4(2,0.01,0.01,0)],Color("f4c352") if i%2 else Color("ed7c58"))
		kayak.position=p
		kayak.rotation.y=0.4
		Sculpt.tube(detail,p+Vector3(-0.9,0.2,-0.5),p+Vector3(0.9,0.2,0.5),0.035,Color("53473a"))
	for i in 5:
		var p := Vector3(91+i*6,0,-35+i*14)
		for plank in 25:
			KartArt.box(detail,p+Vector3((plank-12)*0.95,0.27,0),Vector3(0.9,0.12,3.3),Color("ad7950") if plank%2 else Color("c18b58"))
		for x in [-10,-3,4,11]:
			for z in [-1.8,1.8]:
				Sculpt.tube(detail,p+Vector3(x,-1,z),p+Vector3(x,1.2,z),0.11,Color("8f674a"))
		var hut := p+Vector3(7,0.4,0)
		for x in [-1.8,1.8]:
			for z in [-1.8,1.8]:
				Sculpt.tube(detail,hut+Vector3(x,0,z),hut+Vector3(x,3,z),0.1,Color("835c3c"))
		var roof := KartArt.cylinder(detail,hut+Vector3.UP*3.7,3.2,1.8,Color("c19a5b"),0.05)
		roof.rotation.y=PI/8
	for i in 9:
		var t := 0.65+i*0.21
		var p := track.point(t)+track.tangent(t).cross(Vector3.UP)*18
		umbrella(detail,p,[Color("ff8768"),Color("40b8c4"),Color("f3c858")][i%3])
		for x in [-1.5,1.5]:
			var seat := KartArt.box(detail,p+Vector3(x,0.35,1),Vector3(0.65,0.12,1.7),Color("fff0d1"))
			seat.rotation.x=-0.16
		for k in 4:
			var stone := KartArt.ball(detail,p+Vector3(3.5+k*0.6,0,0.2*sin(k)),Vector3(0.7,0.5,0.6),Color("c4bb9e"))
			stone.rotation.y=k
	for i in 10:
		var t := 0.3+i*0.56
		var p := track.point(t)-track.tangent(t).cross(Vector3.UP)*9
		var flag := Node3D.new()
		detail.add_child(flag)
		flag.position=p
		Sculpt.tube(flag,Vector3.ZERO,Vector3.UP*4.6,0.07,Color("e7d7ba"))
		KartArt.box(flag,Vector3(0.45,3.5,0),Vector3(0.8,1.8,0.04),Color("f49c55") if i%2 else Color("16b9b5"))
	for z in [-8.2,8.2]:
		var p := Vector3(0,0,46+z)
		KartArt.cylinder(detail,p+Vector3.UP*0.35,0.8,0.7,Color("ddd2b2"))
		Sculpt.tube(detail,p,p+Vector3.UP*7.8,0.16,Color("095c70"))
		KartArt.ball(detail,p+Vector3.UP*7.9,Vector3.ONE*0.5,Color("f9c364"))
	for i in 15:
		var z := 38.7+i*1.05
		var pennant := KartArt.cylinder(detail,Vector3(0,7.4-0.4*sin(float(i)/14*PI),z),0.3,0.6,Color("ff9b58") if i%2 else Color("26c5bd"),0)
		pennant.rotation.x=PI

static func lamp(parent: Node3D,p: Vector3) -> void:
	Sculpt.tube(parent,p,p+Vector3.UP*3.7,0.08,Color("134c59"))
	KartArt.cylinder(parent,p+Vector3.UP*0.2,0.22,0.4,Color("134c59"))
	KartArt.box(parent,p+Vector3.UP*3.7,Vector3(0.4,0.6,0.4),Color("fcdf99")).material_override=KartArt.material(Color("ffe0a5"),0.4)
	KartArt.cylinder(parent,p+Vector3.UP*4.1,0.36,0.3,Color("134c59"),0)

static func tree(parent: Node3D,p: Vector3,h: float) -> void:
	Sculpt.tube(parent,p,p+Vector3.UP*h,0.22,Color("8f6948"),0.1)
	for i in 5:
		var a := i*TAU/5
		KartArt.ball(parent,p+Vector3(sin(a),h-0.2,cos(a)),Vector3(2.8,2.5,2.8),Color("478d46") if i%2 else Color("62a647"))

static func umbrella(parent: Node3D,p: Vector3,color: Color) -> void:
	Sculpt.tube(parent,p,p+Vector3.UP*2.9,0.045,Color("e0c6a0"))
	var canopy := KartArt.cylinder(parent,p+Vector3.UP*2.7,1.9,0.65,color,0.08)
	canopy.material_override=Sculpt.paint(color,0,0.7)
	for i in 8:
		var a := i*TAU/8
		Sculpt.tube(parent,p+Vector3.UP*3.03,p+Vector3(sin(a)*1.85,2.38,cos(a)*1.85),0.018,Color("f4e5bc"))

static func church(parent: Node3D,p: Vector3) -> void:
	var n := Node3D.new()
	parent.add_child(n)
	n.position=p
	n.rotation.y=0.25
	KartArt.box(n,Vector3(0,2.8,0),Vector3(6,5.6,9),Color("f2d8aa"))
	Sculpt.roof(n,Vector3(0,5.8,0),7,10)
	KartArt.box(n,Vector3(-3.9,4,2.8),Vector3(2.4,8,2.4),Color("f1ddb4"))
	for y in [5.8,7.4]:
		KartArt.box(n,Vector3(-3.9,y,2.8),Vector3(2.8,0.18,2.8),Color("f9eed0"))
	KartArt.box(n,Vector3(-3.9,6.6,4.04),Vector3(1,1.1,0.05),Color("624c3e"))
	KartArt.cylinder(n,Vector3(-3.9,8.6,2.8),1.6,1.8,Color("d5a16d"),0)
	KartArt.box(n,Vector3(0,1.2,4.54),Vector3(1.4,2.4,0.1),Color("885e42"))
	KartArt.ball(n,Vector3(0,2.4,4.55),Vector3(1.4,1.4,0.12),Color("885e42"))
	for x in [-2.1,2.1]:
		KartArt.box(n,Vector3(x,2,4.56),Vector3(0.6,2.4,0.2),Color("f8e8c7"))
	Sculpt.tube(n,Vector3(0,6,4.7),Vector3(0,7.4,4.7),0.07,Color("aa7650"))
	Sculpt.tube(n,Vector3(-0.4,6.95,4.7),Vector3(0.4,6.95,4.7),0.07,Color("aa7650"))
