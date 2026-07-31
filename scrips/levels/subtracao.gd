extends Node2D

const NOME_FASE := "subtracao"

@export var proxima_fase: PackedScene

func _ready() -> void:
	Globals.iniciar_fase()
	Globals.in_level = true
	Globals.coins = 0
	add_to_group("level")
	
	Globals.desbloquear_fase(NOME_FASE)

	print("FASE ATUAL:", scene_file_path)
	print("PROXIMA FASE:", proxima_fase)

func ir_para_proxima_fase():
	if proxima_fase:
		print("Indo para próxima fase...")
		get_tree().change_scene_to_packed(proxima_fase)
	else:
		print("ERRO: Próxima fase não definida!")
