extends Enemy
class_name Mimic

func attack():
	if consumeStun():
		return 0
	return randi_range(2,3)
