extends Area2D

@export var splash_scene: PackedScene
@export var velocidade_minima_splash := 100.0
@export var altura_splash := 50.0
@export var cooldown_splash := 0.4

var pode_criar_splash := true

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):

		var texto = get_tree().get_current_scene().get_node("res://entities/player.tscn")
		if texto and texto.has_method("conectar_player"):
			texto.conectar_player(body)

		var velocidade = abs(body.velocity.y)

		if pode_criar_splash and velocidade > velocidade_minima_splash:
			criar_splash(body, velocidade)
			bloquear_splash()

		body.go_to_swim_state()

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):

		# splash de saída apenas com water dash
		if body.is_dashing_water:
			criar_splash(body, body.velocity.length())

			# evita criar splash repetido
			body.is_dashing_water = false

		body.rotation = 0
		body.go_to_fall_state()


func criar_splash(player, velocidade):

	if splash_scene == null:
		print("ERRO: splash_scene não definido")
		return

	var splash = splash_scene.instantiate()

	splash.global_position = Vector2(
		player.global_position.x,
		global_position.y - altura_splash
	)

	get_tree().current_scene.add_child(splash)

	splash.tocar(velocidade)

func bloquear_splash():
	pode_criar_splash = false
	
	await get_tree().create_timer(cooldown_splash).timeout
	
	pode_criar_splash = true
