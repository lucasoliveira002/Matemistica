extends Area2D

var tempo := 0.0
var amplitude := 10.0
var velocidade := 2.0

var posicao_inicial := Vector2.ZERO

var coletado := false
var final_ativado := false

var arena_iniciada := false
var camera_travada := false

var player_ref: Node2D

var distancia_para_travar := 150.0

var limite_esquerdo_final: float = 0.0
var aplicando_limite := false

@export var barrier_left: StaticBody2D
@export var barrier_right: StaticBody2D

@onready var collect_sfx: AudioStreamPlayer2D = get_parent().get_node("CollectSFX")


func _ready() -> void:
	posicao_inicial = global_position

	if barrier_left:
		barrier_left.collision_layer = 0
		barrier_left.collision_mask = 0

	if barrier_right:
		barrier_right.collision_layer = 0
		barrier_right.collision_mask = 0


func _process(delta: float) -> void:
	if coletado:
		return

	if aplicando_limite and player_ref:
		var camera = player_ref.get_node("Camera2D")
		if camera:
			var novo_limite := lerpf(
				float(camera.limit_left),
				limite_esquerdo_final,
				delta * 5.0
			)
			camera.limit_left = int(novo_limite)

	tempo += delta * velocidade
	global_position.y = posicao_inicial.y + sin(tempo) * amplitude

	var brilho = (sin(tempo * 3.0) + 1.0) / 2.0
	modulate = Color(1.0, 1.0, 0.8 + brilho * 0.2)

	var escala = 1.0 + sin(tempo * 2.0) * 0.05
	scale = Vector2(escala, escala)

	rotation += delta * 0.5

	if arena_iniciada and not camera_travada:
		if player_ref and barrier_left:
			barrier_left.global_position = Vector2(
				player_ref.global_position.x - 80,
				player_ref.global_position.y
			)

		if player_ref:
			var distancia = abs(player_ref.global_position.x - global_position.x)

			if distancia <= distancia_para_travar:
				travar_arena()


func _on_visible_on_screen_notifier_2d_screen_entered() -> void:
	if final_ativado:
		return

	final_ativado = true
	player_ref = get_tree().get_first_node_in_group("player")

	if player_ref:
		arena_iniciada = true
		print("Cristal detectado")


func travar_arena():
	if camera_travada:
		return

	camera_travada = true
	print("Arena fechada")

	if barrier_left:
		barrier_left.global_position = Vector2(
			player_ref.global_position.x - 80,
			player_ref.global_position.y
		)

	if barrier_right:
		barrier_right.global_position = Vector2(
			global_position.x + 250,
			player_ref.global_position.y
		)

	ativar_barreiras()

	var camera = player_ref.get_node("Camera2D")

	if camera:
		var largura = camera.get_viewport_rect().size.x
		camera.limit_right = global_position.x + largura / 2

		if barrier_left:
			limite_esquerdo_final = barrier_left.global_position.x
			aplicando_limite = true


func ativar_barreiras():
	if barrier_left:
		barrier_left.collision_layer = 1
		barrier_left.collision_mask = 0

	if barrier_right:
		barrier_right.collision_layer = 1
		barrier_right.collision_mask = 0


func _on_body_entered(body: Node2D) -> void:
	if coletado:
		return

	if body.is_in_group("player"):
		coletar()


func coletar():
	if coletado:
		return

	coletado = true
	print("Cristal coletado")

	Globals.parar_musica()

	if collect_sfx:
		collect_sfx.play()

	desativar_barreiras()

	var player = get_tree().get_first_node_in_group("player")

	if player:
		player.iniciar_final_de_fase()

	var tween = create_tween()
	tween.set_parallel(true)

	tween.tween_property(self, "position:y", position.y - 40, 0.3)
	tween.tween_property(self, "scale", Vector2(1.5, 1.5), 0.3)
	tween.tween_property(self, "modulate:a", 0.0, 0.3)

	await tween.finished

	abrir_tela_final()

	queue_free()


func desativar_barreiras():
	if barrier_left:
		barrier_left.collision_layer = 0
		barrier_left.collision_mask = 0

	if barrier_right:
		barrier_right.collision_layer = 0
		barrier_right.collision_mask = 0


func abrir_tela_final():
	print("ABRINDO TELA FINAL")

	var tela = preload("res://ui/LevelComplete.tscn").instantiate()

	get_tree().current_scene.add_child(tela)
	tela.mostrar_resultado()


func iniciar_final():
	var player = get_tree().get_first_node_in_group("player")

	if player:
		player.iniciar_final_de_fase()


func finalizar_fase():
	print("Charpi terminou o nível!")


func parar_musica():
	var musica = get_tree().get_first_node_in_group("music")

	if musica:
		musica.stop()
