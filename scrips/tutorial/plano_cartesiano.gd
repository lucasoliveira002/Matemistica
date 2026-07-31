extends Node2D

@export var distancia := 50
@export var limite_negativo := 20
@export var limite_positivo := 30


func _ready():
	criar_numeros_x()
	criar_numeros_y()


func criar_numeros_x():
	for i in range(-limite_negativo, limite_positivo + 1):
		var numero = Label.new()

		numero.text = str(i)
		numero.position = Vector2(i * distancia, 20)

		$Numeros.add_child(numero)


func criar_numeros_y():
	for i in range(-limite_negativo, limite_positivo + 1):
		if i == 0:
			continue

		var numero = Label.new()

		numero.text = str(i)
		numero.position = Vector2(-30, -i * distancia)

		$Numeros.add_child(numero)
