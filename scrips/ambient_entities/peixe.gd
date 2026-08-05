extends CharacterBody2D

@export var textura_peixe: Texture2D

@export var velocidade := 50.0
@export var frequencia_onda := 2.0
@export var amplitude_onda := 0.8

@export var limite_horizontal := 150.0
@export var limite_vertical := 80.0
@export var forca_retorno := 80.0

@export var suavidade_rotacao := 0.1
@export var intensidade_inclinacao := 0.002

var tempo := 0.0

var direcao_x := 1.0
var pos_inicial := Vector2.ZERO


func _ready():
	if textura_peixe:
		$Sprite2D.texture = textura_peixe
	
	pos_inicial = global_position

	direcao_x = [-1, 1].pick_random()


func _physics_process(delta):
	tempo += delta

	if $WallDetector.is_colliding():
		direcao_x *= -1
	
	var movimento = Vector2(
		direcao_x,
		sin(tempo * frequencia_onda) * amplitude_onda
	).normalized() * velocidade

	if global_position.x > pos_inicial.x + limite_horizontal:
		direcao_x = -1
	
	if global_position.x < pos_inicial.x - limite_horizontal:
		direcao_x = 1
	
	if global_position.y > pos_inicial.y + limite_vertical:
		movimento.y -= forca_retorno
	
	if global_position.y < pos_inicial.y - limite_vertical:
		movimento.y += forca_retorno

	velocity = velocity.lerp(movimento, 0.08)
	move_and_slide()
	
	if velocity.x != 0:
		$Sprite2D.flip_h = velocity.x > 0
	
	var inclinacao_alvo = velocity.y * intensidade_inclinacao
	
	$Sprite2D.rotation = lerp(
		$Sprite2D.rotation,
		inclinacao_alvo,
		suavidade_rotacao
	)
	

	$WallDetector.target_position = Vector2(direcao_x * 30, 0)
