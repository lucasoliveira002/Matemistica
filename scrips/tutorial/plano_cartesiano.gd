extends Node2D

@export var distancia := 30
@export var limite_negativo := 20
@export var limite_positivo := 30

@export var velocidade_desenho := 10.0

@onready var eixo_x: Line2D = $EixoX/Line2D
@onready var texto_andar: Label = $TextoAndar

var desenhando := true
var progresso := 0.0
var tutorial_andar_ativo := true


func _ready():

	eixo_x.width = 10

	eixo_x.clear_points()

	eixo_x.add_point(
		Vector2(-limite_negativo * distancia, 0)
	)


func _process(delta):

	if desenhando:

		progresso += velocidade_desenho * delta

		var x_atual = (
			-limite_negativo * distancia
		) + progresso


		eixo_x.add_point(
			Vector2(x_atual,0)
		)


		if x_atual >= limite_positivo * distancia:

			desenhando = false

			print("Eixo X criado")


func _input(event):

	if not tutorial_andar_ativo:
		return


	if event.is_action_pressed("left") or event.is_action_pressed("right"):

		tutorial_andar_ativo = false

		if texto_andar:

			var tween = create_tween()

			tween.tween_property(
				texto_andar,
				"modulate:a",
				0.0,
				0.5
			)

			await tween.finished

			texto_andar.visible = false
