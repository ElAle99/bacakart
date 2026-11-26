extends LagoonTrack

func _init() -> void:
	course_id=0

func decorate_landmarks() -> void:
	CourseScenery.build_fort(self)
