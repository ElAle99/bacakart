extends SceneTree

var errors := 0

func _initialize() -> void:
	call_deferred("run_checks")

func check(ok: bool,message: String) -> void:
	if not ok:
		errors+=1
		push_error(message)

func run_checks() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	game.progress_path="res://tools/qa_rival_attacks.cfg"
	root.add_child(game)
	game.set_physics_process(false)
	await process_frame
	game.start_race()
	game.countdown=0
	var victim: MagicKart=game.player
	var rival: MagicKart=game.racers[1]
	if rival==victim:
		rival=game.racers[0]
	for r in game.racers:
		r.position=Vector3(5000,0,5000)
	victim.position=game.track.points[10]+Vector3.UP*0.12
	rival.position=victim.position+Vector3(0,0,8)
	rival.item=2
	victim.speed=26
	check(game.ai_should_use_power(rival,0.016),"Rival must attack nearby opponent")
	game.use_power(rival)
	check(victim.stun>0 and victim.speed<20,"Rival whirlwind must slow player")
	victim.stun=0
	victim.shield=3
	victim.speed=26
	rival.item=2
	game.use_power(rival)
	check(victim.stun==0 and victim.speed==26,"Shield must stop whirlwind")
	victim.shield=0
	rival.item=3
	rival.progress=victim.progress+8
	check(game.ai_should_use_power(rival,0.016),"Rival must trap pursuing player")
	game.use_power(rival)
	check(game.traps.size()==1 and game.traps[0].owner==rival,"Rival must place flower")
	victim.heading=0
	rival.heading=0
	rival.position=victim.position+Vector3(0,0,3)
	victim.speed=15
	rival.speed=26
	game.resolve_kart_contact(victim,rival)
	check(rival.speed<26 and victim.speed!=15,"Rear collision must transfer speed")
	check(victim.contact_cooldown>0,"Contact must have cooldown")
	print("RIVAL ATTACK TESTS: ",errors," failures")
	game.queue_free()
	await process_frame
	quit(0 if errors==0 else 1)
