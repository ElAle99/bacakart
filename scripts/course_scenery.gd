class_name CourseScenery
extends RefCounted

static func backdrop(track: LagoonTrack) -> void:
	var water := KartArt.box(track,Vector3(0,-2.5,0),Vector3(2200,1,2200),Color("1fbec7"))
	var mat := ShaderMaterial.new()
	mat.shader=load("res://shaders/lagoon.gdshader")
	water.material_override=mat
	if track.course_id<2:
		var land := Scenery.ground(track,410,0.9,-0.24,Color("8eae69"))
		land.position=Vector3(40,0,-40)
		var plaza := Scenery.ground(track,350,0.88,-0.17,Color("d6bc8c"))
		plaza.position=Vector3(40,0,-40)
	else:
		shore_ribbon(track)
	for i in 20:
		var a := i*TAU/20
		var cloud := Vector3(sin(a)*700,55+(i%3)*9,cos(a)*700)
		for j in 5:
			KartArt.ball(track,cloud+Vector3((j-2)*9,sin(j*1.7)*5,cos(j)*3),Vector3(26,13+(j%2)*6,18),Color("f4fcff"))

static func roadside(track: LagoonTrack) -> void:
	for i in range(0,track.COUNT,6):
		var dir := track.direction_at(i)
		var side := dir.cross(Vector3.UP)
		var p := track.points[i]
		var half := track.width_at(i)/2
		var f := float(i)/track.COUNT
		if track.course_id==2 and f>0.195 and f<0.30:
			bridge_pier(track,p,dir,track.width_at(i))
			continue
		if i%6==0:
			if track.decoration_clear(p+side*(half+6),3.7):
				Sculpt.palm(track,p+side*(half+6),5.7+(i%3)*0.7)
			if track.course_id!=2:
				if track.decoration_clear(p-side*(half+12),4.4):
					Scenery.tree(track,p-side*(half+12),4.2)
		if i%18==0:
			if track.decoration_clear(p-side*(half+2.2),0.6):
				Scenery.lamp(track,p-side*(half+2.2))
		for sign_side in [-1,1]:
			if not (track.course_id==1 and i<55 and sign_side==1):
				var shrub_pos: Vector3=p+side*(half+3+(i%3)*0.45)*sign_side
				if track.decoration_clear(shrub_pos,1.3):
					Sculpt.shrub(track,shrub_pos,0.9+(i%2)*0.3)
		if i%24==0:
			if not track.decoration_clear(p-side*(half+2.5),1.3):
				continue
			var sign_node := Node3D.new()
			track.add_child(sign_node)
			sign_node.position=p-side*(half+2.5)
			sign_node.rotation.y=atan2(-dir.x,-dir.z)
			Sculpt.tube(sign_node,Vector3.ZERO,Vector3.UP*3,0.06,Color("d9cdac"))
			KartArt.box(sign_node,Vector3(0,2.6,0),Vector3(2,0.9,0.12),Color("0c687b"))
			var text := KartArt.label(sign_node,"› › ›",Vector3(0,2.6,0.09),60)
			text.pixel_size=0.009
		if i%30==0:
			for j in 3:
				var at := p-side*(half+4.5)+dir*(j-1)*1.2
				if track.decoration_clear(at,0.6):
					spectator(track,at,j+i)
		if track.course_id==1 and i%48==18:
			var q := p+side*(half-0.9)
			KartArt.cylinder(track,q+Vector3.UP*0.5,0.43,1,Color("f49a4b"),0.1)
			KartArt.cylinder(track,q+Vector3.UP*0.4,0.33,0.17,Color("fff1d3"),0.29)
			track.obstacles.append({"position":q,"radius":0.5})

