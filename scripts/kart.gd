class_name MagicKart
extends Node3D

var pilot := "KAI"
var tint := Color("ff8539")
var player := false
var speed := 0.0
var heading := PI/2
var velocity := Vector3.ZERO
var progress := 0.0
var last_index := 0
var lap := 1
var checkpoint := 1
var item := -1
var boost := 0.0
var shield := 0.0
var stun := 0.0
var finished := false
var drift_charge := 0.0
var body: Node3D
var wheels: Array[Node3D] = []
var front_wheels: Array[Node3D] = []
var pilot_model: PilotModel
var exhausts: Array[MeshInstance3D] = []
var bubble: MeshInstance3D
var dust: GPUParticles3D
var track: LagoonTrack
var lane := 0.0
var vertical_speed := 0.0
var airborne := false
var jump_count := 0
var max_road_error := 0.0
var rejected_steps := 0
var driving_frames := 0
var offroad_frames := 0
var vehicle_visual: VehicleVisual
var collision_half_extents := Vector2(1.22,1.83)
var pace_bias := 0.0
var target_lane := 0.0
var traffic_throttle := 1.0
var contact_cooldown := 0.0

func _ready() -> void:
	vehicle_visual=VehicleVisual.new()
	body=vehicle_visual
	add_child(vehicle_visual)
	vehicle_visual.configure(pilot)
	wheels.assign(vehicle_visual.spins)
	front_wheels.assign(vehicle_visual.steering)
	pilot_model=PilotModel.new()
	body.add_child(pilot_model)
	pilot_model.build(pilot,tint,false)
	pilot_model.position=vehicle_visual.seat_offset
	var name_label := KartArt.label(self,pilot,Vector3(0,2.7,0),36)
	name_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	bubble = KartArt.ball(self,Vector3(0,1,0),Vector3(3,3,3),Color(0.2,0.9,1,0.25))
	var mat := KartArt.material(Color(0.2,0.9,1,0.22))
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bubble.material_override = mat
	bubble.visible = false
	dust = GPUParticles3D.new()
	add_child(dust)
	dust.position = Vector3(0,0.3,0.9)
	dust.amount = 24
	dust.lifetime = 0.45
	var particle := ParticleProcessMaterial.new()
	particle.direction = Vector3(0,1,0)
	particle.spread = 60
	particle.initial_velocity_min = 0.4
	particle.initial_velocity_max = 2
	particle.gravity = Vector3(0,-0.5,0)
	particle.scale_min = 0.1
	particle.scale_max = 0.25
	particle.color = Color("84ece3")
	dust.process_material = particle
	var particle_mesh := SphereMesh.new()
	particle_mesh.radius=0.13
	particle_mesh.height=0.26
	particle_mesh.radial_segments=8
	particle_mesh.rings=4
	var sparks_mat := KartArt.material(Color.WHITE).duplicate() as StandardMaterial3D
	sparks_mat.vertex_color_use_as_albedo=true
	sparks_mat.emission_enabled=true
	sparks_mat.emission=Color("74dbe5")
	sparks_mat.emission_energy_multiplier=0.6
	particle_mesh.material=sparks_mat
	dust.draw_pass_1 = particle_mesh
	dust.emitting = false
	for offset in [0.0]:
		var flame := KartArt.ball(body,vehicle_visual.exhaust_position+Vector3(offset,0,0),Vector3(0.18,0.18,0.65),Color("55e8ff"))
		flame.material_override=KartArt.material(Color("30dcff"),3)
		flame.visible=false
		exhausts.append(flame)

