class_name LagoonTrack
extends Node3D

const WIDTH := 14.0
const ALTERNATE_WIDTH := 12.0
const RAMPS := [0.06,0.82]
var course_id := 0
var display_name := ""
var points := PackedVector3Array()
var distances := PackedFloat32Array()
var length_m := 0.0
var spacing := 3.5
var COUNT := 0
var checkpoint_indices: Array[int] = []
var boxes: Array[Node3D] = []
var box_cooldowns: Array[float] = []
var box_base_y: Array[float] = []
var obstacles: Array[Dictionary] = []
var turbo_indices: Array[int] = []
var jump_indices: Array[int] = []
var alternate := PackedVector3Array()
var map_center := Vector2.ZERO
var map_scale := 1.0
var cells: Dictionary = {}
var bounds := Rect2()
var building_positions: Array[Vector3] = []
var road_widths := PackedFloat32Array()
var alternate_bounds := Rect2()
var alternate_triangles := PackedVector3Array()

func _ready() -> void:
	display_name=CourseCatalog.NAMES[course_id]
	build_path()
	if course_id==1:
		build_alternate()
	build_road(points,WIDTH,false)
	if not alternate.is_empty():
		build_road(alternate,ALTERNATE_WIDTH,true)
	build_course_furniture()
	decorate_landmarks()
	StaticBatch.build(self,boxes,80)

func decorate_landmarks() -> void:
	pass

func build_path(control_points: PackedVector3Array = PackedVector3Array()) -> void:
	var anchors := CourseCatalog.anchors(course_id) if control_points.is_empty() else control_points
	var raw := PackedVector3Array()
	for i in anchors.size():
		for j in 48:
			var t := float(j)/48
			var a := anchors[posmod(i-1,anchors.size())]
			var b := anchors[i]
			var c := anchors[(i+1)%anchors.size()]
			var d := anchors[(i+2)%anchors.size()]
			raw.append(0.5*((2*b)+(-a+c)*t+(2*a-5*b+4*c-d)*t*t+(-a+3*b-3*c+d)*t*t*t))
	raw.append(raw[0])
	var cumulative := PackedFloat32Array([0])
	for i in range(1,raw.size()):
		cumulative.append(cumulative[-1]+raw[i].distance_to(raw[i-1]))
	var flat_length: float=cumulative[-1]
	COUNT=ceili(flat_length/3.5)
	spacing=flat_length/COUNT
	var segment := 0
	for i in COUNT:
		var at := i*spacing
		while segment<cumulative.size()-2 and cumulative[segment+1]<at:
			segment+=1
		var p := raw[segment].lerp(raw[segment+1],(at-cumulative[segment])/(cumulative[segment+1]-cumulative[segment]))
		p.y=elevation(float(i)/COUNT)
		points.append(p)
		distances.append(length_m)
		if i>0:
			length_m+=points[i].distance_to(points[i-1])
	# Recompute cumulative distances after inserting elevations.
	length_m=0
	for i in COUNT:
		distances[i]=length_m
		length_m+=points[i].distance_to(points[(i+1)%COUNT])
	spacing=length_m/COUNT
	var gates := ceili(length_m/65.0)
	for i in gates:
		checkpoint_indices.append(roundi(float(i)*COUNT/gates))
	if course_id==2:
		for crest in RAMPS:
			jump_indices.append(roundi(COUNT*crest))
		turbo_indices=[roundi(COUNT*0.08),roundi(COUNT*0.43),roundi(COUNT*0.79),roundi(COUNT*0.94)]
	for i in COUNT:
		var key := cell_key(points[i])
		if not cells.has(key):
			cells[key]=[]
		cells[key].append(i)
		var p := Vector2(points[i].x,points[i].z)
		if i==0:
			bounds=Rect2(p,Vector2.ZERO)
		else:
			bounds=bounds.expand(p)
	map_center=bounds.get_center()
	map_scale=174.0/maxf(bounds.size.x,bounds.size.y)
	build_width_profile()

