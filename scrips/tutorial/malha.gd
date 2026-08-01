@tool
extends Node2D

@export var distancia := 30
@export var limite_negativo := 20
@export var limite_positivo := 30

@export var altura := 300
@export var largura := 850

@export var velocidade_eixo := 300.0


var eixo_x: Line2D

var desenhando_eixo := false
var progresso_x := 0.0


func _ready():

	criar_malha()


func criar_malha():


	# =========================
	# LINHAS VERTICAIS (EIXO Y)
	# =========================

	for x in range(-limite_negativo, limite_positivo + 1):

		var linha = Line2D.new()

		linha.width = 1

		linha.add_point(Vector2(x * distancia, -altura))
		linha.add_point(Vector2(x * distancia, altura))


		if x == 0:
			linha.width = 2
			linha.default_color = Color(1,1,1,0.8)

		else:
			linha.default_color = Color(1,1,1,0.15)


		add_child(linha)



	# =========================
	# LINHAS HORIZONTAIS (EIXO X)
	# =========================

	for y in range(-limite_negativo, limite_positivo + 1):

		var linha = Line2D.new()


		if y == 0:

			# guarda o eixo X
			eixo_x = linha

			eixo_x.width = 10
			eixo_x.default_color = Color(1.0, 1.0, 1.0, 1.0)


			# começa vazio
			eixo_x.add_point(
				Vector2(-limite_negativo * distancia, 0)
			)


			desenhando_eixo = true


		else:

			linha.width = 1

			linha.add_point(
				Vector2(-largura, y * distancia)
			)

			linha.add_point(
				Vector2(largura, y * distancia)
			)


			linha.default_color = Color(1,1,1,0.15)


			add_child(linha)


	if eixo_x:
		add_child(eixo_x)



func _process(delta):

	if not desenhando_eixo:
		return


	progresso_x += velocidade_eixo * delta


	var inicio = -limite_negativo * distancia

	var x_atual = inicio + progresso_x


	eixo_x.add_point(
		Vector2(x_atual,0)
	)


	if x_atual >= limite_positivo * distancia:

		desenhando_eixo = false

		print("Eixo X finalizado")
