extends CanvasLayer

func _ready():
	print("HUD2 ATIVO")
	
func _on_button_up_button_down():
	Input.action_press("up")

func _on_button_up_button_up():
	Input.action_release("up")


func _on_button_down_button_down():
	Input.action_press("down")

func _on_button_down_button_up():
	Input.action_release("down")


func _on_button_left_button_down():
	Input.action_press("left")

func _on_button_left_button_up():
	Input.action_release("left")


func _on_button_right_button_down():
	Input.action_press("right")

func _on_button_right_button_up():
	Input.action_release("right")
	
func _on_button_espace_button_down():
	Input.action_press("jump")
	Input.action_release("jump")

	get_node("/root/Debug") # ignore se não tiver debug aqui
	Input.action_press("water_dash")
	Input.action_release("water_dash")
	
func _on_button_interact_button_down():
	Input.action_press("interact")
	Input.action_release("interact")
	
func _on_button_pause_button_down():
	var pause_menu = get_tree().get_first_node_in_group("pause_menu")

	if pause_menu == null:
		print("❌ PauseMenu não encontrado na cena atual")
		return

	if pause_menu.visible:
		pause_menu.fechar_pause()
	else:
		pause_menu.abrir_pause()

func _on_button_pause_button_up():
	Input.action_release("pause")
	
func _on_button_debug_button_down():
	var event = InputEventAction.new()
	event.action = "debug_toggle"
	event.pressed = true
	Input.parse_input_event(event)
