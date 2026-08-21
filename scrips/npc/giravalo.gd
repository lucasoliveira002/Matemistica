extends Node2D

@export var curiosidades: CanvasLayer
@export var barreira: Node2D

var player_na_area = false


func _ready():
	$Area2D.body_entered.connect(_on_body_entered)
	$Area2D.body_exited.connect(_on_body_exited)

	$CharacterBody2D/AnimatedSprite2D.play("idle")

	$Label.visible = false


func _on_body_entered(body):
	if body.name == "Player":
		player_na_area = true
		$Label.visible = true


func _on_body_exited(body):
	if body.name == "Player":
		player_na_area = false
		$Label.visible = false


func _process(delta):
	if player_na_area and Input.is_action_just_pressed("interact"):
		print("APERTOU E")
		abrir_curiosidades()


func abrir_curiosidades():
	print("Abrindo curiosidades")

	if curiosidades == null:
		print("CanvasLayer não atribuído!")
		return

	curiosidades.iniciar()
	get_tree().paused = true