func build_width_profile() -> void:
	for i in COUNT:
		var bend := direction_at(posmod(i-4,COUNT)).angle_to(direction_at((i+4)%COUNT))
		# Long straights get 16 m; open turns 14 m, tight turns an extra apron.
		var width := lerpf(16,14,smoothstep(0.08,0.45,bend))
		if bend>0.65:
			width=15.0
		var clearance := INF
		for j in COUNT:
			if mini(posmod(i-j,COUNT),posmod(j-i,COUNT))<12:
				continue
			clearance=minf(clearance,Vector2(points[i].x-points[j].x,points[i].z-points[j].z).length())
		width=minf(width,maxf(14,clearance-2.7))
		road_widths.append(width)
	# Shared widths at each vertex keep the sweep watertight through transitions.
	for pass_index in 3:
		var smoothed := road_widths.duplicate()
		for i in COUNT:
			smoothed[i]=minf(road_widths[i],(road_widths[posmod(i-1,COUNT)]+road_widths[i]*2+road_widths[(i+1)%COUNT])/4)
		road_widths=smoothed

func width_at(index: int) -> float:
	return road_widths[posmod(index,COUNT)]

func roadside_position(index: int, offset: float, sign_side: float = 1) -> Vector3:
	return points[index]+direction_at(index).cross(Vector3.UP)*(width_at(index)/2+offset)*sign_side

func decoration_clear(p: Vector3, radius: float) -> bool:
	var road := road_sample(p)
	return road.distance>=road.width/2+radius+0.7

func elevation(f: float) -> float:
	if course_id!=2:
		return 0
	var h := 0.0
	# A raised, continuous bridge with gentle approach ramps.
	if f>0.19 and f<0.31:
		h=5.5*smoothstep(0.19,0.23,f)*(1-smoothstep(0.27,0.31,f))
	for crest in RAMPS:
		if f>crest-0.012 and f<crest+0.009:
			h+=3.0*smoothstep(crest-0.012,crest,f)*(1-smoothstep(crest,crest+0.009,f))
	return h

func point(t: float) -> Vector3:
	return sample_distance(fposmod(t,TAU)/TAU*length_m)

func sample_distance(at: float) -> Vector3:
	var index := fposmod(at,length_m)/spacing
	var i := int(index)%COUNT
	return points[i].lerp(points[(i+1)%COUNT],fposmod(index,1))

func direction_at(i: int) -> Vector3:
	var dir := points[posmod(i+1,COUNT)]-points[posmod(i-1,COUNT)]
	dir.y=0
	return dir.normalized()

func tangent(t: float) -> Vector3:
	return direction_at(int(fposmod(t,TAU)/TAU*COUNT))

func cell_key(p: Vector3) -> Vector2i:
	return Vector2i(floori(p.x/24),floori(p.z/24))

func nearest(pos: Vector3) -> int:
	var key := cell_key(pos)
	var best := -1
	var distance := INF
	for x in range(-1,2):
		for z in range(-1,2):
			for i: int in cells.get(key+Vector2i(x,z),[]):
				var d := Vector2(pos.x-points[i].x,pos.z-points[i].z).length_squared()
				if d<distance:
					distance=d
					best=i
	if best>=0:
		return best
	for i in COUNT:
		var d := Vector2(pos.x-points[i].x,pos.z-points[i].z).length_squared()
		if d<distance:
			distance=d
			best=i
	return best

func road_sample(pos: Vector3, index: int = -1, include_alternate: bool = true) -> Dictionary:
	if index<0:
		index=nearest(pos)
	var best := INF
	var center := points[index]
	var road_width := width_at(index)
	for i in [posmod(index-1,COUNT),index]:
		var a := points[i]
		var b := points[(i+1)%COUNT]
		var flat := Vector3(b.x-a.x,0,b.z-a.z)
		var f := clampf(Vector3(pos.x-a.x,0,pos.z-a.z).dot(flat)/flat.length_squared(),0,1)
		var p := a.lerp(b,f)
		var d := Vector2(pos.x-p.x,pos.z-p.z).length()
		if d<best:
			best=d
			center=p
			road_width=lerpf(width_at(i),width_at((i+1)%COUNT),f)
	if include_alternate and not alternate.is_empty() and alternate_bounds.has_point(Vector2(pos.x,pos.z)):
		for i in range(alternate.size()-1):
			var a := alternate[i]
			var b := alternate[i+1]
			var f := clampf((pos-a).dot(b-a)/(b-a).length_squared(),0,1)
			var p := a.lerp(b,f)
			var d := Vector2(pos.x-p.x,pos.z-p.z).length()
			if d<best:
				best=d
				center=p
				road_width=ALTERNATE_WIDTH
	return {"center":center,"distance":best,"height":center.y,"width":road_width}

