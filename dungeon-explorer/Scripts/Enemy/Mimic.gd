extends Enemy
class_name Mimic

func attack():
	if consumeStun():
		return 0
	AudioManager.play_sound(AudioManager.SoundType.MIMIC_ATTACK)
	return randi_range(2,3)

func die():
	AudioManager.play_sound(AudioManager.SoundType.MIMIC_DEATH)
	died.emit()
