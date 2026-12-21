extends Enemy
class_name Witch

func throwPotion() -> StatusEffect:
	if consumeStun():
		return null
	var rand = randi_range(0,2)
	AudioManager.play_sound(AudioManager.SoundType.POTION_THROW)
	match rand:
		0:
			return Poison.new(5)
		1:
			return Blindness.new()
		_:
			return Weakness.new()

	#return possibleEffects[1]

func attack() -> int:
	return 0

func die():
	AudioManager.play_sound(AudioManager.SoundType.WITCH_DEATH)
	died.emit()
