extends Node

var score: int = 0
var max_health: int = 100
var health: int = 100

@export var apples_required: int = 3
@export_file("*.tscn") var next_level_path: String = "res://scenes/level_2.tscn"

@onready var score_label: Label = %ScoreLabel
@onready var health_bar: ProgressBar = %HealthBar

func _ready() -> void:
	update_ui()

func add_point() -> void:
	score += 1
	update_ui()

func take_damage(amount: int) -> void:
	health = clamp(health - amount, 0, max_health)
	update_ui()
	if health <= 0:
		die()

func update_ui() -> void:
	if score_label:
		score_label.text = "Apples: %d/%d" % [score, apples_required]
	if health_bar:
		health_bar.max_value = max_health
		health_bar.value = health

func die() -> void:
	Engine.time_scale = 0.5
	var player = get_tree().current_scene.get_node_or_null("Player")
	if player and player.has_node("CollisionShape2D"):
		player.get_node("CollisionShape2D").set_deferred("disabled", true)
	await get_tree().create_timer(0.7, true, false, true).timeout
	Engine.time_scale = 1.0
	get_tree().reload_current_scene()

func try_complete_level() -> bool:
	if score >= apples_required and next_level_path != "":
		GameState.play_sfx(GameState.sfx_level_complete)
		get_tree().change_scene_to_file.call_deferred(next_level_path)
		return true
	return false


func _on_pause_btn_pressed() -> void:
	$"../PauseMenu".open_menu()
