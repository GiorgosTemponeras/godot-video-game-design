extends Area2D

@export var speed: float = 180.0
@export var damage: int = 25
var direction: Vector2 = Vector2.LEFT

func _process(delta: float) -> void:
	position += direction * speed * delta
	rotation += 6.0 * delta

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("hurt"):
		body.hurt(damage)
	queue_free()

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()
