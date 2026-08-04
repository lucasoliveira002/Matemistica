extends Area2D

func _ready() -> void:
	add_to_group("water") # importante!

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.go_to_swim_state()

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.rotation = 0
		body.go_to_fall_state()
