extends AnimatableBody2D

@export var required_power: int = 1  
@export var move_speed: float = 0.5   
@export var distance: Vector2 = Vector2(0, -270) 

@onready var label: Label = $Label
@onready var initial_position: Vector2 = global_position
@onready var target_position: Vector2 = global_position + distance

var is_active: bool = false
var progress: float = 0.0

func _ready() -> void:
	label.text = "Min: " + str(required_power)
	label.modulate = Color.RED

func _physics_process(delta: float) -> void:
	# Agora processamos o movimento baseando-se se ela deve subir ou descer
	move_platform(delta)

func move_platform(delta: float) -> void:
	if is_active:
		# Se estiver ativa (player dentro), o progresso avança em direção a 1.0
		progress += delta * move_speed
	else:
		# Se não estiver ativa (player fora), o progresso recua em direção a 0.0
		progress -= delta * move_speed
	
	# Garante que o progresso fique estritamente entre 0.0 e 1.0
	progress = clamp(progress, 0.0, 1.0)
	
	# Aplica a interpolação linear na posição
	global_position = initial_position.lerp(target_position, progress)
	
	# Controla a visibilidade do texto baseado no progresso
	if progress >= 1.0:
		label.visible = false 
	else:
		label.visible = true

func _on_activation_area_body_entered(body: Node2D) -> void:
	# Verifica se o corpo que entrou tem o atributo ou método de poder
	if "power" in body or body.has_method("absorb_power"):
		if body.power >= required_power:
			is_active = true
			label.modulate = Color.GREEN 
		else:
			label.modulate = Color.RED
			print("Poder insuficiente!")

func _on_activation_area_body_exited(body: Node2D) -> void:
	# Quando o corpo sai da área, desativamos a plataforma para ela começar a voltar
	if "power" in body or body.has_method("absorb_power"):
		is_active = false
		label.modulate = Color.RED
