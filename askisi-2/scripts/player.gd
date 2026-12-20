extends CharacterBody2D

const SPEED = 150.0
const FLY_SPEED = 180.0
const JUMP_VELOCITY = -300.0
const WALL_JUMP_PUSH = 220.0
const MAX_JUMPS = 2

var jump_count: int = 0
var is_invincible: bool = false
var in_wind: bool = false
var wind_velocity: Vector2 = Vector2.ZERO

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var game_manager: Node = %GameManager
@onready var jump_sfx: AudioStreamPlayer = $JumpSfx

func _physics_process(delta: float) -> void:
	var direction := Input.get_axis("move_left", "move _right")

	if direction > 0:
		animated_sprite.flip_h = false
	elif direction < 0:
		animated_sprite.flip_h = true

	# --- CHEAT: Ικανότητα Πτήσης (Άσκηση 3δ) ---
	if GameState.cheat_fly:
		var vertical := 0.0
		if Input.is_action_pressed("jump") or Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
			vertical -= 1.0
		if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
			vertical += 1.0
		velocity = Vector2(direction * FLY_SPEED, vertical * FLY_SPEED)
		animated_sprite.play("jump")
		move_and_slide()
		return

	# Κανονική φυσική & βαρύτητα
	if is_on_floor():
		jump_count = 0
	else:
		var gravity_mult := 0.45 if in_wind else 1.0
		velocity += get_gravity() * gravity_mult * delta
		if is_on_wall() and velocity.y > 65.0:
			velocity.y = 65.0

	if in_wind:
		velocity.y = move_toward(velocity.y, wind_velocity.y, 600.0 * delta)

	# Άλμα, Διπλό Άλμα, Wall Jump & CHEAT Απεριόριστα Άλματα (Άσκηση 3δ)
	if Input.is_action_just_pressed("jump"):
		if is_on_wall() and not is_on_floor():
			var wall_normal := get_wall_normal()
			velocity.x = wall_normal.x * WALL_JUMP_PUSH
			velocity.y = JUMP_VELOCITY
			jump_count = 1
			animated_sprite.flip_h = wall_normal.x < 0
			if jump_sfx: jump_sfx.play()
		elif is_on_floor() or jump_count < MAX_JUMPS or GameState.cheat_infinite_jumps:
			velocity.y = JUMP_VELOCITY
			jump_count += 1
			if jump_sfx: jump_sfx.play()

	if direction:
		velocity.x = move_toward(velocity.x, direction * SPEED, SPEED * 12.0 * delta)
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	if is_on_floor():
		animated_sprite.play("idle" if direction == 0 else "run")
	else:
		animated_sprite.play("jump" if velocity.y < 0 else "fall")

	move_and_slide()

func bounce(force: float = -320.0) -> void:
	velocity.y = force
	jump_count = 1

func hurt(damage: int) -> void:
	if is_invincible or GameState.cheat_infinite_health:
		return
	GameState.play_sfx(GameState.sfx_player_hurt)
	game_manager.take_damage(damage)
	is_invincible = true
	modulate.a = 0.5
	await get_tree().create_timer(0.8).timeout
	modulate.a = 1.0
	is_invincible = false
