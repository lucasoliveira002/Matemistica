extends Node2D

@export var distancia := 30
@export var limite_negativo := 20
@export var limite_positivo := 30

@export var velocidade_desenho := 10.0

@onready var eixo_x: Line2D = $EixoX/Line2D


var desenhando := true
var progresso := 0.0


func _ready():

	eixo_x.width = 10

	eixo_x.clear_points()

	# começa no início do eixo
	eixo_x.add_point(
		Vector2(-limite_negativo * distancia, 0)
	)



func _process(delta):

	if not desenhando:
		return


	progresso += velocidade_desenho * delta


	var x_atual = (
		-limite_negativo * distancia
	) + progresso


	eixo_x.add_point(
		Vector2(x_atual,0)
	)


	# terminou o desenho
	if x_atual >= limite_positivo * distancia:

		desenhando = false

		print("Eixo X criado")
