extends Area2D

@export var speed := 150.0
@export var distancia_maxima := 250.0
@export var velocidade_rotacao := 360.0 # Graus por segundo

var direction := Vector2.ZERO
var distancia_percorrida := 0.0
var destruido := false


func _physics_process(delta):
	if destruido:
		return

	var movimento = direction.normalized() * speed * delta

	position += movimento
	distancia_percorrida += movimento.length()

	# Faz o projétil girar
	rotation_degrees += velocidade_rotacao * delta

	if distancia_percorrida >= distancia_maxima:
		desintegrar()


func _on_body_entered(body):
	if destruido:
		return

	# Atingiu o jogador
	if body.is_in_group("player"):
		body.take_damage()

	# Qualquer colisão destrói o projétil
	desintegrar()


func desintegrar():
	if destruido:
		return

	destruido = true
	queue_free()
