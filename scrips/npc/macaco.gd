extends Node2D

@export var pergunta_data: PerguntaData
@export var barreira: Node2D

var player_na_area = false


func _ready():
	# Conecta os sinais do Area2D
	$Area2D.body_entered.connect(_on_body_entered)
	$Area2D.body_exited.connect(_on_body_exited)

	# Inicia animação do macaco
	$CharacterBody2D/AnimatedSprite2D.play("idle")

	# Esconde o aviso de interação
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
		abrir_pergunta()


func abrir_pergunta():
	print("Abrindo pergunta")

	if pergunta_data == null:
		print("Sem pergunta atribuída!")
		return

	print("Pergunta encontrada")

	var tela = preload("res://popup/perguntas/PerguntaUI.tscn").instantiate()

	print("Tela criada")

	tela.set_pergunta(pergunta_data)
	tela.resposta_correta.connect(_on_resposta_certa)

	print("Pergunta enviada")

	get_tree().current_scene.add_child(tela)

	print("Tela adicionada")


func _on_resposta_certa():
	print("Acerto! Liberando barreira")
	if barreira:
		barreira.liberar()
