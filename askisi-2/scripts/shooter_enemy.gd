extends Node2D

const CONTACT_DAMAGE = 40
@export var bullet_scene: PackedScene = preload("res://scenes/bullet.tscn")
@export var float_amplitude: float = 22.0
@export var float_speed: float = 2.5
@export var spawn_y_offset: float = -22.0

var max_hp: int = 3
var hp: int = 3
var is_dead: bool = false
var start_y: float = 0.0
var time_passed: float = 0.0

@onready var health_bar: ProgressBar = $HealthBar
@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	max_hp = maxi(1, int(round(3 * GameState.enemy_hp_mult)))
	hp = max_hp
	start_y = position.y + spawn_y_offset
	position.y = start_y
	health_bar.max_value = max_hp
	health_bar.value = hp

func _process(delta: float) -> void:
	if is_dead:
		return
	time_passed += delta * GameState.enemy_speed_mult
	# Το (sin + 1.0) * 0.5 δίνει τιμές 0..1, οπότε αιωρείται μόνο πάνω από το start_y
	position.y = start_y - (sin(time_passed * float_speed) + 1.0) * 0.5 * float_amplitude

	var player = get_tree().current_scene.get_node_or_null("Player")
	if player:
		sprite.flip_h = player.global_position.x > global_position.x

func _on_shoot_timer_timeout() -> void:
	if is_dead or bullet_scene == null:
		return
	var player = get_tree().current_scene.get_node_or_null("Player")
	if player == null:
		return
	var bullet = bullet_scene.instantiate()
	bullet.global_position = global_position
	var target = player.get_node_or_null("CollisionShape2D")
	var target_pos = target.global_position if target else player.global_position + Vector2(0, -16)
	bullet.direction = (target_pos - global_position).normalized()
	get_tree().current_scene.add_child(bullet)

func _on_hitbox_body_entered(body: Node2D) -> void:
	if is_dead:
		return
	if body.has_method("hurt"):
		body.hurt(CONTACT_DAMAGE)

func _on_head_hitbox_body_entered(body: Node2D) -> void:
	if is_dead:
		return
	if body is CharacterBody2D and body.velocity.y > 0:
		body.bounce(-280.0)
		take_damage(1)

func take_damage(amount: int) -> void:
	hp -= amount
	health_bar.value = hp
	if hp <= 0:
		die()

func die() -> void:
	is_dead = true
	GameState.register_enemy_kill()
	$ShootTimer.stop()
	$Hitbox/CollisionShape2D.set_deferred("disabled", true)
	$HeadHitbox/CollisionShape2D.set_deferred("disabled", true)
	anim_player.play("die")
	await anim_player.animation_finished
	queue_free()
