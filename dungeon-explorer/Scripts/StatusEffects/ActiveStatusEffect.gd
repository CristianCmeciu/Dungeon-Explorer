class_name ActiveStatusEffect
extends RefCounted

var definition: StatusEffect
var remainingDuration: int

func _init(effect: StatusEffect) -> void:
	definition = effect
	remainingDuration = effect.duration
