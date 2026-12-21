class_name CombatUI
extends Node

var text: Label
var hpLeft: ColorRect
var dmgTookPosition = Vector2(450,120)
var dmgGivenPosition = Vector2(980,90)
var currentScene: Node

const FLOATING_TEXT = preload("res://Scenes/FX.tscn")

func spawn_popup(msg: String, color: Color, pos: Vector2) -> Signal:
	var popup: FloatingText = FLOATING_TEXT.instantiate()
	currentScene.add_child(popup)
	return popup.setup(msg, color, pos)

func initialize(label: Label, hpRect: ColorRect, currScene: Node):
	text = label
	hpLeft = hpRect
	currentScene = currScene

func defended():
	text.text = "You defend yourself! +1 DEF for 3 turns!"

func enemyWasAttacked(maxHp: int, currentHp: int, attackDmg: int):
	hpLeft.size.x = (hpLeft.custom_maximum_size.x / maxHp) * currentHp
	text.text = "You hit the enemy!"
	var dmgText = " -" + str(attackDmg) + " HP"
	if (attackDmg == 0):
		dmgText = "Too weak!"
	spawn_popup(dmgText,Color.RED,dmgGivenPosition)
	
func playerWasAttacked(damage: int):
	var damageText = "-" + str(damage) + " HP"
	if damage <= 0:
		damageText = "Blocked!"
		spawn_popup(damageText,Color(1.0, 0.2, 0.2),dmgTookPosition)

func enemyStunned():
	spawn_popup("Stunned!",Color(0.7,0.7,0.7),dmgGivenPosition + Vector2(0,70))

func witchPotionBlocked(effect: StatusEffect):
	text.text += "\nThe cultist splashed you with " + effect.effectName + ", but the minion protected you!"

func witchPotionHit(effect: StatusEffect):
	text.text += "\nThe cultist splashed you with " + effect.effectName + "!"

func witchStunned():
	text.text += "\nThe cultist is stunned!!"

func enemyAttackedPlayer(enemyName: String):
	text.text += "\n" + enemyName + " hit you!"

func showPoisonDamage(damage: int, isPlayer: bool, offset: Vector2 = Vector2.ZERO):
	var position = dmgTookPosition if isPlayer else dmgGivenPosition
	var color = Color.GREEN if isPlayer else Color.RED

	spawn_popup(str(damage) + " HP", color, position + offset)
