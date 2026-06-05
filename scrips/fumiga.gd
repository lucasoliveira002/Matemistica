extends CharacterBody2D

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	anim.play("idle")

func _physics_process(delta: float) -> void:
	# Gravidade (pra não ficar flutuando se tiver plataforma)
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	# Não se move
	velocity.x = 0
	
	move_and_slide()
