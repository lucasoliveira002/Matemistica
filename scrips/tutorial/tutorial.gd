extends Node2D

func _ready():
	$Player/Camera2D.limit_left = -500
	
func _on_nascimento_mundo_body_entered(body):
	if body.name == "Player":
		$Mundo.visible = true
