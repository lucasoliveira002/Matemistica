extends Area2D


@export var ajuda: CanvasLayer

func _on_body_entered(body):
	if body.name == "Player":
		ajuda.iniciar()
