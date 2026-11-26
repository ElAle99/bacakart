class_name CourseCatalog
extends RefCounted

const SCENES := ["res://scenes/courses/fort.tscn","res://scenes/courses/town.tscn","res://scenes/courses/lagoon.tscn"]
const NAMES := ["Vuelta al Fuerte de San Felipe","Gran Premio de San Joaquín","Muelle Mágico de la Laguna"]
const DIFFICULTIES := ["FÁCIL", "INTERMEDIA", "AVANZADA"]
const DESCRIPTIONS := ["Murallas, jardines y grandes curvas.\nAprende a dominar el kart junto al fuerte.","Plazas, comercios y curvas técnicas.\nElige la avenida o el desvío del mercado.","Puentes sobre la laguna, rampas y turbo.\nUna final entre portales y siete colores."]

static func anchors(id: int) -> PackedVector3Array:
	var xy: Array
	match id:
		0:
			xy=[Vector2(0,0),Vector2(220,0),Vector2(315,-35),Vector2(345,-130),Vector2(300,-220),Vector2(190,-245),Vector2(90,-210),Vector2(-50,-240),Vector2(-190,-180),Vector2(-245,-70),Vector2(-225,55),Vector2(-125,125),Vector2(-35,100)]
		1:
			xy=[Vector2(50,0),Vector2(200,0),Vector2(265,-45),Vector2(270,-150),Vector2(170,-180),Vector2(100,-120),Vector2(20,-160),Vector2(-10,-260),Vector2(-150,-285),Vector2(-240,-210),Vector2(-245,-105),Vector2(-150,-70),Vector2(-90,10),Vector2(-155,110),Vector2(-100,205),Vector2(70,210),Vector2(145,150),Vector2(125,80),Vector2(45,65),Vector2(-15,35),Vector2(0,0)]
		_:
			xy=[Vector2(50,0),Vector2(220,0),Vector2(320,-80),Vector2(340,-210),Vector2(290,-320),Vector2(150,-340),Vector2(50,-280),Vector2(-70,-315),Vector2(-210,-260),Vector2(-280,-140),Vector2(-255,0),Vector2(-340,115),Vector2(-265,220),Vector2(-80,245),Vector2(40,190),Vector2(145,155),Vector2(190,90),Vector2(110,55),Vector2(45,65),Vector2(-15,35),Vector2(0,0)]
	var result := PackedVector3Array()
	for p: Vector2 in xy:
		result.append(Vector3(p.x,0,p.y))
	return result
