extends Node3D

const PILOTS := ["KAI", "LILA", "TUKO", "BUBI", "NEREA", "ROKO"]
const COLORS := [Color("ff8539"),Color("955bff"),Color("14c5ba"),Color("ffd24e"),Color("49bce6"),Color("f15b49")]
const POWERS := ["Impulso turquesa", "Escudo de burbuja", "Remolino", "Flor-trampa", "Brújula atajo"]
var track: LagoonTrack
var racers: Array[MagicKart] = []
var player: MagicKart
var camera: Camera3D
var ui: CanvasLayer
var menu: Control
var hud: Control
var status: Label
var info: Label
var center: Label
var help: Control
var map: Control
var selected := 0
var selection: OptionButton
var state := "menu"
var elapsed := 0.0
var countdown := 3.5
var paused := false
var traps: Array[Dictionary] = []
var finish_order: Array[MagicKart] = []
var sound: AudioStreamPlayer
var music: AudioStreamPlayer
var hud_labels: Dictionary = {}
var pilot_title: Label
var pilot_description: Label
var showcase: MagicKart
var finish_celebrated := false
var camera_aim := Vector3.ZERO
var selected_course := 0
var progress_path := "user://career_v030.cfg"
var career: CareerProgress
var course_picker: Control
var course_buttons: Array[Button] = []
var course_caption: Label
var result_panel: Control
var result_title: Label
var result_body: Label
var race_intro: Control
var intro_name: Label
var intro_details: Label
var cup: Node3D
var qa_courses := false
var qa_full_race := false
var qa_running_time := 0.0
var traffic_clock := 0.0

func _ready() -> void:
	setup_input()
	qa_courses="--qa-courses" in OS.get_cmdline_user_args()
	qa_full_race="--qa-full-race" in OS.get_cmdline_user_args()
	if qa_courses:
		seed(30105)
		progress_path="user://qa_export_v040.cfg"
	career=CareerProgress.new(progress_path)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode=Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color=Color("218cd0")
	sky_mat.sky_horizon_color=Color("b5e7ec")
	sky_mat.ground_horizon_color=Color("c9e6db")
	sky.sky_material=sky_mat
	e.sky=sky
	e.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color=Color("d5e8f5")
	e.ambient_light_energy=0.3
	e.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	e.ssao_enabled=true
	e.ssao_radius=1.3
	e.ssao_intensity=1.3
	e.glow_enabled=true
	e.glow_intensity=0.45
	e.glow_bloom=0.08
	e.fog_enabled=true
	e.fog_light_color=Color("85d1d8")
	e.fog_density=0.0005
	e.fog_sky_affect=0.05
	env.environment=e
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-38,-28,0)
	sun.light_color=Color("fff0ce")
	sun.light_energy=1.25
	sun.light_angular_distance=1.5
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=100
	add_child(sun)
	track=load(CourseCatalog.SCENES[0]).instantiate() as LagoonTrack
	add_child(track)
	camera=Camera3D.new()
	camera.far=1200
	camera.fov=68
	add_child(camera)
	sound=AudioStreamPlayer.new()
	add_child(sound)
	music=AudioStreamPlayer.new()
	music.name="BackgroundMusic"
	var soundtrack := load("res://assets/music/Ethan Meixsell - Thor's Hammer.mp3") as AudioStreamMP3
	if soundtrack:
		soundtrack=soundtrack.duplicate() as AudioStreamMP3
		soundtrack.loop=true
		music.stream=soundtrack
	music.volume_db=-12.0
	add_child(music)
	build_ui()
	show_menu()
	if qa_courses:
		career.unlocked=3
		select_course(0)
		start_race()
		countdown=0
		player.player=false
	if "--smoke-race" in OS.get_cmdline_user_args():
		start_race()
		countdown=0
		Input.action_press("accelerate")

