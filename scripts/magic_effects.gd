class_name MagicEffects
extends RefCounted

static func burst(parent: Node3D,pos: Vector3,color: Color,confetti: bool = false) -> void:
	var fx := GPUParticles3D.new()
	parent.add_child(fx)
	fx.position=pos+Vector3.UP
	fx.amount=90 if confetti else 34
	fx.lifetime=2.2 if confetti else 0.8
	fx.one_shot=true
	fx.explosiveness=0.95
	fx.visibility_aabb=AABB(Vector3(-10,-5,-10),Vector3(20,18,20))
	var process := ParticleProcessMaterial.new()
	process.direction=Vector3.UP
	process.spread=85 if confetti else 160
	process.initial_velocity_min=4
	process.initial_velocity_max=10 if confetti else 6
	process.gravity=Vector3(0,-5,0)
	process.angular_velocity_min=-180
	process.angular_velocity_max=180
	process.scale_min=0.6
	process.scale_max=1.3
	var gradient := Gradient.new()
	gradient.colors=PackedColorArray([color,Color("ffe291"),Color("f681a1"),Color("7de8db")]) if confetti else PackedColorArray([color,color.lightened(0.4),Color(color,0)])
	var gradient_texture := GradientTexture1D.new()
	gradient_texture.gradient=gradient
	process.color_initial_ramp=gradient_texture
	fx.process_material=process
	var shape := BoxMesh.new()
	shape.size=Vector3(0.13,0.035,0.2) if confetti else Vector3.ONE*0.1
	shape.material=KartArt.material(color,0.7)
	fx.draw_pass_1=shape
	fx.emitting=true
	fx.finished.connect(fx.queue_free)
	if not confetti:
		var ring := Sculpt.torus(parent,pos+Vector3.UP*0.15,0.75,0.83,color)
		ring.material_override=KartArt.material(color,1.5)
		var tween := parent.create_tween()
		tween.tween_property(ring,"scale",Vector3(5,1,5),0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_callback(ring.queue_free)
