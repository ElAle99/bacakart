class_name RaceInterface
extends RefCounted

const INK := Color("092e3b")
const CREAM := Color("fff1d1")
const TEAL := Color("20c9bf")
const GOLD := Color("ffcc66")

static func panel(parent: Node,pos: Vector2,size: Vector2,color: Color,radius: int = 20) -> Panel:
	var n := Panel.new()
	n.position=pos
	n.size=size
	n.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color=color
	style.set_corner_radius_all(radius)
	style.border_color=Color(1,1,1,0.12)
	style.set_border_width_all(1)
	style.shadow_color=Color(0,0.04,0.06,0.22)
	style.shadow_size=10
	n.add_theme_stylebox_override("panel",style)
	parent.add_child(n)
	return n

static func label(parent: Node,words: String,size: int,pos: Vector2,color: Color = CREAM) -> Label:
	var n := Label.new()
	n.text=words
	n.position=pos
	n.add_theme_font_size_override("font_size",size)
	n.add_theme_color_override("font_color",color)
	parent.add_child(n)
	return n

static func button(parent: Node,words: String,pos: Vector2,size: Vector2,color: Color,callback: Callable) -> Button:
	var b := Button.new()
	b.text=words
	b.position=pos
	b.size=size
	b.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	b.add_theme_font_size_override("font_size",21)
	for state in ["normal","hover","pressed","focus"]:
		var s := StyleBoxFlat.new()
		s.bg_color=color.lightened(0.14) if state=="hover" else color
		if state=="pressed":
			s.bg_color=color.darkened(0.14)
		s.set_corner_radius_all(12)
		s.border_color=Color(1,1,1,0.3) if state=="focus" else color.lightened(0.15)
		s.set_border_width_all(2)
		b.add_theme_stylebox_override(state,s)
	b.add_theme_color_override("font_color",INK if color.get_luminance()>0.45 else CREAM)
	b.add_theme_color_override("font_hover_color",INK if color.get_luminance()>0.45 else Color.WHITE)
	parent.add_child(b)
	b.pressed.connect(callback)
	return b

