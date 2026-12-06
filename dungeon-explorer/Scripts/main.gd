extends Node2D

@export var possible_rooms: Array[PackedScene]
var current_room: Node2D
var possible_minions: Array[Equipments.Minion]

var rooms_cleared = 0
var is_game_over = false

enum GameOverType {
	SUCCESS,
	TIMEOUT,
	DIED,
	TRAP
}

const CONFIG_SCREEN_SCENE = preload("res://Scenes/config_screen.tscn")

var gameover_timer: Timer 
var rooms_in_total: int = 15
var total_time_allowed: float = 20.0
var config_screen: CanvasLayer

@onready var game_timer = $GameTimer
@onready var HUD = $HUD
@onready var gameover_screen = $GameOverScreen
@onready var result_label = $GameOverScreen/CenterContainer/VBoxContainer/ResultLabel
@onready var play_again_btn = $GameOverScreen/CenterContainer/VBoxContainer/PlayAgainButton
@onready var quit_btn = $GameOverScreen/CenterContainer/VBoxContainer/QuitButton
@onready var player: Player = $HUD/Player
@onready var seed_label: Label = $GameOverScreen/CenterContainer/VBoxContainer/HBoxContainer/SeedLabel
@onready var score_label: Label = $GameOverScreen/CenterContainer/VBoxContainer/ScoreLabel
@onready var hp_left: ColorRect = $"HUD/PlayerUI/HP+Time/HPBar/HPMax/HPLeft"
@onready var time_left: ColorRect = $"HUD/PlayerUI/HP+Time/TimeBar/TimeMax/TimeLeft"
@onready var blindness_left: ColorRect = $"HUD/PlayerUI/Potions+Stats/Potions/Blindness/BlindnessMax/BlindnessLeft"
@onready var poison_left: ColorRect = $"HUD/PlayerUI/Potions+Stats/Potions/Poison/PoisonMax/PoisonLeft"
@onready var weakness_left: ColorRect = $"HUD/PlayerUI/Potions+Stats/Potions/Weakness/WeaknessMax/WeaknessLeft"
@onready var gold_label: Label = $"HUD/PlayerUI/Potions+Stats/Stats/Gold/GoldLabel"
@onready var weapon_label: Label = $"HUD/PlayerUI/Potions+Stats/Stats/Weapon/WeaponLabel"
@onready var armor_label: Label = $"HUD/PlayerUI/Potions+Stats/Stats/Armor/ArmorLabel"
@onready var minion_foresight: TextureRect = $HUD/MinionForesight
@onready var minion_stun: TextureRect = $HUD/MinionStun
@onready var minion_attack: TextureRect = $HUD/MinionAttack
@onready var minion_defend: TextureRect = $HUD/MinionDefend
@onready var minion_potion: TextureRect = $HUD/MinionPotion
@onready var time_icon: TextureRect = $"HUD/PlayerUI/HP+Time/TimeBar/TimeIcon"
@onready var gold_icon: TextureRect = $"HUD/PlayerUI/Potions+Stats/Stats/Gold/GoldIcon"
@onready var weapon_icon: TextureRect = $"HUD/PlayerUI/Potions+Stats/Stats/Weapon/WeaponIcon"
@onready var armor_icon: TextureRect = $"HUD/PlayerUI/Potions+Stats/Stats/Armor/ArmorIcon"
var clepsidra_frame = 0
var rng: RandomNumberGenerator
var thresholds: PackedFloat32Array
var minion_avatars = ["res://Assets/minion_1_1.0.png",
					"res://Assets/minion_2_1.0.png",
					"res://Assets/minion_3_1.0.png",
					"res://Assets/minion_4_1.0.png"]

var time_icons = ["res://Assets/clepsidra3.png", "res://Assets/clepsidra2.png", "res://Assets/clepsidra.png"]

func _ready():
	game_timer.timeout.connect(_on_timer_timeout)
	play_again_btn.pressed.connect(_on_play_again_pressed)
	#quit_btn.pressed.connect(_on_quit_pressed)
	player.died.connect(game_over.bind(GameOverType.DIED))
	gameover_timer = Timer.new()
	gameover_timer.wait_time = 2.0
	gameover_timer.one_shot = true
	add_child(gameover_timer)
	
	#modificare stepi
	config_screen = CONFIG_SCREEN_SCENE.instantiate()
	add_child(config_screen)
	config_screen.config_applied.connect(_on_config_applied)
	start_game()
	
#cealalta modificare stepi
func _on_config_applied(new_config: Config) -> void:
	rooms_in_total = new_config.rooms
	total_time_allowed = new_config.total_time
	start_game()

