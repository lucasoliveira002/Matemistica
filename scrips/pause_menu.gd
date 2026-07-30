extends CanvasLayer

func _ready() -> void:
	visible = false
	get_tree().paused = false


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if get_tree().paused:
			visible = false
			get_tree().paused = false
		else:
			visible = true
			get_tree().paused = true


func _on_voltar_pressed() -> void:
	visible = false
	get_tree().paused = false


func _on_sair_pressed() -> void:
	get_tree().quit()


func _on_lobby_pressed() -> void:
	get_tree().paused = false
	
	await get_tree().process_frame
	
	Globals.coins = 0
	
	var hud = get_node_or_null("/root/HUD")
	if hud:
		hud.reset_time()
	
	Globals.cancelar_fase()
	var err = get_tree().change_scene_to_file("res://scene/lobby.tscn")
	print("Scene change result:", err)


func _on_reininciar_pressed() -> void:
	get_tree().paused = false

	Globals.coins = 0
	Globals.score = Globals.score_at_start

	var hud = get_node("/root/HUD")
	if hud:
		hud.reset_time()

	get_tree().reload_current_scene()