func setup_input() -> void:
	var bindings := {"accelerate":[KEY_W,KEY_UP],"brake":[KEY_S,KEY_DOWN],"left":[KEY_A,KEY_LEFT],"right":[KEY_D,KEY_RIGHT],"drift":[KEY_SPACE],"power":[KEY_E],"recover":[KEY_R],"back_view":[KEY_Q],"pause_race":[KEY_ESCAPE]}
	for action in bindings:
		InputMap.add_action(action)
		for key in bindings[action]:
			var ev := InputEventKey.new()
			ev.physical_keycode=key
			InputMap.action_add_event(action,ev)

func build_ui() -> void:
	RaceInterface.build(self)

func show_menu() -> void:
	music.stop()
	state="menu"
	paused=false
	menu.visible=true
	hud.visible=false
	track.set_process(true)
	if is_instance_valid(cup):
		cup.queue_free()
	result_panel.hide()
	result_panel.position=Vector2(266,139)
	CareerInterface.refresh(self)
	select_pilot(selection.selected)

func select_course(index: int) -> bool:
	if index<0 or index>=career.unlocked:
		return false
	state="menu"
	for r in racers:
		r.queue_free()
	racers.clear()
	for trap in traps:
		trap.node.queue_free()
	traps.clear()
	finish_order.clear()
	track.free()
	selected_course=index
	track=load(CourseCatalog.SCENES[index]).instantiate() as LagoonTrack
	add_child(track)
	course_picker.hide()
	show_menu()
	return true

func select_pilot(index: int) -> void:
	selection.selected=index
	if is_instance_valid(showcase):
		showcase.queue_free()
	showcase=MagicKart.new()
	showcase.pilot=PILOTS[index]
	showcase.tint=COLORS[index]
	showcase.track=track
	add_child(showcase)
	showcase.position=track.sample_distance(18)+Vector3.UP*0.13
	showcase.rotation.y=-PI/2-0.4
	showcase.scale=Vector3.ONE
	for child in showcase.get_children():
		if child is Label3D:
			child.hide()
	pilot_title.text=PILOTS[index]
	pilot_title.modulate=Color.WHITE
	pilot_title.add_theme_color_override("font_color",COLORS[index].lightened(0.18))
	var descriptions := ["Explorador de la laguna\nCurvas, sol y espíritu de aventura.","Inventora de magia\nIngenio violeta en cada curva.","Guardián tropical\nLa alegría turquesa de Bacalar.","Mecánico intrépido\nSiempre listo para acelerar.","Espíritu del agua\nUna aventura entre siete colores.","Energía de fuego\nEl rival de las curvas imposibles."]
	pilot_description.text=descriptions[index]

func start_race() -> void:
	if selected_course>=career.unlocked:
		return
	music.play()
	if is_instance_valid(cup):
		cup.queue_free()
	result_panel.hide()
	result_panel.position=Vector2(266,139)
	track.set_process(true)
	if is_instance_valid(showcase):
		showcase.hide()
	for r in racers:
		r.queue_free()
	racers.clear()
	finish_order.clear()
	for trap in traps:
		trap.node.queue_free()
	traps.clear()
	for i in track.box_cooldowns.size():
		track.box_cooldowns[i]=0
	selected=selection.selected
	for i in 6:
		var r := MagicKart.new()
		r.pilot=PILOTS[i]
		r.tint=COLORS[i]
		r.player=i==selected
		r.track=track
		r.lane=(i%3-1)*3.4
		r.target_lane=r.lane
		# Preserve the original per-pilot pace bias independently of lane width.
		r.pace_bias=(i%3-1)*2.2*0.25
		add_child(r)
		var grid := (i-selected+5)%6
		var grid_distance := 28.0-float(grid/3)*5.2
		var dir := track.direction_at(int(grid_distance/track.spacing))
		r.position=track.sample_distance(grid_distance)+dir.cross(Vector3.UP)*(grid%3-1)*3.4+Vector3.UP*0.12
		r.heading=atan2(-dir.x,-dir.z)
		r.rotation.y=r.heading
		r.last_index=track.nearest(r.position)
		r.progress=track.distances[r.last_index]-grid*0.01
		racers.append(r)
		if r.player:
			player=r
	camera.position=player.position+Vector3(-9,5,0)
	camera_aim=player.position+Vector3.UP
	finish_celebrated=false
	qa_running_time=0
	traffic_clock=0
	state="race"
	paused=false
	elapsed=0
	countdown=3.5
	intro_name.text=track.display_name
	intro_details.text="%s  •  %.2f km por vuelta  •  1 vuelta  •  %d checkpoints" % [CourseCatalog.DIFFICULTIES[selected_course],track.length_m/1000,track.checkpoint_indices.size()]
	race_intro.show()
	menu.visible=false
	hud.visible=true
	beep(500,0.12)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause_race") and state=="race":
		paused=not paused
		track.set_process(not paused)
	if state=="race" and not paused:
		if event.is_action_pressed("recover"):
			player.reset_to_road()
		if event.is_action_pressed("power") and countdown<=0:
			use_power(player)

