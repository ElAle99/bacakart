class_name CareerProgress
extends RefCounted

var unlocked := 1
var cup_won := false
var best_times: Array[float] = [0.0,0.0,0.0]
var podiums: Array[bool] = [false,false,false]
var path: String
var last_error := OK

func _init(save_path: String = "user://career_v030.cfg") -> void:
	path=save_path
	var cfg := ConfigFile.new()
	if cfg.load(path)==OK:
		unlocked=clampi(int(cfg.get_value("career","unlocked",1)),1,3)
		cup_won=bool(cfg.get_value("career","cup",false))
		for i in 3:
			best_times[i]=maxf(0,float(cfg.get_value("times",str(i),0)))
			podiums[i]=bool(cfg.get_value("podiums",str(i),false))

func record_result(course: int, place: int, seconds: float) -> Error:
	if course<0 or course>=unlocked or place<1 or place>6 or seconds<=0:
		return ERR_INVALID_PARAMETER
	if best_times[course]<=0 or seconds<best_times[course]:
		best_times[course]=seconds
	if place<=3:
		podiums[course]=true
		unlocked=maxi(unlocked,mini(course+2,3))
		if course==2:
			cup_won=true
	return save()

func save() -> Error:
	var cfg := ConfigFile.new()
	cfg.set_value("career","version",3)
	cfg.set_value("career","unlocked",unlocked)
	cfg.set_value("career","cup",cup_won)
	for i in 3:
		cfg.set_value("times",str(i),best_times[i])
		cfg.set_value("podiums",str(i),podiums[i])
	last_error=cfg.save(path+".tmp")
	if last_error==OK:
		last_error=DirAccess.rename_absolute(ProjectSettings.globalize_path(path+".tmp"),ProjectSettings.globalize_path(path))
	return last_error