static func build(game: Node) -> void:
	game.ui=CanvasLayer.new()
	game.add_child(game.ui)
	game.menu=Control.new()
	game.ui.add_child(game.menu)
	panel(game.menu,Vector2(28,28),Vector2(460,664),Color(0.025,0.12,0.16,0.96),26)
	panel(game.menu,Vector2(58,55),Vector2(180,28),TEAL,7)
	label(game.menu,"LAGUNA DE BACALAR",13,Vector2(70,59),INK)
	label(game.menu,"BacaKart",66,Vector2(55,91))
	label(game.menu,"M Á G I C O",31,Vector2(59,167),GOLD)
	label(game.menu,"Tu próxima aventura está en la laguna.",18,Vector2(60,220),Color("acc6c8"))
	label(game.menu,"ELIGE TU PILOTO",14,Vector2(60,269),TEAL)
	game.selection=OptionButton.new()
	game.selection.visible=false
	game.menu.add_child(game.selection)
	for i in 6:
		game.selection.add_item(game.PILOTS[i])
		var index := i
		button(game.menu,game.PILOTS[i],Vector2(60+(i%3)*133,301+int(i/3)*53),Vector2(122,44),game.COLORS[i],func(): game.select_pilot(index))
	panel(game.menu,Vector2(60,422),Vector2(396,68),Color("16404b"),12)
	var choose := button(game.menu,"",Vector2(60,422),Vector2(396,68),Color("16404b"),func(): game.help.hide(); game.course_picker.visible=not game.course_picker.visible; CareerInterface.refresh(game))
	choose.tooltip_text="Seleccionar circuito"
	button(game.menu,"¡VAMOS A CORRER!   ›",Vector2(60,513),Vector2(396,60),GOLD,game.start_race)
	button(game.menu,"CONTROLES",Vector2(60,588),Vector2(190,42),Color("195563"),func(): game.course_picker.hide(); game.help.visible=not game.help.visible)
	button(game.menu,"SALIR",Vector2(266,588),Vector2(190,42),Color("195563"),func(): game.get_tree().quit())
	label(game.menu,"COPA BACAKART   •   VERSIÓN 0.4.0",12,Vector2(87,653),Color("83a7ac"))
	panel(game.menu,Vector2(802,559),Vector2(426,123),Color(0.025,0.12,0.16,0.9),22)
	game.pilot_title=label(game.menu,"KAI",32,Vector2(829,570),GOLD)
	game.pilot_description=label(game.menu,"Explorador de la laguna\nCurvas, sol y espíritu de aventura.",17,Vector2(829,613))
	var help_panel := panel(game.menu,Vector2(534,75),Vector2(700,450),Color(0.025,0.12,0.16,0.98))
	game.help=help_panel
	label(help_panel,"CONTROLES DE CARRERA",27,Vector2(30,25),GOLD)
	label(help_panel,"W / ↑    Acelerar          S / ↓    Frenar y reversa\nA D / ← →    Girar\nEspacio + giro    Derrapar; soltar carga un impulso\nE    Usar poder             Q    Mirar atrás\nR    Recuperar kart        Esc    Pausa\n\nRecoge las cajas y pasa los checkpoints en orden.\nEl asfalto te permite alcanzar la mayor velocidad.",22,Vector2(30,83))
	button(help_panel,"ENTENDIDO",Vector2(30,375),Vector2(250,46),TEAL,func(): help_panel.hide())
	help_panel.hide()
	game.hud=Control.new()
	game.ui.add_child(game.hud)
	panel(game.hud,Vector2(24,24),Vector2(155,96),Color(0.025,0.12,0.16,0.94))
	game.hud_labels["rank"]=label(game.hud,"6",55,Vector2(42,26),GOLD)
	label(game.hud,"/ 6",24,Vector2(100,51))
	label(game.hud,"POSICIÓN",12,Vector2(45,97),TEAL)
	panel(game.hud,Vector2(193,24),Vector2(177,78),Color(0.025,0.12,0.16,0.9))
	label(game.hud,"VUELTA",12,Vector2(214,35),TEAL)
	game.hud_labels["lap"]=label(game.hud,"1 / 1",31,Vector2(214,52))
	panel(game.hud,Vector2(387,24),Vector2(211,78),Color(0.025,0.12,0.16,0.9))
	label(game.hud,"TIEMPO",12,Vector2(408,35),TEAL)
	game.hud_labels["time"]=label(game.hud,"00:00.00",29,Vector2(408,54))
	panel(game.hud,Vector2(24,548),Vector2(173,125),Color(0.025,0.12,0.16,0.94))
	game.hud_labels["speed"]=label(game.hud,"000",51,Vector2(45,556))
	label(game.hud,"KM/H",13,Vector2(50,616),TEAL)
	game.hud_labels["drift"]=label(game.hud,"● ● ● ● ●",14,Vector2(48,643),GOLD)
	panel(game.hud,Vector2(214,597),Vector2(430,76),Color(0.025,0.12,0.16,0.94))
	panel(game.hud,Vector2(228,611),Vector2(44,46),TEAL,10)
	label(game.hud,"E",26,Vector2(241,614),INK)
	game.hud_labels["power"]=label(game.hud,"Busca una caja mágica",20,Vector2(286,608))
	game.hud_labels["power_hint"]=label(game.hud,"Poder disponible en el circuito",13,Vector2(286,639),TEAL)
	label(game.hud,"ESPACIO  derrape     Q  mirar atrás     R  recuperar     ESC  pausa",14,Vector2(26,694),CREAM)
	game.status=Label.new()
	game.info=Label.new()
	game.hud.add_child(game.status)
	game.hud.add_child(game.info)
	game.status.hide()
	game.info.hide()
	game.center=label(game.hud,"",65,Vector2(350,230),GOLD)
	game.center.size=Vector2(580,210)
	game.center.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	game.center.add_theme_color_override("font_shadow_color",INK)
	game.center.add_theme_constant_override("shadow_offset_x",3)
	game.center.add_theme_constant_override("shadow_offset_y",4)
	game.map=Control.new()
	game.map.position=Vector2(1148,129)
	game.map.draw.connect(game.draw_map)
	game.hud.add_child(game.map)
	button(game.hud,"MENÚ",Vector2(1130,651),Vector2(126,42),Color("0d5362"),game.show_menu)
	game.hud.hide()
	CareerInterface.build(game)
