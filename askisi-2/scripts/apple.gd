extends Area2D

func _on_body_entered(body: Node2D) -> void:
	if not body is CharacterBody2D:
		return
	var game_manager = get_tree().current_scene.get_node_or_null("GameManager")
	if game_manager:
		game_manager.add_point()
	GameState.register_apple()
	queue_free()
