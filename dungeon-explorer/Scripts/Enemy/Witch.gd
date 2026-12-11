extends Enemy
class_name Witch

func throwPotion() -> StatusEffect:
	if consumeStun():
		return null
	var rand = randi_range(0,2)
	match rand:
		0:
			return Poison.new(5)
		1:
			return Blindness.new()
		_:
			return Weakness.new()

	#return possibleEffects[1]