func build_road(path: PackedVector3Array, width: float, open: bool) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := path.size()
	for i in range(n-1 if open else n):
		var next := (i+1)%n
		var direction := (path[next]-path[posmod(i-1,n)]).normalized()
		if open and i==0:
			direction=(path[1]-path[0]).normalized()
		var side := direction.cross(Vector3.UP).normalized()
		var direction2 := (path[(next+1)%n]-path[i]).normalized()
		if open and next==n-1:
			direction2=direction
		var side2 := direction2.cross(Vector3.UP).normalized()
		var w0 := width if open else width_at(i)
		var w1 := width if open else width_at(next)
		var a := path[i]+side*w0/2+Vector3.UP*0.03
		var b := path[i]-side*w0/2+Vector3.UP*0.03
		var c := path[next]+side2*w1/2+Vector3.UP*0.03
		var d := path[next]-side2*w1/2+Vector3.UP*0.03
		if open:
			emit_market_triangle(surface,a,b,c)
			emit_market_triangle(surface,b,d,c)
		else:
			for v in [a,b,c,b,d,c]:
				surface.add_vertex(v)
		if i%2==0:
			for sign_side in [-1,1]:
				var curb_pos: Vector3=path[i]+side*(w0/2+0.2)*sign_side+Vector3.UP*0.12
				if open:
					var main_road := road_sample(curb_pos,-1,false)
					if main_road.distance<main_road.width/2+0.3:
						continue
				elif course_id==1 and alternate_bounds.has_point(Vector2(curb_pos.x,curb_pos.z)):
					var covered := false
					for j in range(alternate.size()-1):
						var q := Geometry3D.get_closest_point_to_segment(curb_pos,alternate[j],alternate[j+1])
						if Vector2(q.x-curb_pos.x,q.z-curb_pos.z).length()<ALTERNATE_WIDTH/2+0.3:
							covered=true
					if covered:
						continue
				var curb := KartArt.box(self,curb_pos,Vector3(path[i].distance_to(path[next])*2+0.08,0.23,0.45),Color("f5e4bf") if i%4==0 else Color("13aeb3"))
				curb.rotation.y=atan2(-direction.z,direction.x)
				curb.rotation.z=atan2(direction.y,Vector2(direction.x,direction.z).length())
		if i%9==0:
			var dash := KartArt.box(self,path[i]+Vector3.UP*0.055,Vector3(2.8,0.025,0.14),Color("f9dfa0"))
			dash.rotation.y=atan2(-direction.z,direction.x)
	surface.generate_normals()
	var road := MeshInstance3D.new()
	road.name="MarketAlternativeSurface" if open else "MainRoadSurface"
	road.mesh=surface.commit()
	var mat := ShaderMaterial.new()
	mat.shader=load("res://shaders/road.gdshader")
	road.material_override=mat
	add_child(road)

func main_quad(index: int) -> PackedVector2Array:
	var j := (index+1)%COUNT
	var side := direction_at(index).cross(Vector3.UP)*width_at(index)/2
	var side2 := direction_at(j).cross(Vector3.UP)*width_at(j)/2
	var result := PackedVector2Array()
	for p in [points[index]+side,points[index]-side,points[j]-side2,points[j]+side2]:
		result.append(Vector2(p.x,p.z))
	return result

