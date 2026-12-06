class_name Config
extends Resource

enum Difficulty {EASY, MEDIUM, HARD, ENDLESS, CUSTOM}

@export var difficulty_preset: Difficulty = Difficulty.MEDIUM
@export var rooms: int = 15
@export var total_time: int = 20 
@export var auto_calculate_time: bool = false