func _physics_process(delta: float) -> void:
	if state=="menu":
		var t := Time.get_ticks_msec()*0.0004
		var anchor := showcase.position
		camera.position=anchor+Vector3(5.5+sin(t)*0.3,3.0,-5.3)
		camera.look_at(anchor+Vector3(1.65,1.05,1.5))
		camera.fov=48
		showcase.pilot_model.animate(delta,sin(t)*0.25,0,false)
		return
	if paused:
		center.text="PAUSA\nEsc para continuar"
		return
	var old_count := ceili(countdown)
	if qa_courses:
		qa_running_time+=delta
	race_intro.visible=countdown>0 and not finish_celebrated
	countdown-=delta
	if ceili(countdown)!=old_count and countdown>0:
		beep(600,0.12)
	if countdown<=0 and not player.finished:
		elapsed+=delta
	traffic_clock-=delta
	if countdown<=0 and traffic_clock<=0:
		traffic_clock=0.35
		update_ai_traffic()
	for r in racers:
		r.drive(delta,countdown<=0)
		if r.finished and not finish_order.has(r):
			finish_order.append(r)
			MagicEffects.burst(self,r.position, r.tint,true)
			if r==player and not finish_celebrated:
				finish_celebrated=true
				var place := finish_order.find(player)+1
				var saved := career.record_result(selected_course,place,elapsed)==OK
				CareerInterface.show_result(self,place,saved)
				if selected_course==2 and place<=3:
					cup=CareerInterface.trophy(self,player.position+Vector3.UP*3)
					MagicEffects.burst(self,cup.position,Color("ffce64"),true)
					state="victory"
		if countdown<=0 and not r.finished:
			collect_item(r)
			if not r.player and ai_should_use_power(r,delta):
				use_power(r)
	for a in racers.size():
		for b in range(a+1,racers.size()):
			resolve_kart_contact(racers[a],racers[b])
	for i in range(traps.size()-1,-1,-1):
		var trap: Dictionary=traps[i]
		trap.life-=delta
		for r in racers:
			if r!=trap.owner and not r.finished and r.position.distance_to(trap.node.position)<2 and r.shield<=0:
				apply_power_hit(r,1.3,Color("ff81ad"))
				trap.life=0
		if trap.life<=0:
			trap.node.queue_free()
			traps.remove_at(i)
	var forward := Vector3(-sin(player.heading),0,-cos(player.heading))
	var rear := -1.0 if Input.is_action_pressed("back_view") else 1.0
	var speed_ratio := clampf(absf(player.speed)/32,0,1)
	var grid_view := countdown>0
	var follow_distance := 9.8 if grid_view else 6.8+speed_ratio*0.8
	var follow_height := 4.3 if grid_view else 3.1+speed_ratio*0.25
	var target := player.position-forward*follow_distance*rear+Vector3.UP*follow_height
	camera.position=camera.position.lerp(target,1-exp(-delta*6))
	camera_aim=camera_aim.lerp(player.position+forward*(2.0+speed_ratio)*rear+Vector3.UP*1.1,1-exp(-delta*8))
	var desired := camera.global_transform.looking_at(camera_aim,Vector3.UP).basis.get_rotation_quaternion()
	camera.quaternion=camera.quaternion.slerp(desired,1-exp(-delta*10))
	camera.fov=lerpf(camera.fov,71.0 if grid_view else (78.0 if player.boost>0 else 62.0+speed_ratio*6),delta*3)
	update_hud()
	if state=="victory":
		var t := Time.get_ticks_msec()*0.0004
		camera.position=cup.position+Vector3(6+sin(t)*0.4,3.2,7)
		camera.look_at(cup.position+Vector3(-2.4,1.4,2.5))
		camera.fov=48
	if qa_courses and qa_full_race and qa_running_time>700:
		push_error("Exported full-race QA timed out")
		get_tree().quit(1)
		return
	var qa_ready: bool = racers.all(func(r): return r.finished) if qa_full_race else elapsed>12
	if qa_courses and qa_ready:
		if not racers.all(func(r): return is_instance_valid(r.vehicle_visual.imported) and r.wheels.size()==4 and r.front_wheels.size()==2):
			push_error("Exported GLB vehicles or wheel pivots missing")
			get_tree().quit(1)
			return
		if track.length_m<1500 or racers.size()!=6 or player.progress<100 or (not qa_full_race and player.speed<5):
			push_error("Exported course QA failed")
			get_tree().quit(1)
			return
		print("PASS EXPORTED COURSE ",selected_course+1," length=",track.length_m," progress=",player.progress," speed=",player.speed," jumps=",player.jump_count)
		print("PASS EXPORTED GLB: ",racers.map(func(r): return r.pilot+":"+str(r.wheels.size())+" wheels"))
		if qa_full_race:
			print("PASS EXPORTED FULL RACE ",selected_course+1," laps=",racers.map(func(r): return r.lap)," simulated_seconds=",qa_running_time)
		if selected_course<2:
			select_course(selected_course+1)
			start_race()
			countdown=0
			player.player=false
		else:
			get_tree().quit(0)
	if "--smoke-race" in OS.get_cmdline_user_args() and elapsed>5:
		if player.speed<=0 or racers.size()!=6:
			push_error("Exported race smoke check failed")
			get_tree().quit(1)
			return
		print("PASS: exported race running; speed=",player.speed,"; racers=",racers.size())
		get_tree().quit()