static func build_fort(track: LagoonTrack) -> void:
	backdrop(track)
	roadside(track)
	for i in range(6,track.COUNT,16):
		var dir := track.direction_at(i)
		var p := track.roadside_position(i,14,-1)
		if not track.decoration_clear(p,5.4):
			continue
		track.house(p,atan2(-dir.x,-dir.z),[Color("eab580"),Color("e99c91"),Color("a3d5c1"),Color("edd19d")][i%4])
	var fort := Node3D.new()
	fort.name="FuerteSanFelipeLandmark"
	track.add_child(fort)
	fort.position=Vector3(100,0,-100)
	var gardens := Scenery.ground(track,89,0.73,-0.11,Color("8bb76d"))
	gardens.position=fort.position
	KartArt.box(track,Vector3(100,-0.04,-27),Vector3(11,0.08,52),Color("c5ae87"))
	for x in [81,119]:
		for z in [-12,-28,-44]:
			if not track.decoration_clear(Vector3(x,0,z),4.4):
				continue
			Scenery.tree(track,Vector3(x,0,z),5.5)
			bench(track,Vector3(x+2,0,z+2),0)
	KartArt.box(fort,Vector3(0,0.3,0),Vector3(116,0.6,90),Color("bcc394"))
	for x in [-48,48]:
		for z in [-35,35]:
			KartArt.cylinder(fort,Vector3(x,3.4,z),10.5,6.8,Color("c1b899"))
			KartArt.cylinder(fort,Vector3(x,6.9,z),11,0.35,Color("d8cbae"))
			for j in 10:
				var a := j*TAU/10
				KartArt.box(fort,Vector3(x+sin(a)*10,7.4,z+cos(a)*10),Vector3(1.8,1,1.4),Color("c7bea1"))
	for z in [-35,35]:
		KartArt.box(fort,Vector3(0,3,z),Vector3(96,6,3.5),Color("c9bea0"))
		for x in range(-42,43,6):
			KartArt.box(fort,Vector3(x,6.6,z),Vector3(2.5,1.1,3.7),Color("d1c5a8"))
	for x in [-48,48]:
		KartArt.box(fort,Vector3(x,3,0),Vector3(3.5,6,70),Color("bdb397"))
		for z in range(-30,31,6):
			KartArt.box(fort,Vector3(x,6.6,z),Vector3(3.7,1.1,2.5),Color("d1c5a8"))
	# Visible limestone courses break up the walls without texture downloads.
	for x in range(-44,45,4):
		for y in [1.0,3.0,5.0]:
			KartArt.box(fort,Vector3(x+(int(y)%2),y,36.8),Vector3(0.05,1.6,0.05),Color("9c967d"))
	track.house(fort.position+Vector3(0,0,-5),0,Color("e3d4b0"))
	for x in [-30,-10,10,30]:
		var wheel := Sculpt.torus(fort,Vector3(x,1.1,29),0.6,0.85,Color("674a33"))
		wheel.rotation.z=PI/2
		Sculpt.tube(fort,Vector3(x,1.6,27),Vector3(x,2.0,32),0.45,Color("34434c"))
	Sculpt.tube(fort,Vector3(0,0,-18),Vector3(0,18,-18),0.11,Color("ddd6bd"))
	for k in 3:
		KartArt.box(fort,Vector3(1+k*1.2,15,-18),Vector3(1.2,2.1,0.06),[Color("489779"),Color("faf0d2"),Color("d66e64")][k])
	for i in 24:
		var p := Vector3(-70+(i%8)*18,0,-90-int(i/8)*30)
		Sculpt.shrub(track,p,2.5)
	label_landmark(track,"FUERTE DE SAN FELIPE",Vector3(100,9,-62),0)
	neighborhoods(track,false)

