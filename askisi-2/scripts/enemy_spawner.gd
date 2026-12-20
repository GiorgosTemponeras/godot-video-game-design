extends Marker2D

@export var easy_enemy: PackedScene
@export var normal_enemy: PackedScene
@export var hard_enemy: PackedScene

var spawned_instance: Node2D = null

func _ready() -> void:
	GameState.difficulty_changed.connect(respawn)
	respawn()

func respawn() -> void:
	if is_instance_valid(spawned_instance):
		spawned_instance.queue_free()
		spawned_instance = null

	var scene_to_spawn: PackedScene = null
	match GameState.difficulty:
		"easy":
			scene_to_spawn = easy_enemy
		"normal":
			scene_to_spawn = normal_enemy
		"hard":
			scene_to_spawn = hard_enemy

	if scene_to_spawn:
		spawned_instance = scene_to_spawn.instantiate()
		spawned_instance.global_position = global_position
		get_parent().call_deferred("add_child", spawned_instance)
