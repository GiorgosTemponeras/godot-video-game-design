extends Node2D

const SPEED = 60.0
const DAMAGE = 20

var direction: int = 1
var max_hp: int = 2
var hp: int = 2
var is_dead: bool = false

@onready var ray_cast_right: RayCast2D = $RayCastRight
@onready var ray_cast_left: RayCast2D = $RayCastLeft
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var health_bar: ProgressBar = $HealthBar
@onready var anim_player: AnimationPlayer = $AnimationPlayer

func _ready() -> void:
	health_bar.max_value = max_hp
	health_bar.value = hp

func _process(delta: float) -> void:
	if is_dead:
		return

	if ray_cast_right.is_colliding():
		direction = -1
		animated_sprite.flip_h = true

	if ray_cast_left.is_colliding():
		direction = 1
		animated_sprite.flip_h = false

	position.x += direction * SPEED * delta

func _on_hitbox_body_entered(body: Node2D) -> void:
	if is_dead:
		return
	if body.has_method("hurt"):
		body.hurt(DAMAGE)

func _on_head_hitbox_body_entered(body: Node2D) -> void:
	if is_dead:
		return
	if body is CharacterBody2D and body.velocity.y > 0:
		body.bounce(-260.0)
		take_damage(1)

func take_damage(amount: int) -> void:
	hp -= amount
	health_bar.value = hp
	if hp <= 0:
		die()

func die() -> void:
	is_dead = true
	$Hitbox/CollisionShape2D.set_deferred("disabled", true)
	$HeadHitbox/CollisionShape2D.set_deferred("disabled", true)
	anim_player.play("die")
	await anim_player.animation_finished
	queue_free()
