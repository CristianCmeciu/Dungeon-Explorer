extends Enemy
class_name Skeleton

func attack() -> int:
	if consumeStun():
		return 0
	AudioManager.play_sound(AudioManager.SoundType.SKELETON_ATTACK)
	return damage

func die():
	AudioManager.play_sound(AudioManager.SoundType.SKELETON_DEATH)
	died.emit()
