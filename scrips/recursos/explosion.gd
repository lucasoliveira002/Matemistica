extends Node2D

@onready var anim := $AnimatedSprite2D
@onready var label := $Label

func _ready() -> void:
	anim.play()
	anim.animation_finished.connect(_on_animation_finished)

	_efeito_label()

func _efeito_label():
	label.scale = Vector2(0.8, 0.8)
	label.modulate.a = 1.0

	var tween = create_tween()

	# 🔹 Pop inicial
	tween.tween_property(label, "scale", Vector2(1.2, 1.2), 0.2)
	tween.tween_property(label, "scale", Vector2(1, 1), 0.2)

	# 🔹 Pega posição inicial corretamente
	var pos_inicial = label.position
	var pos_final = pos_inicial + Vector2(0, -120) # sobe pra cima

	# 🔹 Movimento suave pra cima (principal)
	tween.parallel().tween_property(label, "position", pos_final, 1.2)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_OUT)

	# 🔹 Fade mais lento e começando depois
	tween.parallel().tween_property(label, "modulate:a", 0.0, 1.0)\
		.set_delay(0.3)

func _on_animation_finished():
	queue_free()
