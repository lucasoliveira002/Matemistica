extends Node2D

@export var distancia := 30
@export var limite_negativo := 20
@export var limite_positivo := 30

@export var player: Node2D


var numeros = []


func _ready():
	criar_numeros_x()
	criar_numeros_y()



func criar_numeros_x():

	for i in range(-limite_negativo, limite_positivo + 1):

		var numero = Label.new()

		numero.text = str(i)

		configurar_numero(numero)

		numero.position = Vector2(
			i * distancia,
			20
		)

		numero.scale = Vector2(0.8, 0.8)

		numero.self_modulate.a = 0.0

		numero.set_meta("valor", i)
		numero.set_meta("descoberto", false)

		add_child(numero)

		numeros.append(numero)



func criar_numeros_y():

	for i in range(-limite_negativo, limite_positivo + 1):

		if i == 0:
			continue

		var numero = Label.new()

		numero.text = str(i)

		configurar_numero(numero)

		numero.position = Vector2(
			-30,
			-i * distancia
		)

		numero.scale = Vector2(0.8, 0.8)

		numero.self_modulate.a = 1.0

		add_child(numero)



func _process(_delta):

	if player == null:
		return

	for numero in numeros:

		var valor = numero.get_meta("valor")
		var posicao = valor * distancia

		var perto = abs(player.position.x - posicao) < distancia * 0.5

		if perto:

			if numero.get_meta("descoberto") == false:
				descobrir_numero(numero)

			brilho_forte(numero)

		elif numero.get_meta("descoberto"):

			brilho_fraco(numero)

func descobrir_numero(numero):

	numero.set_meta("descoberto", true)

	var tween = create_tween()

	tween.tween_property(
		numero,
		"self_modulate:a",
		1.0,
		0.4
	)

	tween.parallel().tween_property(
		numero,
		"scale",
		Vector2(1.5,1.5),
		0.2
	)

	tween.tween_property(
		numero,
		"scale",
		Vector2(0.8,0.8),
		0.2
	)
	
func brilho_forte(numero):

	var tween = create_tween()

	tween.tween_property(
		numero,
		"scale",
		Vector2(1.1,1.1),
		0.15
	)

	tween.tween_property(
		numero,
		"scale",
		Vector2(0.8,0.8),
		0.15
	)



func brilho_fraco(numero):

	var tween = create_tween()

	tween.tween_property(
		numero,
		"self_modulate:a",
		0.7,
		0.3
	)



func configurar_numero(numero):

	var estilo = LabelSettings.new()

	estilo.outline_size = 6
	estilo.outline_color = Color.BLACK

	numero.label_settings = estilo
