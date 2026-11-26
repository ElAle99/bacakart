class_name CareerInterface
extends RefCounted

static func build(game: Node) -> void:
	game.course_picker=RaceInterface.panel(game.menu,Vector2(515,36),Vector2(731,650),Color(0.025,0.12,0.16,0.99),24)
	RaceInterface.label(game.course_picker,"COPA BACAKART MÁGICO",27,Vector2(26,20),RaceInterface.GOLD)
	RaceInterface.label(game.course_picker,"Termina en el podio para abrir el siguiente circuito.",17,Vector2(26,62))
	for i in 3:
		var index := i
		var b := RaceInterface.button(game.course_picker,"",Vector2(26,108+i*144),Vector2(679,126),Color("185665"),func(): game.select_course(index))
		b.add_theme_font_size_override("font_size",19)
		game.course_buttons.append(b)
	RaceInterface.button(game.course_picker,"VOLVER",Vector2(26,568),Vector2(270,46),RaceInterface.TEAL,func(): game.course_picker.hide())
	game.course_picker.hide()
	game.course_caption=RaceInterface.label(game.menu,"",16,Vector2(76,432))
	game.course_caption.size=Vector2(365,42)
	game.course_caption.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	game.result_panel=RaceInterface.panel(game.hud,Vector2(266,139),Vector2(748,425),Color(0.025,0.12,0.16,0.97),24)
	game.result_title=RaceInterface.label(game.result_panel,"¡META!",37,Vector2(30,25),RaceInterface.GOLD)
	game.result_body=RaceInterface.label(game.result_panel,"",22,Vector2(30,86))
	game.result_body.size=Vector2(688,210)
	game.result_body.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	RaceInterface.button(game.result_panel,"CIRCUITOS",Vector2(30,336),Vector2(215,53),RaceInterface.GOLD,func(): game.show_menu(); game.course_picker.show())
	RaceInterface.button(game.result_panel,"REPETIR",Vector2(263,336),Vector2(215,53),RaceInterface.TEAL,game.start_race)
	RaceInterface.button(game.result_panel,"MENÚ",Vector2(496,336),Vector2(215,53),Color("195563"),game.show_menu)
	game.result_panel.hide()
	game.race_intro=RaceInterface.panel(game.hud,Vector2(319,137),Vector2(643,84),Color(0.025,0.12,0.16,0.96),16)
	game.intro_name=RaceInterface.label(game.race_intro,"",25,Vector2(22,9),RaceInterface.GOLD)
	game.intro_details=RaceInterface.label(game.race_intro,"",16,Vector2(22,50))
	RaceInterface.label(game.hud,"",1,Vector2.ZERO)
	refresh(game)

static func refresh(game: Node) -> void:
	for i in 3:
		var open: bool=i<game.career.unlocked
		game.course_buttons[i].disabled=not open
		var record := ""
		if game.career.best_times[i]>0:
			record="  •  Récord %s" % time_text(game.career.best_times[i])
		game.course_buttons[i].text="%02d   %s\n%s  •  %s%s\n%s" % [i+1,CourseCatalog.NAMES[i],CourseCatalog.DIFFICULTIES[i],"DESBLOQUEADO" if open else "BLOQUEADO: podio en nivel %d" % i,record,CourseCatalog.DESCRIPTIONS[i]]
	game.course_caption.text="%02d  %s   ›" % [game.selected_course+1,CourseCatalog.NAMES[game.selected_course]]

static func time_text(seconds: float) -> String:
	return "%02d:%02d.%02d" % [int(seconds)/60,int(seconds)%60,int(fmod(seconds,1)*100)]

static func show_result(game: Node, place: int, saved: bool) -> void:
	var cup: bool=game.selected_course==2 and place<=3
	game.result_title.text="¡COPA BACAKART MÁGICO!" if cup else "¡CARRERA COMPLETADA!"
	var unlock := ""
	if place<=3:
		unlock="¡Nivel %d desbloqueado!" % (game.selected_course+2) if game.selected_course<2 else "¡Ganaste la copa de los tres circuitos!"
	else:
		unlock="Termina entre los tres primeros para avanzar."
	game.result_body.text="%s\nPuesto %d / 6   •   %s\n\n%s\n%s" % [game.track.display_name,place,time_text(game.elapsed),unlock,"Progreso guardado automáticamente." if saved else "No se pudo guardar. El progreso sigue en esta sesión."]
	game.result_panel.show()
	game.race_intro.hide()
	refresh(game)
	if cup:
		game.result_panel.position=Vector2(24,145)
		game.result_panel.size=Vector2(748,425)

static func trophy(parent: Node3D,p: Vector3) -> Node3D:
	var root := Node3D.new()
	root.name="BacaKartChampionshipCup"
	parent.add_child(root)
	root.position=p
	var gold := Color("efbd50")
	var pedestal := KartArt.cylinder(root,Vector3(0,0.2,0),1.3,0.4,Color("164a58"))
	pedestal.mesh.radial_segments=32
	KartArt.cylinder(root,Vector3(0,0.5,0),0.9,0.2,gold)
	KartArt.cylinder(root,Vector3(0,1.1,0),0.27,1,gold)
	var bowl := KartArt.cylinder(root,Vector3(0,2,0),0.35,1.5,gold,1.25)
	bowl.mesh.radial_segments=40
	bowl.material_override=Sculpt.paint(gold,0.75,0.2)
	var rim := Sculpt.torus(root,Vector3(0,2.76,0),1.18,1.3,gold)
	rim.material_override=Sculpt.paint(gold,0.75,0.2)
	for x in [-1.18,1.18]:
		var handle := Sculpt.torus(root,Vector3(x,2.2,0),0.45,0.57,gold)
		handle.rotation.x=PI/2
		handle.material_override=Sculpt.paint(gold,0.75,0.2)
	var label := KartArt.label(root,"COPA\nBACAKART",Vector3(0,0.25,1.15),52)
	label.pixel_size=0.005
	return root
