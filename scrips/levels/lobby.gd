extends Node2D

func _ready():
	Globals.iniciar_fase()
	Globals.in_level = false
	Globals.coins = 0
	
	await get_tree().process_frame
	print(get_tree().get_nodes_in_group("portal").size())
	
	for portal in get_tree().get_nodes_in_group("portal"):
		portal.atualizar_estado()

	