func polygon_bounds(polygon: PackedVector2Array) -> Rect2:
	var result := Rect2(polygon[0],Vector2.ZERO)
	for p in polygon:
		result=result.expand(p)
	return result

func emit_market_triangle(surface: SurfaceTool,a: Vector3,b: Vector3,c: Vector3) -> void:
	# Subtract the avenue from the detour, making a single geometric surface at
	# the two forks instead of stacked coplanar meshes (and raised curbs in it).
	var pieces: Array[PackedVector2Array]=[PackedVector2Array([Vector2(a.x,a.z),Vector2(b.x,b.z),Vector2(c.x,c.z)])]
	var bounds2 := polygon_bounds(pieces[0]).grow(0.001)
	for j in COUNT:
		var quad := main_quad(j)
		if not bounds2.intersects(polygon_bounds(quad),true):
			continue
		var remaining: Array[PackedVector2Array]=[]
		for polygon in pieces:
			remaining.append_array(Geometry2D.clip_polygons(polygon,quad))
		pieces=remaining
		if pieces.is_empty():
			break
	for polygon in pieces:
		var indices := Geometry2D.triangulate_polygon(polygon)
		for t in range(0,indices.size(),3):
			var triangle: Array[Vector2]=[polygon[indices[t]],polygon[indices[t+1]],polygon[indices[t+2]]]
			if (triangle[1]-triangle[0]).cross(triangle[2]-triangle[0])<0:
				var tmp := triangle[1]
				triangle[1]=triangle[2]
				triangle[2]=tmp
			for p in triangle:
				var v := Vector3(p.x,a.y,p.y)
				surface.add_vertex(v)
				alternate_triangles.append(v)

func build_alternate() -> void:
	# A signed parallel market street; progression maps continuously to avenue distance.
	var from := 35.0
	for i in 35:
		var at := from+i*4.0
		var p := sample_distance(at)
		var side := direction_at(int(at/spacing)).cross(Vector3.UP)
		p+=side*21*sin(PI*float(i)/34)
		alternate.append(p)
		var flat := Vector2(p.x,p.z)
		alternate_bounds=Rect2(flat,Vector2.ZERO) if i==0 else alternate_bounds.expand(flat)
	alternate_bounds=alternate_bounds.grow(10)

