extends Area2D

func _on_body_entered(body):
	if not body.is_in_group("player"):
		return

	if body.has_method("activate_shield"):
		body.activate_shield()
		print("COLIDIU")

	$CollisionShape2D.set_deferred("disabled", true)

	queue_free()
