class_name StatusEffectManager
extends RefCounted

var activeEffects: Array[ActiveStatusEffect] = []

func applyEffect(effect: StatusEffect, target: Entity):
	for activeEffect in activeEffects:
		if activeEffect.definition.effectName == effect.effectName:
			activeEffect.remainingDuration = effect.duration
			effect.onApply(target)
			return
	var activeEffect = ActiveStatusEffect.new(effect)
	activeEffects.append(activeEffect)
	effect.onApply(target)

func getRoundsLeft(e : String) -> int:
	for effect in activeEffects:
		if effect.definition.effectName == e:
			return effect.remainingDuration
	return 0

func onTurnOrRoomEnd(target: Entity):
	for effect in activeEffects.duplicate():
		if not activeEffects.has(effect):
			continue
		effect.definition.onTurnOrRoomEnd(target)
		effect.remainingDuration -= 1
		if effect.remainingDuration < 0:
			activeEffects.erase(effect)

func hasEffect(effectName: String) -> bool:
	for effect in activeEffects:
		if effect.definition.effectName == effectName:
			return true
	return false

func modifyDamage(damage: int) -> int:
	var modifiedDamage = damage
	for effect in activeEffects:
		modifiedDamage = effect.definition.modifyDamage(modifiedDamage)
	return modifiedDamage