func collect_item(r: MagicKart) -> void:
	if r.item>=0:
		return
	for i in track.boxes.size():
		if track.box_cooldowns[i]<=0 and r.position.distance_to(track.boxes[i].position)<2.5:
			r.item=randi_range(0,4)
			MagicEffects.burst(self,r.position,Color("b78aff"))
			track.box_cooldowns[i]=5
			if r.player:
				beep(1000,0.13)
			break

func ai_should_use_power(r: MagicKart,delta: float) -> bool:
	if r.item<0 or r.finished or r.stun>0:
		return false
	var nearby := false
	var chasing := false
	for other in racers:
		if other==r or other.finished:
			continue
		var distance: float=other.position.distance_to(r.position)
		if distance<16 and other.shield<=0:
			nearby=true
		if distance<20 and other.progress<r.progress:
			chasing=true
	match r.item:
		2: return nearby
		3: return chasing
		1: return r.shield<=0 and (nearby or chasing)
		_: return randf()<delta*0.5

func apply_power_hit(victim: MagicKart,duration: float,color: Color) -> void:
	if victim.finished or victim.shield>0:
		return
	victim.stun=maxf(victim.stun,duration)
	victim.speed*=0.55
	MagicEffects.burst(self,victim.position+Vector3.UP,color)
	if victim.player:
		beep(220,0.16)

