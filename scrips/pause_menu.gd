extends CanvasLayer


func _ready() -> void:
	visible = false
	get_tree().paused= false

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if get_tree().paused:
			visible = false
			get_tree().paused = false
		else:
			visible = true
			get_tree().paused = true


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_voltar_pressed() -> void:
	visible = false
	get_tree().paused = false


func _on_sair_pressed() -> void:
	get_tree().quit()
	


func _on_lobby_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scene/lobby.tscn")


func _on_reininciar_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