static func build_town(track: LagoonTrack) -> void:
	backdrop(track)
	roadside(track)
	for i in range(5,track.COUNT,11):
		var dir := track.direction_at(i)
		var side := dir.cross(Vector3.UP)
		for sign_side in [-1,1]:
			if i<58 and sign_side==1:
				continue
			var p: Vector3 = track.roadside_position(i,13,sign_side)
			if not track.decoration_clear(p,5.4):
				continue
			track.house(p,atan2(-dir.x,-dir.z)+PI/2*sign_side,[Color("e6ac87"),Color("a6ccce"),Color("e7b7bc"),Color("e6d19c")][posmod(i+sign_side,4)])
			if i%22==5:
				var n := Node3D.new()
				track.add_child(n)
				n.position=p+Vector3.UP*3
				var awning := KartArt.box(n,Vector3(0,0,3.7),Vector3(6,0.15,1.8),Color("efb95f"))
				awning.rotation.x=-0.18
				KartArt.label(n,["CAFÉ BACALAR","MERCADO","ARTESANÍAS"][i%3],Vector3(0,0.8,3.1),52)
	var plaza := Node3D.new()
	plaza.name="PlazaSanJoaquin"
	track.add_child(plaza)
	plaza.position=Vector3(60,0,120)
	KartArt.box(plaza,Vector3(0,0.04,0),Vector3(60,0.08,44),Color("dac7a5"))
	var church_root := Node3D.new()
	plaza.add_child(church_root)
	church_root.position=Vector3(0,0,-10)
	church_root.scale=Vector3.ONE*2.7
	Scenery.church(church_root,Vector3.ZERO)
	for i in 10:
		var a := i*TAU/10
		var p := plaza.position+Vector3(sin(a)*25,0,cos(a)*17)
		Scenery.tree(track,p,5.5)
		bench(track,p+Vector3(2,0,1),a)
	KartArt.cylinder(plaza,Vector3(0,0.5,11),4.7,1,Color("c1b391"))
	KartArt.cylinder(plaza,Vector3(0,1.04,11),4.3,0.1,Color("53bfc3"))
	KartArt.cylinder(plaza,Vector3(0,1.9,11),0.6,2.6,Color("dfd4b4"))
	label_landmark(track,"PARROQUIA DE SAN JOAQUÍN",plaza.position+Vector3(0,13,-3),0)
	for at in [38.0,165.0]:
		var p := track.sample_distance(at)
		label_landmark(track,"MERCADO  →\nDESVÍO SEÑALIZADO",p+Vector3(0,4,9),PI/2)
	for i in 5:
		var index := 8+i*4
		var side := (track.alternate[index+1]-track.alternate[index-1]).normalized().cross(Vector3.UP)
		var p := track.alternate[index]+side*(track.ALTERNATE_WIDTH/2+3.3)
		if not track.decoration_clear(p,2.5):
			continue
		var n := Node3D.new()
		track.add_child(n)
		n.position=p
		KartArt.box(n,Vector3(0,0.9,0),Vector3(3,1.8,2),Color("b68b59"))
		KartArt.box(n,Vector3(0,2.6,0),Vector3(4,0.15,3),Color("d98991") if i%2 else Color("75bfb0"))
		for x in [-1.3,1.3]:
			Sculpt.tube(n,Vector3(x,0,0),Vector3(x,2.7,0),0.06,Color("9b7451"))
		for j in 5:
			KartArt.ball(n,Vector3((j-2)*0.5,1.9,0),Vector3.ONE*0.35,Color("edbb4c"))
	neighborhoods(track,true)

