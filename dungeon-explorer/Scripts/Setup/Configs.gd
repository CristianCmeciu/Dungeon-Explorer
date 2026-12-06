class_name Config
extends Resource

enum Difficulty { EASY, MEDIUM, HARD, ENDLESS, CUSTOM}

@export var difficulty_preset: Difficulty = Difficulty.MEDIUM
@export var rooms: int = 15
@export var total_time: float = 30.0 
@export var auto_calculate_time: bool = true
@export var seconds_per_room: float = 2.0