func start_game(seedNumber = null):
	rng = RandomNumberGenerator.new()
	if seedNumber:
		if seedNumber is String:
			rng.seed = hash(seedNumber)
		elif seedNumber is int:
			rng.seed = seedNumber

	possible_minions.clear()
	possible_minions.append(Equipments.Minion.DAMAGE)
	possible_minions.append(Equipments.Minion.PROTECTION)
	possible_minions.append(Equipments.Minion.POTION)
	possible_minions.append(Equipments.Minion.STUN)
	possible_minions.append(Equipments.Minion.FORESIGHT)
	seed(rng.seed)
	minion_attack.hide()
	minion_defend.hide()
	minion_foresight.hide()
	minion_potion.hide()
	minion_stun.hide()
	clepsidra_frame = 0
	thresholds = PackedFloat32Array([20, 15, 25, 10, 5, 0.65, 10, 10])
	#var events = [
	#"nimic", "minion room", "treasure room", "usa fache", 
	#"witch fight", "trap room", "mimic fight", "skeleton fight"
#]
	hp_left.size.x = hp_left.custom_maximum_size.x
	time_left.size.x = time_left.custom_maximum_size.x
	blindness_left.size.x = 0
	weakness_left.size.x = 0
	poison_left.size.x = 0
	
	HUD.show()
	AudioManager.stop_all_sounds()
	AudioManager.play_sound(AudioManager.SoundType.BACKGROUND)
	is_game_over = false
	rooms_cleared = 0
	gameover_screen.hide()
	game_timer.start(total_time_allowed)
	player.initialize()
	generate_next_room("nimic", thresholds)

func generate_next_room(next_event: String, threshold: PackedFloat32Array):
	if is_game_over:
		return
	thresholds = threshold
	if current_room:
		current_room.queue_free()
		rooms_cleared += 1
	if rooms_cleared >= rooms_in_total:
		game_over(GameOverType.SUCCESS)
		return
		
	AudioManager.stop_sound(AudioManager.SoundType.MINION_CRY)
	
	var next_scene_index = rng.randi_range(0,possible_rooms.size() - 1)
	var next_scene = possible_rooms[next_scene_index]
	current_room = next_scene.instantiate()
	add_child(current_room)
	
	if next_event=="minion room":
		current_room.initialise(player,rooms_cleared, true if possible_minions.size()-1 == 0 else false, thresholds,rng)
	else:
		current_room.initialise(player,rooms_cleared,possible_minions.is_empty(),thresholds,rng)
		
	current_room.updateLabel.connect(updateLabel)
	current_room.room_completed.connect(generate_next_room)
	current_room.room_died.connect(game_over.bind(GameOverType.TRAP)) 

	
	if next_event=="minion room":
		var index = rng.randi() % possible_minions.size()
		current_room.setup(next_event,possible_minions[index])
		possible_minions.pop_at(index)
	else: 
		current_room.setup(next_event)
	