static func build_lagoon(track: LagoonTrack) -> void:
	backdrop(track)
	roadside(track)
	for center in [Vector3(250,0,-180),Vector3(-120,0,40),Vector3(30,0,-140)]:
		var island := Scenery.ground(track,55,0.72,-0.28,Color("d5c596"))
		island.position=center
		for j in 18:
			var a := j*2.399
			var p: Vector3=center+Vector3(sin(a)*sqrt(float(j)/18)*40,0,cos(a)*sqrt(float(j)/18)*26)
			Sculpt.palm(track,p,5.0+j%3)
			Sculpt.shrub(track,p+Vector3(2,0,1),2)
	for i in range(10,track.COUNT,26):
		var p := track.points[i]
		var side := track.direction_at(i).cross(Vector3.UP)
		var half := track.width_at(i)/2
		var f := float(i)/track.COUNT
		if f>0.19 and f<0.31:
			continue
		if track.decoration_clear(p+side*(half+9),2):
			Scenery.umbrella(track,p+side*(half+9),Color("efa863") if i%2 else Color("70cfca"))
		if i%52==10:
			dock(track,p+side*(half+13),side)
			var boat := Sculpt.hull(track,[Vector4(-3,0.01,0.01,0),Vector4(-2,0.9,0.4,0),Vector4(2,0.9,0.4,0),Vector4(3,0.01,0.01,0)],Color("f4e0b5"))
			boat.position=p+side*(half+37)-Vector3.UP*1.3
			Sculpt.tube(track,boat.position,boat.position+Vector3.UP*8,0.055,Color("997756"))
			KartArt.box(track,boat.position+Vector3(0,4,1.5),Vector3(0.06,5,3),Color("fff1d2"))
	for fraction in [0.12,0.38,0.58,0.83,0.95]:
		var i := int(fraction*track.COUNT)
		var p := track.points[i]
		var radius := track.width_at(i)/2+2.8
		var ring := Sculpt.torus(track,p+Vector3.UP*0.3,radius,radius+0.22,Color("75e9e0"))
		ring.rotation.x=PI/2
		ring.rotation.y=atan2(-track.direction_at(i).x,-track.direction_at(i).z)
		ring.material_override=KartArt.material(Color("78eee3"),1.6)
		label_landmark(track,"PORTAL DE LA LAGUNA",p+Vector3.UP*12,atan2(-track.direction_at(i).x,-track.direction_at(i).z))
	var final_index := int(track.COUNT*0.965)
	var side := track.direction_at(final_index).cross(Vector3.UP)
	var balcony := track.roadside_position(final_index,16)
	var lookout := KartArt.cylinder(track,balcony-Vector3.UP*0.6,13,1.2,Color("be9c68"))
	lookout.mesh.radial_segments=32
	for i in 12:
		var a := i*TAU/12
		var p := balcony+Vector3(sin(a)*16,0,cos(a)*16)
		if track.decoration_clear(p,3.7):
			Sculpt.palm(track,p,6.5)
	label_landmark(track,"LAGUNA DE LOS SIETE COLORES",balcony+Vector3.UP*7,0)

static func shore_ribbon(track: LagoonTrack) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in track.COUNT:
		var f := float(i)/track.COUNT
		if f>0.19 and f<0.31:
			continue
		var j := (i+1)%track.COUNT
		var a := track.points[i]
		var b := track.points[j]
		a.y=-0.25
		b.y=-0.25
		var s := track.direction_at(i).cross(Vector3.UP)
		var s2 := track.direction_at(j).cross(Vector3.UP)
		var width := track.width_at(i)/2+17+sin(float(i)*0.09)*3
		var next_width := track.width_at(j)/2+17+sin(float(j)*0.09)*3
		for v in [a+s*width,a-s*width,b+s2*next_width,a-s*width,b-s2*next_width,b+s2*next_width]:
			st.add_vertex(v)
	st.generate_normals()
	var n := MeshInstance3D.new()
	n.mesh=st.commit()
	var mat := ShaderMaterial.new()
	mat.shader=load("res://shaders/sand.gdshader")
	n.material_override=mat
	track.add_child(n)

static func bridge_pier(parent: Node3D,p: Vector3,dir: Vector3,width: float = 14) -> void:
	var side := dir.cross(Vector3.UP)
	for sign_side in [-1,1]:
		Sculpt.tube(parent,Vector3(p.x,-2.6,p.z)+side*(width/2+0.6)*sign_side,p+side*(width/2+0.6)*sign_side,0.38,Color("a5b5ac"))
	var deck := KartArt.box(parent,p-Vector3.UP*0.35,Vector3(width+2,0.45,1),Color("ad8a60"))
	deck.rotation.y=atan2(-dir.x,-dir.z)

