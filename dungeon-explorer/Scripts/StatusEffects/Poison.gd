class_name Poison
extends StatusEffect

var damage: int = 2
var initialDamage: int

func _init(initDamage:int = 0):
	initialDamage = initDamage
	effectName = "Poison"
	duration = 2

func onApply(target: Entity):
	if initialDamage > 0:
		target.takeTrueDamage(initialDamage)
	
func onTurnOrRoomEnd(target: Entity):
	target.takeTrueDamage(damage)
