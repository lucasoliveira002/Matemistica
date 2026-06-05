extends Area2D

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	print("Colidiu")

	var is_falling = body.velocity.y >= 0
	var above_spike = body.global_position.y < global_position.y

	if is_falling and above_spike:
		body.take_damage()
