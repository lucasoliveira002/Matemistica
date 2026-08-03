extends CanvasLayer

func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS

func abrir():
	visible = true
	get_tree().paused = true

func fechar():
	visible = false
	get_tree().paused = false

func _on_entendido_pressed() -> void:
	get_tree().change_scene_to_file("res://scene/lobby.tscn")
	fechar()
