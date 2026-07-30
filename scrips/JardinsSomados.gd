extends Node2D

const TITLE_CARD = preload("res://entities/TitleCard.tscn")

@export var proxima_fase: PackedScene

func _ready() -> void:
	Globals.iniciar_fase()
	Globals.in_level = true
	Globals.coins = 0
	add_to_group("level")

	var intro = TITLE_CARD.instantiate()
	add_child(intro)

	intro.iniciar_entrada("Jardins Somados", "ACT 1")

	print("FASE ATUAL:", scene_file_path)
	print("PROXIMA FASE:", proxima_fase)

func ir_para_proxima_fase():
	if proxima_fase:
		print("Indo para próxima fase...")
		get_tree().change_scene_to_packed(proxima_fase)
	else:
		print("ERRO: Próxima fase não definida!")
