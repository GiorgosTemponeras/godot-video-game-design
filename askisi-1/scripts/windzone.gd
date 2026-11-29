extends Area2D

@export var updraft_speed: float = -190.0

func _on_body_entered(body: Node2D) -> void:
	if "in_wind" in body:
		body.in_wind = true
		body.wind_velocity = Vector2(0, updraft_speed)

func _on_body_exited(body: Node2D) -> void:
	if "in_wind" in body:
		body.in_wind = false
		body.wind_velocity = Vector2.ZERO
