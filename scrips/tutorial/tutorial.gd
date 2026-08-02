extends Node2D

@onready var player = $Player

var arena_ativada := false
var parede_esquerda: StaticBody2D
var parede_direita: StaticBody2D


func _ready():

	$Player/Camera2D.limit_left = -500


func _process(_delta):

	if arena_ativada:
		return

	if player.position.x >= 0:
		ativar_arena()


func _on_nascimento_mundo_body_entered(body):

	if body.name == "Player":
		$Mundo.visible = true


func ativar_arena():

	arena_ativada = true

	print("Arena ativada")


	var camera = $Player/Camera2D

	var distancia = 8 * 30

	camera.limit_left = -distancia
	camera.limit_right = distancia


	criar_paredes()


	$Estrela.visible = true



func criar_paredes():

	var distancia := 30


	# =====================
	# PAREDE ESQUERDA
	# =====================

	parede_esquerda = StaticBody2D.new()

	var col_esq = CollisionShape2D.new()
	var shape_esq = RectangleShape2D.new()

	shape_esq.size = Vector2(20,600)
	col_esq.shape = shape_esq

	parede_esquerda.add_child(col_esq)

	parede_esquerda.position = Vector2(
		-8 * distancia,
		0
	)


	add_child(parede_esquerda)



	# =====================
	# PAREDE DIREITA
	# =====================

	parede_direita = StaticBody2D.new()

	var col_dir = CollisionShape2D.new()
	var shape_dir = RectangleShape2D.new()

	shape_dir.size = Vector2(20,600)
	col_dir.shape = shape_dir

	parede_direita.add_child(col_dir)

	parede_direita.position = Vector2(
		8 * distancia,
		0
	)


	var visual_dir = ColorRect.new()

	visual_dir.size = Vector2(20,600)
	visual_dir.color = Color(0.2,0.6,1.0,0.3)

	parede_direita.add_child(visual_dir)


	add_child(parede_direita)



func finalizar_arena():
	print("ARENA FINALIZADA")

	# =====================
	# REMOVER PAREDE DIREITA COM FADE
	# =====================
	if parede_direita:
		var tween = create_tween()

		# fade visual
		tween.tween_property(
			parede_direita,
			"modulate:a",
			0.0,
			0.5
		)

		await tween.finished

		parede_direita.queue_free()

	# =====================
	# LIBERAR CÂMERA
	# =====================
	var camera = $Player/Camera2D

	camera.limit_left = -99999
	camera.limit_right = 99999

	print("CAMERA LIBERADA")
