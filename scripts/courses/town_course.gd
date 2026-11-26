extends LagoonTrack

func _init() -> void:
	course_id=1

func decorate_landmarks() -> void:
	CourseScenery.build_town(self)
