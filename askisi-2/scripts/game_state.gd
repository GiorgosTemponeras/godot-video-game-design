extends Node

signal difficulty_changed
signal stats_updated

# Μετρικές προόδου (Άσκηση 2δ)
var enemies_defeated: int = 0
var total_apples_collected: int = 0

# Δυσκολία (Άσκηση 3γ): "easy", "normal", "hard"
var difficulty: String = "normal"
var enemy_hp_mult: float = 1.0
var enemy_speed_mult: float = 1.0

# Cheats (Άσκηση 3δ)
var cheat_infinite_health: bool = false
var cheat_infinite_jumps: bool = false
var cheat_fly: bool = false

# Ήχοι γεγονότων (Άσκηση 1α) - σύρε τα αρχεία ήχου σου στον Inspector
@export var sfx_apple: AudioStream
@export var sfx_enemy_die: AudioStream
@export var sfx_player_hurt: AudioStream
@export var sfx_level_complete: AudioStream

@onready var sfx_player: AudioStreamPlayer = $SfxPlayer

func play_sfx(stream: AudioStream) -> void:
	if stream and sfx_player:
		sfx_player.stream = stream
		sfx_player.play()

func set_difficulty(new_diff: String) -> void:
	difficulty = new_diff
	match difficulty:
		"easy":
			enemy_hp_mult = 0.5
			enemy_speed_mult = 0.7
		"normal":
			enemy_hp_mult = 1.0
			enemy_speed_mult = 1.0
		"hard":
			enemy_hp_mult = 2.0
			enemy_speed_mult = 1.5
	difficulty_changed.emit()

func register_enemy_kill() -> void:
	enemies_defeated += 1
	play_sfx(sfx_enemy_die)
	stats_updated.emit()

func register_apple() -> void:
	total_apples_collected += 1
	play_sfx(sfx_apple)
	stats_updated.emit()
