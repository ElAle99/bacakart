extends LagoonTrack

func _init() -> void:
	course_id=2

func decorate_landmarks() -> void:
	CourseScenery.build_lagoon(self)
