extends Resource
class_name StatusEffect

var effectName: String
var duration: int = 2

func onApply(_target: Entity):
	pass

func onTurnOrRoomEnd(_target: Entity):
	duration-=1

func modifyDamage(damage: int):
	return damage
