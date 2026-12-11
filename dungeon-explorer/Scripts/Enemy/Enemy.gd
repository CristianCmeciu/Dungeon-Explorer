class_name Enemy
extends Entity

var damage: int
var timeStunned: int
var goldValue: int
var wasStunned: bool = false

func activateEnemy(enemyHp: int, enemyDamage: int, gold: int):
	hp = enemyHp
	maxHp = enemyHp
	damage = enemyDamage
	goldValue = gold
	timeStunned = 0
	
func applyStun(stunDuration: int):
	if wasStunned:
		wasStunned = false
		return
	timeStunned = stunDuration
	
func consumeStun() -> bool:
	if timeStunned<=0:
		return false
	timeStunned -= 1
	wasStunned = true
	return true	

func attack() -> int:
	if consumeStun():
		return 0
	return damage
	
func takeDamage(damageTaken: int):
	hp-=damageTaken
	if hp <= 0:
		die()
	
