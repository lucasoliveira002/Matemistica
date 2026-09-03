
extends StaticBody2D

var liberada = false

@export var distancia_descer = 700
@export var tempo_descida = 2.0


func liberar():
	
	if liberada:
		return

	liberada = true

	print("Parede descendo")

	# Guarda a posição atual
	var destino = position + Vector2(0, distancia_descer)

	var tween = create_tween()

	tween.set_trans(Tween.TRANS_QUAD)
	tween.set_ease(Tween.EASE_IN_OUT)

	# Move a barreira lentamente para baixo
	tween.tween_property(
		self,
		"position",
		destino,
		tempo_descida
	)

	# Espera terminar o movimento
	await tween.finished

	print("Parede removida")

	# Remove a colisão depois que ela saiu do caminho
	$CollisionShape2D.queue_free()
