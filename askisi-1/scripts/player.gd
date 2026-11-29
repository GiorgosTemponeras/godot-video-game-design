extends CharacterBody2D

const SPEED = 150.0
const JUMP_VELOCITY = -300.0
const WALL_JUMP_PUSH = 220.0
const MAX_JUMPS = 2

var jump_count: int = 0
var is_invincible: bool = false
var in_wind: bool = false
var wind_velocity: Vector2 = Vector2.ZERO

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var game_manager: Node = %GameManager

func _physics_process(delta: float) -> void:
	if is_on_floor():
		jump_count = 0
	else:
		var gravity_mult := 0.45 if in_wind else 1.0
		velocity += get_gravity() * gravity_mult * delta
		if is_on_wall() and velocity.y > 65.0:
			velocity.y = 65.0

	if in_wind:
		velocity.y = move_toward(velocity.y, wind_velocity.y, 600.0 * delta)

	if Input.is_action_just_pressed("jump"):
		if is_on_wall() and not is_on_floor():
			var wall_normal := get_wall_normal()
			velocity.x = wall_normal.x * WALL_JUMP_PUSH
			velocity.y = JUMP_VELOCITY
			jump_count = 1
			animated_sprite.flip_h = wall_normal.x < 0
		elif is_on_floor() or jump_count < MAX_JUMPS:
			velocity.y = JUMP_VELOCITY
			jump_count += 1

	var direction := Input.get_axis("move_left", "move _right")

	if direction > 0:
		animated_sprite.flip_h = false
	elif direction < 0:
		animated_sprite.flip_h = true

	if direction:
		velocity.x = move_toward(velocity.x, direction * SPEED, SPEED * 12.0 * delta)
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	if is_on_floor():
		if direction == 0:
			animated_sprite.play("idle")
		else:
			animated_sprite.play("run")
	else:
		if velocity.y < 0:
			animated_sprite.play("jump")
		else:
			animated_sprite.play("fall")

	move_and_slide()

func bounce(force: float = -320.0) -> void:
	velocity.y = force
	jump_count = 1

func hurt(damage: int) -> void:
	if is_invincible:
		return
	game_manager.take_damage(damage)
	is_invincible = true
	modulate.a = 0.5
	await get_tree().create_timer(0.8).timeout
	modulate.a = 1.0
	is_invincible = false
