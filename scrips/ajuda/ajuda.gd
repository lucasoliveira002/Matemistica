extends Area2D


@export var ajuda: CanvasLayer

var ja_mostrou := false


func _on_body_entered(body):

	if body.name == "Player" and not ja_mostrou:

		ja_mostrou = true

		ajuda.iniciar()
