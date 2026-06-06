extends Area2D

@export var target_position: Vector2

func _on_body_entered(body):
	if body.is_in_group("player"):
		body.global_position = target_position
