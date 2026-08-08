extends Area2D

const SOUND_TEST_SCENE := preload("res://ui/sound_test.tscn")

@onready var label: Label = $Label

var mostrando_texto := false


func _ready():
	label.visible = false


# ==========================================
# ÁREA PRINCIPAL
# ==========================================

func _on_body_entered(body: Node2D):
	if not body.is_in_group("player"):
		return

	mostrar_nome()
	abrir_sound_test()


# ==========================================
# ÁREA DE DETECÇÃO
# ==========================================

func _on_area_deteccao_body_entered(body: Node2D):
	if not body.is_in_group("player"):
		return

	mostrar_nome()


# ==========================================
# ABRIR SOUND TEST
# ==========================================

func abrir_sound_test():
	print("Abrindo Sound Test")

	var tela = SOUND_TEST_SCENE.instantiate()
	get_tree().current_scene.add_child(tela)


# ==========================================
# MOSTRAR NOME
# ==========================================

func mostrar_nome():
	if mostrando_texto:
		return

	mostrando_texto = true

	var texto_final := label.text

	label.text = ""
	label.visible = true
	label.modulate.a = 1.0

	for letra in texto_final:
		label.text += letra
		await get_tree().create_timer(0.08).timeout

	await get_tree().create_timer(1.5).timeout

	var tween := create_tween()
	tween.tween_property(label, "modulate:a", 0.0, 0.3)

	await tween.finished

	label.visible = false
	label.text = texto_final
	mostrando_texto = false
