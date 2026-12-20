extends PathFollow2D

@export var speed: float = 0.4
var dir: int = 1

func _process(delta: float) -> void:
	progress_ratio += dir * speed * delta
	if progress_ratio >= 1.0:
		progress_ratio = 1.0
		dir = -1
	elif progress_ratio <= 0.0:
		progress_ratio = 0.0
		dir = 1
