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
	enemy = e
	enemyFirst = enemyAttacksFirst
	combatUI = CombatUI.new()
	combatUI.initialize(label,hpRect, get_tree().current_scene)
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
	AudioManager.play_sound(AudioManager.SoundType.PLAYER_DEFEND)
	player.defend()
	enemyTurn()

func playerAttack():
	enemy.takeDamage(player.attack())
	AudioManager.play_sound(AudioManager.SoundType.ATTACK_PLAYER)
	combatUI.enemyWasAttacked(enemy.maxHp,enemy.hp,player.attack())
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
		if Equipments.Minion.POTION in player.owned_minions and !potion_blocked:
			AudioManager.play_sound(AudioManager.SoundType.MINION_PROTECT)
			combatUI.witchPotionBlocked(effect)
			potion_blocked = true
		elif effect:
			AudioManager.play_sound(AudioManager.SoundType.POTION_THROW)
			combatUI.witchPotionHit(effect)
			player.applyEffect(effect)
			if (effect.effectName=="Poison"):
				combatUI.showPoisonDamage(effect.initialDamage, true)
		else:
			combatUI.witchStunned()
	else:
		match enemy:
			Mimic:
				AudioManager.play_sound(AudioManager.SoundType.MIMIC_ATTACK)
			Skeleton:
				AudioManager.play_sound(AudioManager.SoundType.SKELETON_ATTACK)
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
		match enemy:
			Mimic:
				AudioManager.play_sound(AudioManager.SoundType.MIMIC_DEATH)
			Witch:
				AudioManager.play_sound(AudioManager.SoundType.WITCH_DEATH)
			Skeleton:
				AudioManager.play_sound(AudioManager.SoundType.SKELETON_DEATH)
		fightWon.emit()
	#else:
		#print("Player not won")