func use_power(r: MagicKart) -> void:
	if r.item<0 or r.finished:
		return
	MagicEffects.burst(self,r.position,[Color("31e2e1"),Color("ffe477"),Color("b183ff"),Color("ff81ad"),Color("8bf59c")][r.item])
	match r.item:
		0: r.boost=3
		1: r.shield=6
		2:
			for other in racers:
				if other!=r and other.position.distance_to(r.position)<17 and other.shield<=0:
					apply_power_hit(other,1.5,Color("b183ff"))
		3:
			var flower := Node3D.new()
			add_child(flower)
			flower.position=r.position+Vector3(sin(r.heading),0,cos(r.heading))*3+Vector3.UP*0.2
			for i in 6:
				var a := i*TAU/6
				var petal := KartArt.ball(flower,Vector3(sin(a)*0.65,0,cos(a)*0.65),Vector3(0.7,0.25,1.2),Color("ff64a3"))
				petal.rotation.y=a
			KartArt.ball(flower,Vector3(0,0.1,0),Vector3(0.7,0.4,0.7),Color("ffe585"))
			traps.append({"node":flower,"owner":r,"life":18.0})
		4:
			# A sanctioned short advance, strictly before the next required gate.
			var current := r.last_index
			var gate: int=track.checkpoint_indices[r.checkpoint] if r.checkpoint<track.checkpoint_indices.size() else 0
			var steps := mini(8,maxi(0,posmod(gate-current,track.COUNT)-1))
			var next := (current+steps)%track.COUNT
			r.last_index=next
			r.progress+=steps*track.spacing
			r.reset_to_road()
			r.boost=1.5
	if r.player:
		beep(800,0.2)
	r.item=-1

func update_hud() -> void:
	var order := racers.duplicate()
	order.sort_custom(func(a: MagicKart,b: MagicKart): return a.progress>b.progress)
	var place := finish_order.find(player)+1 if player.finished else order.find(player)+1
	var seconds := int(elapsed)
	hud_labels.rank.text=str(place)
	hud_labels.lap.text="%d / 1" % mini(player.lap,1)
	hud_labels.time.text="%02d:%02d.%02d" % [seconds/60,seconds%60,int(fmod(elapsed,1)*100)]
	hud_labels.speed.text="%03d" % int(absf(player.speed)*4)
	hud_labels.power.text="Busca una caja mágica" if player.item<0 else POWERS[player.item]
	hud_labels.power_hint.text="Poder disponible en el circuito" if player.item<0 else "¡Listo! Pulsa E para activar"
	hud_labels.drift.text="IMPULSO" if player.boost>0 else "●".repeat(clampi(int(player.drift_charge*4),0,5))+"○".repeat(5-clampi(int(player.drift_charge*4),0,5))
	status.text="%d / 6    |    VUELTA %d / 1    |    %02d:%02d.%02d" % [place,mini(player.lap,1),seconds/60,seconds%60,int(fmod(elapsed,1)*100)]
	var power: String = "Busca una caja mágica" if player.item<0 else "[E] "+POWERS[player.item]
	info.text="%03d km/h    ·    %s\nESPACIO: derrape    Q: mirar atrás    R: recuperar    ESC: pausa" % [int(absf(player.speed)*4),power]
	center.text=str(ceili(countdown)) if countdown>0 else ("¡VAMOS!" if countdown> -1 else "")
	if player.finished:
		center.text="¡META!  PUESTO %d\n%02d:%02d.%02d" % [place,seconds/60,seconds%60,int(fmod(elapsed,1)*100)]
	if result_panel.visible:
		center.text=""
	map.queue_redraw()

func draw_map() -> void:
	map.draw_circle(Vector2.ZERO,104,Color(0.025,0.12,0.16,0.94))
	map.draw_arc(Vector2.ZERO,104,0,TAU,64,Color("2f777e"),2,true)
	var path := PackedVector2Array()
	for p in track.points:
		path.append(map_point(p))
	path.append(path[0])
	map.draw_polyline(path,Color("43838a"),9,true)
	map.draw_polyline(path,Color("f2deaa"),3,true)
	if not track.alternate.is_empty():
		var branch := PackedVector2Array()
		for p in track.alternate:
			branch.append(map_point(p))
		map.draw_polyline(branch,Color("8adbd3"),2,true)
	for r in racers:
		if r.player:
			map.draw_circle(map_point(r.position),7,Color.WHITE)
		map.draw_circle(map_point(r.position),5 if r.player else 3,r.tint)

func map_point(p: Vector3) -> Vector2:
	return (Vector2(p.x,p.z)-track.map_center)*track.map_scale

