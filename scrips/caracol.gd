extends CharacterBody2D

const SPEED = 30.0
const TEMPO_PARADO = 0.6   # 🔥 menor tempo parado
const TEMPO_ANDANDO = 2.0

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var ground: RayCast2D = $GroundDetector

var direction := -1
var estado := "andando"

func _ready() -> void:
	anim.play("walk")
	ciclo_movimento()

func _physics_process(delta: float) -> void:
	# Gravidade
	if not is_on_floor():
		velocity += get_gravity() * delta

	if estado == "andando":
		# 🔥 Se não tem chão na frente → vira
		if not ground.is_colliding():
			virar()
		
		velocity.x = SPEED * direction
	else:
		velocity.x = 0

	move_and_slide()


func ciclo_movimento() -> void:
	while true:
		# 🟢 ANDA
		estado = "andando"
		anim.play("walk")
		await get_tree().create_timer(TEMPO_ANDANDO).timeout
		
		# 🔴 PARA
		estado = "parado"
		anim.stop()
		await get_tree().create_timer(TEMPO_PARADO).timeout
		
		# 🔄 VIRA
		virar()


func virar():
	direction *= -1
	anim.flip_h = direction > 0
	
	# 🔥 ESSENCIAL: inverter o RayCast
	ground.target_position.x *= -1
