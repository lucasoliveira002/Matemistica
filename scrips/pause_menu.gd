extends CanvasLayer

@onready var linha = $Linha
@onready var box = $Box
@onready var menu = $Menu

var linha_pos_final: Vector2
var box_pos_final: Vector2
var menu_pos_final: Vector2

var distancia = 1000


func _ready() -> void:
	add_to_group("pause_menu")
	visible = false
	get_tree().paused = false
	
	# Guarda posições finais
	linha_pos_final = linha.position
	box_pos_final = box.position
	menu_pos_final = menu.position
	
	# Coloca elementos fora da tela
	linha.position.x -= distancia
	box.position.x += distancia
	menu.position.x += distancia


func _on_button_pause_button_down():
	var pause_menu = get_node("/root/PAUSE") # ou caminho real do seu pause

	if pause_menu.visible:
		pause_menu.fechar_pause()
	else:
		pause_menu.abrir_pause()


func abrir_pause():
	visible = true
	get_tree().paused = true
	
	var tween = create_tween()
	tween.set_parallel(true)
	
	# Linha vem da esquerda
	tween.tween_property(
		linha,
		"position",
		linha_pos_final,
		0.2
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	
	# Box vem da direita
	tween.tween_property(
		box,
		"position",
		box_pos_final,
		0.2
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	
	# Botões acompanham o Box
	tween.tween_property(
		menu,
		"position",
		menu_pos_final,
		0.2
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func fechar_pause():
	
	var tween = create_tween()
	tween.set_parallel(true)
	
	# Linha volta para esquerda
	tween.tween_property(
		linha,
		"position",
		linha_pos_final - Vector2(distancia,0),
		0.2
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	
	# Box volta para direita
	tween.tween_property(
		box,
		"position",
		box_pos_final + Vector2(distancia,0),
		0.2
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	
	# Menu acompanha
	tween.tween_property(
		menu,
		"position",
		menu_pos_final + Vector2(distancia,0),
		0.2
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	
	await tween.finished
	
	visible = false
	get_tree().paused = false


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
