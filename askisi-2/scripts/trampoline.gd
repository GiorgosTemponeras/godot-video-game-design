extends Area2D

@export var bounce_force: float = -480.0
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("bounce"):
		body.bounce(bounce_force)
		sprite.play("jump")
		await sprite.animation_finished
		sprite.play("idle")