func build_course_furniture() -> void:
	# Cuatro estaciones espaciadas por vuelta; tres cajas para competir por carril.
	for station in 4:
		var i := roundi(COUNT*(0.12+station*0.25))%COUNT
		for offset in [-3.4,0.0,3.4]:
			var n := Node3D.new()
			add_child(n)
			n.position=points[i]+direction_at(i).cross(Vector3.UP)*offset+Vector3.UP*1.35
			var cube := KartArt.box(n,Vector3.ZERO,Vector3.ONE*1.05,Color("9c63ff"))
			cube.rotation.z=PI/4
			cube.material_override=KartArt.material(Color("9c63ff"),0.7)
			var mark := KartArt.label(n,"?",Vector3(0,0,0.65),75)
			mark.billboard=BaseMaterial3D.BILLBOARD_ENABLED
			var halo := Sculpt.torus(n,Vector3(0,-0.65,0),0.65,0.73,Color("48ece5"))
			halo.material_override=KartArt.material(Color("48ece5"),2)
			boxes.append(n)
			box_cooldowns.append(0)
			box_base_y.append(n.position.y)
	var start := points[0]
	var dir := direction_at(0)
	var arch := Node3D.new()
	add_child(arch)
	arch.position=start
	arch.rotation.y=atan2(-dir.x,-dir.z)
	var arch_half := width_at(0)/2+1.8
	for x in [-arch_half,arch_half]:
		Sculpt.tube(arch,Vector3(x,0,0),Vector3(x,7,0),0.2,Color("f5bb5e"))
		KartArt.cylinder(arch,Vector3(x,0.3,0),0.65,0.6,Color("dfd3b0"))
	KartArt.box(arch,Vector3(0,6.5,0),Vector3(arch_half*2+0.6,1.1,0.6),Color("095a70"))
	var title := KartArt.label(arch,"BacaKart Mágico  •  META",Vector3(0,6.5,0.36),72)
	title.pixel_size=0.008
	for x in ceili(width_at(0)):
		for z in 2:
			KartArt.box(arch,Vector3(x-(ceili(width_at(0))-1)*0.5,0.07,z*0.8),Vector3(1,0.025,0.8),Color.WHITE if (x+z)%2==0 else Color("193343"))
	for gate in checkpoint_indices:
		if gate==0:
			continue
		var p := points[gate]
		var side := direction_at(gate).cross(Vector3.UP)
		for sign_side in [-1,1]:
			var q: Vector3 = roadside_position(gate,1.1,sign_side)
			Sculpt.tube(self,q,q+Vector3.UP*2.8,0.055,Color("e4d4ae"))
			KartArt.box(self,q+Vector3.UP*2.1,Vector3(0.55,1.1,0.07),Color("25bdb9"))
	for i in range(0,COUNT,6):
		var side := direction_at(i).cross(Vector3.UP)
		for sign_side in [-1,1]:
			if course_id==1 and sign_side==1 and i<55:
				continue
			var a: Vector3 = roadside_position(i,1.0,sign_side)
			var next := (i+6)%COUNT
			var b: Vector3 = roadside_position(next,1.0,sign_side)
			Sculpt.tube(self,a,a+Vector3.UP,0.07,Color("dabf91"))
			Sculpt.tube(self,a+Vector3.UP*0.8,b+Vector3.UP*0.8,0.065,Color("adbfc1"))
	for i in turbo_indices:
		var n := Node3D.new()
		add_child(n)
		n.position=points[i]+Vector3.UP*0.08
		n.rotation.y=atan2(-direction_at(i).x,-direction_at(i).z)
		KartArt.box(n,Vector3.ZERO,Vector3(width_at(i)-1.2,0.04,7),Color("0c7389"))
		for j in 3:
			var arrow := KartArt.label(n,"› › ›",Vector3(0,0.08,-2+j*2),100)
			arrow.rotation.x=-PI/2
			arrow.modulate=Color("66ffdf")
	for i in jump_indices:
		var ring := Sculpt.torus(self,points[i]+Vector3.UP*0.3,width_at(i)/2+2.8,width_at(i)/2+3.0,Color("966cff"))
		ring.rotation.x=PI/2
		ring.rotation.y=atan2(-direction_at(i).x,-direction_at(i).z)
		ring.material_override=KartArt.material(Color("a47aff"),2.5)

func _process(delta: float) -> void:
	for i in boxes.size():
		box_cooldowns[i]=maxf(0,box_cooldowns[i]-delta)
		boxes[i].visible=box_cooldowns[i]<=0
		boxes[i].rotation.y+=delta
		boxes[i].position.y=box_base_y[i]+sin(Time.get_ticks_msec()*0.003+i)*0.2

func house(p: Vector3, angle: float, color: Color) -> void:
	if not decoration_clear(p,5.4):
		return
	for previous in building_positions:
		if previous.distance_to(p)<12:
			return
	building_positions.append(p)
	var n := Node3D.new()
	add_child(n)
	n.position=p
	n.rotation.y=angle
	KartArt.box(n,Vector3(0,2,0),Vector3(7,4,6),color)
	Sculpt.roof(n,Vector3(0,4.3,0),8,7)
	KartArt.box(n,Vector3(0,1.2,3.03),Vector3(1.3,2.4,0.12),Color("176375"))
	for x in [-2.1,2.1]:
		KartArt.box(n,Vector3(x,2.1,3.05),Vector3(1.2,1.5,0.12),Color("a7dedc"))
		for edge in [-0.7,0.7]:
			KartArt.box(n,Vector3(x+edge,2.1,3.1),Vector3(0.2,1.8,0.2),Color("196e78"))
		KartArt.box(n,Vector3(x,1.3,3.2),Vector3(1.6,0.25,0.5),Color("c6ad7c"))
		Sculpt.shrub(n,Vector3(x,1.4,3.2),0.7)
