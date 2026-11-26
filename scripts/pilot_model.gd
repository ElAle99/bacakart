class_name PilotModel
extends Node3D

var head: Node3D
var left_arm: Node3D
var right_arm: Node3D
var clock := 0.0
var hand_reach := 0.49

func build(pilot: String, color: Color, include_steering: bool = true) -> void:
	hand_reach=0.49 if include_steering else 0.70
	var skin := Color("eab17e")
	var hair := Color("432b29")
	if pilot=="TUKO":
		skin=Color("2bc9b3")
	if pilot=="NEREA":
		hair=Color("15566e")
	if pilot=="LILA":
		hair=Color("7135a4")
	KartArt.ball(self,Vector3(0,1.12,0.15),Vector3(0.68,0.7,0.52),color.darkened(0.18))
	KartArt.ball(self,Vector3(0,1.17,-0.12),Vector3(0.4,0.42,0.15),Color("f6e2b5"))
	for x in [-0.23,0.23]:
		Sculpt.tube(self,Vector3(x,0.94,0.13),Vector3(x,0.72,-0.4),0.14,color.darkened(0.3))
		KartArt.ball(self,Vector3(x,0.67,-0.51),Vector3(0.28,0.18,0.4),Color("2b3648"))
	head=Node3D.new()
	add_child(head)
	head.position=Vector3(0,1.65,0.05)
	KartArt.ball(head,Vector3.ZERO,Vector3(0.83,0.86,0.76),skin)
	for x in [-0.42,0.42]:
		KartArt.ball(head,Vector3(x,0,0),Vector3(0.2,0.29,0.18),skin)
	for x in [-0.18,0.18]:
		KartArt.ball(head,Vector3(x,0.05,-0.335),Vector3(0.25,0.3,0.12),Color("fff8e5"))
		KartArt.ball(head,Vector3(x,0.04,-0.395),Vector3(0.13,0.19,0.055),Color("243142"))
		KartArt.ball(head,Vector3(x-0.025,0.09,-0.425),Vector3(0.04,0.05,0.025),Color.WHITE)
		Sculpt.tube(head,Vector3(x-0.09,0.25,-0.34),Vector3(x+0.09,0.27,-0.34),0.027,hair)
	KartArt.ball(head,Vector3(0,-0.05,-0.41),Vector3(0.13,0.15,0.15),skin.lightened(0.05))
	KartArt.ball(head,Vector3(0,-0.2,-0.34),Vector3(0.23,0.08,0.045),Color("973e42"))
	KartArt.ball(head,Vector3(0,0.3,0.08),Vector3(0.88,0.42,0.8),hair)
	for i in 5:
		KartArt.ball(head,Vector3((i-2)*0.14,0.27,-0.24),Vector3(0.28,0.28+(i%2)*0.09,0.32),hair)
	match pilot:
		"KAI":
			KartArt.cylinder(head,Vector3(0,0.4,0),0.58,0.055,Color("d9b578"))
			KartArt.ball(head,Vector3(0,0.52,0.02),Vector3(0.75,0.38,0.69),Color("d9b578"))
			KartArt.cylinder(head,Vector3(0,0.46,0.02),0.38,0.07,Color("704c39"))
		"LILA":
			for x in [-0.42,0.42]:
				KartArt.ball(head,Vector3(x,0.34,0.18),Vector3.ONE*0.46,hair)
				var rim := Sculpt.torus(head,Vector3(x*0.5,0.35,-0.29),0.12,0.17,Color("d4beed"))
				rim.rotation.x=PI/2
		"TUKO":
			KartArt.ball(head,Vector3(0,-0.09,-0.37),Vector3(0.75,0.4,0.46),skin)
			for i in 4:
				var fin := KartArt.cylinder(head,Vector3(0,0.52-i*0.06,i*0.16),0.17,0.4,Color("ffc64f"),0)
				fin.rotation.x=-0.4
		"BUBI":
			for x in [-0.21,0.21]:
				var goggle := Sculpt.torus(head,Vector3(x,0.35,-0.3),0.12,0.18,Color("b9c5ce"))
				goggle.rotation.x=PI/2
				KartArt.ball(head,Vector3(x,0.35,-0.3),Vector3(0.24,0.24,0.09),Color("4cc6d5"))
		"NEREA":
			KartArt.ball(head,Vector3(0,0,0.42),Vector3(0.65,1.05,0.5),hair)
			for x in [-0.43,0.43]:
				var fin := KartArt.cylinder(head,Vector3(x,0.12,0.05),0.18,0.4,Color("75dee3"),0)
				fin.rotation.z=signf(x)*-1.0
		"ROKO":
			for i in 5:
				var spike := KartArt.cylinder(head,Vector3((i-2)*0.16,0.48,0.03),0.15,0.43+(i%2)*0.12,color,0)
				spike.rotation.z=(i-2)*-0.25
	left_arm=arm(-1,color,skin)
	right_arm=arm(1,color,skin)
	if include_steering:
		var wheel := Sculpt.torus(self,Vector3(0,1.11,-0.53),0.19,0.24,Color("182a38"))
		wheel.rotation.x=0.65

func arm(side: float, color: Color, skin: Color) -> Node3D:
	var n := Node3D.new()
	add_child(n)
	n.position=Vector3(side*0.33,1.28,0.02)
	Sculpt.tube(n,Vector3.ZERO,Vector3(side*0.04,-0.12,-0.25),0.12,color)
	Sculpt.tube(n,Vector3(side*0.04,-0.12,-0.25),Vector3(-side*0.05,-0.17,-hand_reach),0.095,skin)
	KartArt.ball(n,Vector3(-side*0.05,-0.17,-hand_reach),Vector3(0.22,0.2,0.2),Color("5e4038"))
	return n

func animate(delta: float, steer: float, speed: float, finished: bool) -> void:
	clock+=delta
	head.rotation.z=lerpf(head.rotation.z,-steer*0.14+sin(clock*3)*0.025,1-exp(-delta*7))
	head.position.y=1.65+sin(clock*8)*minf(absf(speed)*0.001,0.025)
	left_arm.rotation.x=lerpf(left_arm.rotation.x,-0.2*steer,delta*8)
	right_arm.rotation.x=lerpf(right_arm.rotation.x,0.2*steer,delta*8)
	if finished:
		left_arm.rotation.z=sin(clock*8)*0.25-2.2
