extends SceneTree

func _initialize() -> void:
	var career := CareerProgress.new("user://qa_restart_v030.cfg")
	if "--write" in OS.get_cmdline_user_args():
		career.unlocked=1
		career.cup_won=false
		career.best_times=[0.0,0.0,0.0]
		career.podiums=[false,false,false]
		for i in 3:
			if career.record_result(i,3,200+i*50)!=OK:
				push_error("Save to actual user data directory failed")
				quit(1)
				return
		print("PASS: saved podium career to isolated user://qa_restart_v030.cfg")
	elif career.unlocked==3 and career.cup_won and career.best_times[2]==300 and career.podiums.all(func(p): return p):
		print("PASS: separate process reloaded all unlocks, best times and cup from user data")
	else:
		push_error("Cross-process persistence failed")
		quit(1)
		return
	quit(0)