func drive(delta: float, active: bool) -> void:
	var was_airborne := airborne
	boost = maxf(0,boost-delta)
	shield = maxf(0,shield-delta)
	contact_cooldown=maxf(0,contact_cooldown-delta)
	stun = maxf(0,stun-delta)
	bubble.visible = shield > 0
	var index := track.nearest(position)
	var steer := 0.0
	var throttle := 0.0
	var brake := false
	var drifting := false
	if active and not finished:
		if player:
			throttle = Input.get_action_strength("accelerate") - Input.get_action_strength("brake")
			steer = Input.get_action_strength("left") - Input.get_action_strength("right")
			brake = Input.is_action_pressed("brake") and speed > 1
			drifting = Input.is_action_pressed("drift") and absf(steer)>0.1 and speed>9
		else:
			lane=move_toward(lane,target_lane,delta*1.8)
			var ahead := 10.0+absf(speed)*0.24
			var target := track.sample_distance(track.distances[index]+ahead)
			var target_index := posmod(index+roundi(ahead/track.spacing),track.COUNT)
			target += track.direction_at(target_index).cross(Vector3.UP)*lane
			var direction := target-position
			var desired := atan2(-direction.x,-direction.z)
			steer = clampf(angle_difference(heading,desired)*2.2,-1,1)
			var bend := track.direction_at(index).angle_to(track.direction_at(posmod(index+8,track.COUNT)))
			throttle=minf(clampf(1.0-bend*0.4,0.72,1.0),traffic_throttle)
	if stun>0:
		throttle=0
		speed=move_toward(speed,0,delta*25)
	# Ventaja inferior al 1 %; los rivales mantienen un ritmo muy similar.
	var max_speed := 26.0+track.course_id*1.3+(0.2 if player else pace_bias*0.2)
	if boost>0:
		max_speed=35
		if player:
			throttle=1
	var sample := track.road_sample(position,index)
	var offroad: bool = sample.distance > sample.width/2
	if offroad:
		max_speed=12
	if throttle > 0:
		speed=move_toward(speed,max_speed*throttle,delta*12)
	elif throttle < 0:
		speed=move_toward(speed,-8,delta*(25 if brake else 9))
	else:
		speed=move_toward(speed,0,delta*5)
	var turn_rate := (1.6 if not drifting else 2.2)*clampf(absf(speed)/9,0,1)
	heading += steer*turn_rate*delta*signf(speed)
	var forward := Vector3(-sin(heading),0,-cos(heading))
	velocity=velocity.lerp(forward*speed,1-exp(-delta*(3.0 if drifting else 12.0)))
	position += velocity*delta
	var next_index := track.nearest(position)
	var road := track.road_sample(position,next_index)
	var step := posmod(next_index-index,track.COUNT)
	if step>track.COUNT/2:
		step-=track.COUNT
	if not airborne and absf(speed)>12 and step>0 and step<5:
		for crest in track.jump_indices:
			var distance_to_crest := posmod(crest-index,track.COUNT)
			if distance_to_crest>0 and distance_to_crest<=step:
				vertical_speed=7.5
				airborne=true
				jump_count+=1
	if airborne:
		vertical_speed-=20*delta
		position.y+=vertical_speed*delta
		if position.y<=road.height+0.12:
			position.y=road.height+0.12
			vertical_speed=0
			airborne=false
	else:
		position.y=road.height+0.12
	# Guardrails are visible at the shoulder. Keep the arcade collision there,
	# rather than introducing invisible walls across the racing surface.
	var away := Vector3(position.x-road.center.x,0,position.z-road.center.z).normalized()
	var car_right := Vector3(cos(heading),0,-sin(heading))
	var projected_half := collision_half_extents.x*absf(away.dot(car_right))+collision_half_extents.y*absf(away.dot(forward))
	var center_limit: float=road.width/2-projected_half+0.08
	if road.distance>center_limit:
		position.x=road.center.x+away.x*center_limit
		position.z=road.center.z+away.z*center_limit
		speed=move_toward(speed,0,delta*12)
	for obstacle in track.obstacles:
		if not airborne:
			resolve_obstacle(obstacle,forward)
	for turbo in track.turbo_indices:
		if absi(next_index-turbo)<=1 and road.distance<road.width/2-0.5:
			boost=maxf(boost,1.8)
	rotation.y=heading
	var road_slope := (track.points[(next_index+1)%track.COUNT].y-track.points[next_index].y)/track.spacing
	if was_airborne and not airborne:
		body.rotation.x=atan(road_slope)
	else:
		body.rotation.x=lerpf(body.rotation.x,atan(vertical_speed/maxf(absf(speed),1)) if airborne else atan(road_slope),1-exp(-delta*8))
	body.rotation.z=lerpf(body.rotation.z,-steer*speed*0.001,delta*8)
	pilot_model.rotation.z=lerpf(pilot_model.rotation.z,-steer*speed*0.003,delta*8)
	for wheel in wheels:
		var radius: float=vehicle_visual.wheel_data[wheels.find(wheel)].radius
		wheel.rotate_x(-speed*delta/radius)
	for wheel in front_wheels:
		wheel.rotation.y=lerpf(wheel.rotation.y,steer*0.35,1-exp(-delta*10))
	vehicle_visual.settle_wheels(track,next_index,airborne)
	pilot_model.animate(delta,steer,speed,finished)
	for flame in exhausts:
		flame.visible=boost>0 or (throttle>0 and speed>4)
		flame.scale.z=(1.8 if boost>0 else 0.4)*(0.85+randf()*0.3)
	if drifting:
		drift_charge += delta
	elif drift_charge>0:
		if drift_charge>0.7:
			boost=maxf(boost,minf(drift_charge,2))
		drift_charge=0
	dust.emitting = drifting or boost>0 or (offroad and absf(speed)>3)
	var sparks := dust.process_material as ParticleProcessMaterial
	sparks.color=Color("ffc965") if drifting else (Color("59efff") if boost>0 else Color("d7b67c"))
	max_road_error=maxf(max_road_error,float(road.distance))
	if active and not finished:
		driving_frames+=1
		if road.distance>road.width/2:
			offroad_frames+=1
		update_race_progress(next_index,delta,road.distance<=road.width/2+1.3)
	elif not active:
		last_index=next_index

