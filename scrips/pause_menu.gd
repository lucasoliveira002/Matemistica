extends CanvasLayer

@onready var linha = $Linha
@onready var box = $Box
@onready var menu = $Menu
@onready var aviso = $Aviso

var linha_pos_final: Vector2
var box_pos_final: Vector2
var menu_pos_final: Vector2

var distancia = 1000

var tween_aviso: Tween

func _ready() -> void:
	visible = false
	get_tree().paused = false
	
	aviso.modulate.a = 0.0
	
	# Guarda posições finais
	linha_pos_final = linha.position
	box_pos_final = box.position
	menu_pos_final = menu.position
	
	# Coloca elementos fora da tela
	linha.position.x -= distancia
	box.position.x += distancia
	menu.position.x += distancia


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if get_tree().paused:
			fechar_pause()
		else:
			abrir_pause()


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
	var cena_atual = get_tree().current_scene.scene_file_path
	
	if cena_atual == "res://scene/tutorial.tscn":
		mostrar_aviso()
		return
	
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

func mostrar_aviso() -> void:
	if tween_aviso:
		tween_aviso.kill()
	
	aviso.visible = true
	aviso.modulate.a = 0.0
	
	tween_aviso = create_tween()
	tween_aviso.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	
	tween_aviso.tween_property(
		aviso,
		"modulate:a",
		1.0,
		0.3
	)
	
	tween_aviso.tween_interval(2.0)
	
	tween_aviso.tween_property(
		aviso,
		"modulate:a",
		0.0,
		0.4
	)
	
	await tween_aviso.finished
	aviso.visible = false
