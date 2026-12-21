class_name CombatManager
extends Node

signal fightWon
signal updateHP

var potion_blocked: bool = false
var fight_begin: bool = false
var player: Player
var enemy: Enemy
var enemyFirst: bool

var combatUI: CombatUI

func startCombat(p: Player, e: Entity,label:Label,hpRect: ColorRect, enemyAttacksFirst: bool = false):
	player = p
	player.blockedHit.connect(combatUI.witchPotionBlocked)
	player.tookHit.connect(combatUI.witchPotionHit)
	enemy = e
	enemyFirst = enemyAttacksFirst
	combatUI.new()
	combatUI.initialize(label,hpRect)
	fight_begin = true
	if enemyAttacksFirst:
		enemyTurn()

func _process(_delta):
	if !fight_begin: 
		return
	if Input.is_action_just_pressed("attack"):
		playerAttack()
	elif Input.is_action_just_pressed("defend"):
		playerDefend()

func playerDefend():
	combatUI.defended()
	player.defend()
	enemyTurn()

func playerAttack():
	var dmg = player.attack()
	enemy.takeDamage(dmg)
	combatUI.enemyWasAttacked(enemy.maxHp,enemy.hp,dmg)
	#print("Enemy got hit ",player.attack(),". Remaining hp: ",enemy.hp)
	if enemy.hp <= 0:
		endCombat()
		return
	if(player.weapon != null):
		if Equipments.Minion.STUN in player.owned_minions:
			enemy.applyStun(player.weapon.stunTime + 1)
			if(player.weapon.stunTime and enemy.timeStunned == 2):
				combatUI.enemyStunned()
		else:
			enemy.applyStun(player.weapon.stunTime)
			if (player.weapon.stunTime and enemy.timeStunned == 1):
				combatUI.enemyStunned()
		# and enemy is not Skeleton
		if(player.weapon.effect != null):
			var effect = player.weapon.effect
			enemy.applyEffect(effect)
	enemyTurn()
	
func enemyTurn():
	if enemy is Witch:
		var effect = enemy.throwPotion()
		player.gotHitByPotion(effect)
		if effect:
			combatUI.witchPotionHit(effect)
			if (effect.effectName=="Poison"):
				combatUI.showPoisonDamage(effect.initialDamage, true)
		else:
			combatUI.witchStunned()
	else:
		combatUI.enemyAttackedPlayer(enemy.name)
		var damage = player.takeDamage(enemy.attack())
		combatUI.playerWasAttacked(damage)
	updateHP.emit()
	if player.hp <= 0:
		endCombat()
		return
	if !enemyFirst:
		var prevHP = player.hp
		player.onTurnEnd()
		var currentHP = player.hp
		if(player.statusEffectManager.hasEffect("Poison") and currentHP != prevHP):
			combatUI.showPoisonDamage(currentHP-prevHP,true,Vector2(0,35))
	else:
		enemyFirst = false
	var prevEnemyHP = enemy.hp
	enemy.onTurnEnd()
	var currentEnemyHP = enemy.hp
	if(enemy.statusEffectManager.hasEffect("Poison") and currentEnemyHP != prevEnemyHP):
		combatUI.showPoisonDamage(currentEnemyHP-prevEnemyHP,false,Vector2(0,35))
	if player.hp <= 0 or enemy.hp <= 0:
		endCombat()
		return
		

func endCombat():
	potion_blocked = false
	if player.hp > 0:
		#print("Player won")
		player.addGold(enemy.goldValue)
				
		fightWon.emit()
	#else:
		#print("Player not won")