func updateLabel():

	time_icon.texture = load(time_icons[clepsidra_frame])
	clepsidra_frame+=1
	if clepsidra_frame == time_icons.size():
		clepsidra_frame = 0
		
	hp_left.size.x = (hp_left.custom_maximum_size.x / 100) * player.hp
	gold_label.text = str(player.gold) + " gold"
		
	if player.armor:
		armor_icon.texture = load(player.armor.imgPath)
		if Equipments.Minion.PROTECTION in player.owned_minions:
			armor_label.text = "+" + str(player.armor.defense + 1) + " DEF"
		else:
			armor_label.text = "+" + str(player.armor.defense) + " DEF"
			
	else:
		if Equipments.Minion.PROTECTION in player.owned_minions:
			armor_label.text = "+1 DEF"
		else:
			armor_label.text = "+0 DEF"
		armor_icon.texture = load("res://Assets/nimic.png")

		
	if player.weapon:
		weapon_icon.texture = load(player.weapon.imgPath)
		
		if Equipments.Minion.DAMAGE in player.owned_minions:
			weapon_label.text = "+" + str(player.weapon.damage + 2) + " DMG"
		else:
			weapon_label.text = "+" + str(player.weapon.damage) + " DMG"
		if player.weapon.stunTime:
			weapon_label.text += "\n"
			if Equipments.Minion.STUN in player.owned_minions:
				weapon_label.text +="2r Stun"
			else:
				weapon_label.text += "1r Stun"
		elif Equipments.Minion.STUN in player.owned_minions:
			weapon_label.text += "\n 1r Stun"
		if player.weapon.effect:
			weapon_label.text += "\n Bleed"
	else:
		if Equipments.Minion.DAMAGE in player.owned_minions:
			weapon_label.text = "+3 dmg"
		else:
			weapon_label.text = "+1 dmg"
		weapon_icon.texture = load("res://Assets/nimic.png")
	
	if Equipments.Minion.POTION in player.owned_minions:
		minion_potion.show()
		minion_potion.modulate = Color.GREEN_YELLOW
		minion_potion.texture = load(minion_avatars[randi()%4])
	if Equipments.Minion.FORESIGHT in player.owned_minions:
		minion_foresight.show()
		minion_foresight.modulate = Color.DEEP_PINK
		minion_foresight.texture = load(minion_avatars[randi()%4])
	if Equipments.Minion.DAMAGE in player.owned_minions:
		minion_attack.show()
		minion_attack.modulate = Color.INDIAN_RED
		minion_attack.texture = load(minion_avatars[randi()%4])
	if Equipments.Minion.PROTECTION in player.owned_minions:
		minion_defend.show()
		minion_defend.modulate = Color.DARK_CYAN
		minion_defend.texture = load(minion_avatars[randi()%4])
	if Equipments.Minion.STUN in player.owned_minions:
		minion_stun.show()
		minion_stun.modulate = Color.SLATE_GRAY
		minion_stun.texture = load(minion_avatars[randi()%4])
		
	if player.statusEffectManager.hasEffect("Poison"):
		poison_left.size.x = (poison_left.custom_maximum_size.x / 3) * (player.statusEffectManager.getRoundsLeft("Poison")+1)
	else:
		poison_left.size.x = 0
	if player.statusEffectManager.hasEffect("Weakness"):
		weakness_left.size.x = (weakness_left.custom_maximum_size.x / 3) * (player.statusEffectManager.getRoundsLeft("Weakness")+1)
	else:
		weakness_left.size.x = 0
	if player.statusEffectManager.hasEffect("Blindness"):
		blindness_left.size.x = (blindness_left.custom_maximum_size.x / 3) * (player.statusEffectManager.getRoundsLeft("Blindness")+1)
	else:
		blindness_left.size.x = 0
		

func _process(_delta):
	
	if not is_game_over:
		time_left.size.x = (time_left.custom_maximum_size.x / total_time_allowed) * game_timer.time_left
	else:
		if gameover_timer.is_stopped():
			if Input.is_action_just_pressed("attack"):
				start_game()
			if Input.is_action_just_pressed("defend"):
					get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")
		

func _on_timer_timeout():
	if not is_game_over:
		game_over(GameOverType.TIMEOUT)
		
func game_over(cond: GameOverType):
	
	if is_game_over:
		return
	
	print(rooms_cleared)
	print(thresholds)
	is_game_over = true
	gameover_timer.start()
	var timeleft = game_timer.time_left
	game_timer.stop()
	HUD.hide()
	
	if current_room:
		current_room.queue_free()
		
	gameover_screen.show()	
	match cond:
		GameOverType.SUCCESS:
			result_label.text = "You escaped from the dungeon!"
			AudioManager.play_sound(AudioManager.SoundType.WIN_SOUND)
			result_label.add_theme_color_override("font_color", Color(0.2, 0.8, 0.2))
		GameOverType.TIMEOUT:
			result_label.text = "You didn't get out in time!"
			AudioManager.play_sound(AudioManager.SoundType.DUNGEON_COLLAPSE)
			result_label.add_theme_color_override("font_color", Color(0.8, 0.2, 0.2))
		GameOverType.TRAP:
			result_label.text = "You fell in a trap and died!"
			AudioManager.play_sound(AudioManager.SoundType.TRAP_DEATH)
			result_label.add_theme_color_override("font_color", Color(0.8, 0.2, 0.2))
		GameOverType.DIED:
			result_label.text = "You fell in battle!"
			AudioManager.play_sound(AudioManager.SoundType.FIGHT_DEATH)
			result_label.add_theme_color_override("font_color", Color(0.8, 0.2, 0.2))
			
	var formula = player.gold
	if player.armor:
		formula += player.armor.goldValue 
	if player.weapon: 
		formula += player.weapon.goldValue 
	if rooms_cleared >=rooms_in_total:
		formula += 10 * timeleft
	
	formula += 50 * rooms_cleared 
	formula += 200 * player.owned_minions.size()
			
	score_label.text = "Score: "+ str(int(formula))
	seed_label.text = "Seed: " + str(rng.seed)

func _on_play_again_pressed():
	start_game()

func _on_quit_pressed():
	AudioManager.stop_all_sounds()
	AudioManager.play_sound(AudioManager.SoundType.BACKGROUND)
	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")

func _on_copy_button_pressed():
	DisplayServer.clipboard_set(str(rng.seed))
