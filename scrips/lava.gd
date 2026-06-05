extends Area2D

@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	# Garante que o sinal está conectado
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		# 1. Tenta encontrar o nó de animação dentro do Player
		# Ajuste o nome "AnimatedSprite2D" para o nome que você usou no seu Player
		var anim = body.get_node_or_null("AnimatedSprite2D")
		
		if anim:
			anim.play("dead") # Substitua "death" pelo nome da sua animação de morte
		
		# 2. Desativa o movimento do player para ele não continuar andando enquanto "morre"
		body.set_physics_process(false)
		
		# 3. Espera um pouco para a animação aparecer antes de resetar
		await get_tree().create_timer(1.0).timeout
		
		recarregar_fase()

func recarregar_fase() -> void:
	get_tree().reload_current_scene()
		