static func dock(parent: Node3D,p: Vector3,side: Vector3) -> void:
	var n := Node3D.new()
	parent.add_child(n)
	n.position=p-Vector3.UP*0.5
	n.rotation.y=atan2(side.x,side.z)
	for i in 24:
		KartArt.box(n,Vector3(0,0,i),Vector3(12,0.18,0.94),Color("b88e60") if i%2 else Color("a97f55"))
		if i%6==0:
			for x in [-5.8,5.8]:
				Sculpt.tube(n,Vector3(x,-2,i),Vector3(x,0.8,i),0.11,Color("8c6b4c"))
	for x in [-2,2]:
		for z in [19,23]:
			Sculpt.tube(n,Vector3(x,0,z),Vector3(x,3.2,z),0.12,Color("8c6b4c"))
	KartArt.cylinder(n,Vector3(0,4.1,21),4,2,Color("c5a56c"),0.03)

static func spectator(parent: Node3D,p: Vector3,id: int) -> void:
	KartArt.ball(parent,p+Vector3.UP*0.92,Vector3(0.45,0.75,0.32),[Color("d9887d"),Color("5aa9b0"),Color("cfb25f")][id%3])
	KartArt.ball(parent,p+Vector3.UP*1.5,Vector3.ONE*0.42,Color("dbac82"))
	for x in [-0.12,0.12]:
		Sculpt.tube(parent,p+Vector3(x,0,0),p+Vector3(x,0.65,0),0.07,Color("374b5b"))
	Sculpt.tube(parent,p+Vector3(-0.26,1.1,0),p+Vector3(-0.4,1.7,0),0.055,Color("dbac82"))

static func bench(parent: Node3D,p: Vector3,angle: float) -> void:
	var n := Node3D.new()
	parent.add_child(n)
	n.position=p
	n.rotation.y=angle
	for i in 3:
		KartArt.box(n,Vector3(0,0.65,(i-1)*0.2),Vector3(2.4,0.12,0.18),Color("b98b59"))
		KartArt.box(n,Vector3(0,0.9+i*0.19,0.4),Vector3(2.4,0.15,0.1),Color("b98b59"))
	for x in [-0.85,0.85]:
		Sculpt.tube(n,Vector3(x,0,0),Vector3(x,0.65,0),0.065,Color("36565c"))

static func label_landmark(parent: Node3D,text: String,p: Vector3,angle: float) -> void:
	var label := KartArt.label(parent,text,p,65)
	label.rotation.y=angle
	label.pixel_size=0.018

static func neighborhoods(track: LagoonTrack,urban: bool) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed=7240+track.course_id
	for x in range(-220,281,29):
		for z in range(-240,181,29):
			var p := Vector3(x+rng.randf_range(-3,3),0,z+rng.randf_range(-3,3))
			var sample := track.road_sample(p)
			if not track.decoration_clear(p,8) or sample.distance>95:
				continue
			if urban and p.distance_to(Vector3(60,0,120))<48:
				continue
			if not urban and absf(p.x-100)<85 and absf(p.z+100)<64:
				continue
			if urban and rng.randf()<0.7:
				track.house(p,PI/2*(int(x/29)%4),[Color("e3ad87"),Color("a7cdbd"),Color("cfb5d5"),Color("e9d29f")][rng.randi_range(0,3)])
			else:
				var lawn := KartArt.cylinder(track,p-Vector3.UP*0.15,8,0.12,Color("8cad69"))
				lawn.scale.z=0.8
				for k in 3:
					Scenery.tree(track,p+Vector3((k-1)*4,0,sin(k*2)*3),4.6+k*0.4)
				Sculpt.shrub(track,p+Vector3(2,0,4),1.7)
