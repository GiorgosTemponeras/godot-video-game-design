extends Area2D

@onready var game_manager: Node = %GameManager

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		if not game_manager.try_complete_level():
			print("Μάζεψε πρώτα όλα τα μήλα!")