func resolve_obstacle(obstacle: Dictionary, forward: Vector3) -> bool:
	var right := Vector3(cos(heading),0,-sin(heading))
	var delta: Vector3=obstacle.position-position
	delta.y=0
	var local := Vector2(delta.dot(right),delta.dot(forward))
	var closest := Vector2(clampf(local.x,-collision_half_extents.x,collision_half_extents.x),clampf(local.y,-collision_half_extents.y,collision_half_extents.y))
	var separation := local-closest
	var radius: float=obstacle.radius+0.05
	if separation.length()>=radius-0.001:
		return false
	var correction := Vector2.ZERO
	if separation.length_squared()>0.000001:
		correction=-separation.normalized()*(radius-separation.length())
	else:
		var dx := collision_half_extents.x+radius-absf(local.x)
		var dz := collision_half_extents.y+radius-absf(local.y)
		if dx<dz:
			correction.x=-dx*(1 if local.x>=0 else -1)
		else:
			correction.y=-dz*(1 if local.y>=0 else -1)
	position+=right*correction.x+forward*correction.y
	speed*=0.8
	return true

func update_race_progress(index: int, delta: float, on_road: bool) -> void:
	var advance := posmod(index-last_index,track.COUNT)
	if advance>track.COUNT/2:
		advance-=track.COUNT
	var allowed := maxi(2,ceili(absf(speed)*delta/track.spacing)+2)
	if not on_road or absi(advance)>allowed:
		rejected_steps+=1
		return
	if advance>0:
		var gate: int=track.checkpoint_indices[checkpoint] if checkpoint<track.checkpoint_indices.size() else 0
		var to_gate := posmod(gate-last_index,track.COUNT)
		if to_gate>0 and to_gate<=advance:
			if gate==0:
				lap+=1
				checkpoint=1
				if lap>1:
					finished=true
			else:
				checkpoint+=1
	progress+=advance*track.spacing
	last_index=index

func reset_to_road() -> void:
	var i := last_index
	position=track.points[i]+Vector3.UP*0.12
	var dir := track.direction_at(i)
	heading=atan2(-dir.x,-dir.z)
	speed=0
	velocity=Vector3.ZERO
	airborne=false
	vertical_speed=0
