extends Area2D

const NEXT_LEVEL := "res://scene/geometria.tscn"
const NOME_FASE := "geometria"

@onready var sprite: Sprite2D = $Sprite2D
@onready var label: Label = $Label
@onready var detector: Area2D = $AreaDeteccao

var mostrando_texto := false


func _ready():
	add_to_group("portal")
	atualizar_estado()
	label.visible = false


func atualizar_estado():
	var desbloqueado = Globals.fases_desbloqueadas.has(NOME_FASE)

	if sprite:
		sprite.modulate = Color.WHITE if desbloqueado else Color(0.5, 0.5, 0.5, 1.0)


func _on_body_entered(body: Node2D):
	if not body.is_in_group("player"):
		return

	mostrar_nome()

	if not Globals.fases_desbloqueadas.has(NOME_FASE):
		print("Portal bloqueado:", NOME_FASE)
		return

	print("Entrando:", NOME_FASE)
	get_tree().change_scene_to_file(NEXT_LEVEL)

func _on_area_deteccao_body_entered(body: Node2D):
	if not body.is_in_group("player"):
		return

	mostrar_nome()

func mostrar_nome():
	if mostrando_texto:
		return

	mostrando_texto = true

	var texto_final = label.text
	label.text = ""
	label.visible = true
	label.modulate.a = 1.0

	for letra in texto_final:
		label.text += letra
		await get_tree().create_timer(0.08).timeout

	await get_tree().create_timer(1.5).timeout

	var tween = create_tween()
	tween.tween_property(label, "modulate:a", 0.0, 0.3)

	await tween.finished

	label.visible = false
	label.text = texto_final
	mostrando_texto = false
