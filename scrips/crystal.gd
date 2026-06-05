extends Area2D

var tempo := 0.0
var amplitude := 10.0
var velocidade := 2.0
var posicao_inicial := Vector2.ZERO

var coletado := false

func _ready() -> void:
	posicao_inicial = position

func _process(delta: float) -> void:
	if coletado:
		return
	
	tempo += delta * velocidade
	
	# 🔹 Flutuação
	position.y = posicao_inicial.y + sin(tempo) * amplitude
	
	# 🔹 Brilho (sem transparência, só intensidade)
	var brilho = (sin(tempo * 3.0) + 1.0) / 2.0
	modulate = Color(1.0, 1.0, 0.8 + brilho * 0.2)  # tom levemente dourado
	
	# 🔹 Animação leve (escala pulsando)
	var escala = 1.0 + sin(tempo * 2.0) * 0.05
	scale = Vector2(escala, escala)
	
	# 🔹 Rotação suave
	rotation += delta * 0.5


func _on_body_entered(body: Node2D) -> void:
	if coletado:
		return
	
	coletado = true
	
	# 🔹 Animação ao coletar
	var tween = create_tween()
	tween.set_parallel(true)
	
	# sobe
	tween.tween_property(self, "position:y", position.y - 30, 0.3)
	
	# aumenta e depois some
	tween.tween_property(self, "scale", Vector2(1.5, 1.5), 0.3)
	tween.tween_property(self, "modulate:a", 0.0, 0.3)
	
	await tween.finished
	
	queue_free()