func update_ai_traffic() -> void:
	for r in racers:
		if r.player or r.finished:
			continue
		var index := track.nearest(r.position)
		var side := track.direction_at(index).cross(Vector3.UP)
		var bend := track.direction_at(index).angle_to(track.direction_at((index+8)%track.COUNT))
		var preferred: float=(PILOTS.find(r.pilot)%3-1)*3.4
		var candidates: Array[float]=[preferred,0,-3.4,3.4]
		var blocked := false
		var nearest_gap := 100.0
		for other in racers:
			if other==r or other.finished:
				continue
			var gap := other.progress-r.progress
			if gap>0 and gap<16 and absf((other.position-r.position).dot(side))<2.7:
				blocked=true
				nearest_gap=minf(nearest_gap,gap)
		r.traffic_throttle=1
		if blocked:
			var found := false
			for candidate in candidates:
				var free := true
				for other in racers:
					if other==r:
						continue
					var gap := other.progress-r.progress
					var lateral := (other.position-track.points[index]).dot(side)
					if gap> -7 and gap<19 and absf(lateral-candidate)<2.8:
						free=false
				if free:
					r.target_lane=candidate
					found=true
					break
			if not found:
				r.traffic_throttle=clampf((nearest_gap-3)/10,0.48,1)
		else:
			r.target_lane=preferred
		if bend>0.55:
			r.target_lane*=0.65

func kart_overlap(a: MagicKart,b: MagicKart) -> Vector3:
	if absf(a.position.y-b.position.y)>1.1:
		return Vector3.ZERO
	var delta := b.position-a.position
	delta.y=0
	if delta.length_squared()>25:
		return Vector3.ZERO
	var ax := Vector3(cos(a.heading),0,-sin(a.heading))
	var az := Vector3(-sin(a.heading),0,-cos(a.heading))
	var bx := Vector3(cos(b.heading),0,-sin(b.heading))
	var bz := Vector3(-sin(b.heading),0,-cos(b.heading))
	var penetration := INF
	var normal := Vector3.ZERO
	for axis in [ax,az,bx,bz]:
		var ra: float=a.collision_half_extents.x*absf(ax.dot(axis))+a.collision_half_extents.y*absf(az.dot(axis))
		var rb: float=b.collision_half_extents.x*absf(bx.dot(axis))+b.collision_half_extents.y*absf(bz.dot(axis))
		var overlap: float=ra+rb-absf(delta.dot(axis))
		if overlap<=0:
			return Vector3.ZERO
		if overlap<penetration:
			penetration=overlap
			normal=axis*(1 if delta.dot(axis)>=0 else -1)
	return normal*penetration

func resolve_kart_contact(a: MagicKart,b: MagicKart) -> void:
	var push := kart_overlap(a,b)*0.5
	if push.length_squared()<0.0000001:
		return
	a.position-=push
	b.position+=push
	if countdown<=0 and not a.finished and not b.finished and a.contact_cooldown<=0 and b.contact_cooldown<=0:
		var normal := push.normalized()
		var forward_a := Vector3(-sin(a.heading),0,-cos(a.heading))
		var forward_b := Vector3(-sin(b.heading),0,-cos(b.heading))
		var closing := (forward_a*a.speed-forward_b*b.speed).dot(normal)
		if closing>0.5:
			var impulse := minf(closing*0.45,6.0)
			if a.shield<=0:
				a.speed-=impulse*forward_a.dot(normal)
				a.speed*=0.94
			if b.shield<=0:
				b.speed+=impulse*forward_b.dot(normal)
				b.speed*=0.94
			a.contact_cooldown=0.4
			b.contact_cooldown=0.4
			MagicEffects.burst(self,(a.position+b.position)*0.5+Vector3.UP,Color("ffe477"))
	a.vehicle_visual.settle_wheels(track,track.nearest(a.position),a.airborne)
	b.vehicle_visual.settle_wheels(track,track.nearest(b.position),b.airborne)

func beep(frequency: float, duration: float) -> void:
	var wav := AudioStreamWAV.new()
	wav.format=AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate=22050
	var data := PackedByteArray()
	for i in int(22050*duration):
		var value := int(sin(TAU*frequency*i/22050.0)*6000*(1.0-float(i)/(22050*duration)))
		data.append(value & 255)
		data.append((value >> 8) & 255)
	wav.data=data
	sound.stream=wav
	sound.play()
