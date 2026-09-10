extends CanvasLayer

@export var sons: Array[AudioStream]

@export var imagem_codigo_1: Texture2D
@export var imagem_codigo_2: Texture2D
@export var imagem_codigo_3: Texture2D

@export var som_codigo_secreto: AudioStream
@export var som_paysandu: AudioStream

@onready var player: AudioStreamPlayer = $AudioStreamPlayer
@onready var label_numero: Label = $LabelNumero
@onready var botao_avancar: Button = $ButtonAvancar
@onready var botao_voltar: Button = $ButtonVoltar
@onready var botao_tocar: Button = $ButtonTocar
@onready var botao_sair: Button = $ButtonSair
@onready var imagem_segredo: TextureRect = $ImagemSegredo
@onready var audio_codigo_secreto: AudioStreamPlayer = $AudioCodigoSecreto
@onready var audio_paysandu: AudioStreamPlayer = $Paysandu


var indice := 0
var codigo_digitado: Array[int] = []


func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().paused = true

	imagem_segredo.visible = false

	configurar_botoes()
	atualizar_ui()


func _input(event):
	if event.is_action_pressed("ui_right"):
		_on_button_avancar_pressed()

	if event.is_action_pressed("ui_left"):
		_on_button_voltar_pressed()

	if event.is_action_pressed("ui_accept"):
		tocar()

	if event.is_action_pressed("ui_cancel"):
		_on_button_sair_pressed()


# ==========================================
# INTERFACE
# ==========================================

func atualizar_ui():
	label_numero.text = "NO. %02d" % (indice + 1)


# ==========================================
# AVANÇAR
# ==========================================

func _on_button_avancar_pressed():
	if sons.is_empty():
		return

	indice += 1

	if indice >= sons.size():
		indice = 0

	atualizar_ui()


# ==========================================
# VOLTAR
# ==========================================

func _on_button_voltar_pressed():
	if sons.is_empty():
		return

	indice -= 1

	if indice < 0:
		indice = sons.size() - 1

	atualizar_ui()


# ==========================================
# TOCAR SOM
# ==========================================

func _on_button_tocar_pressed():
	tocar()


func tocar():
	if sons.is_empty():
		return

	if indice >= sons.size():
		return

	player.stream = sons[indice]
	player.play()

	# O índice começa em 0, mas o código secreto
	# utiliza os números começando em 1.
	registrar_codigo(indice + 1)


# ==========================================
# SAIR
# ==========================================

func _on_button_sair_pressed():
	get_tree().paused = false
	queue_free()


# ==========================================
# CÓDIGOS SECRETOS
# ==========================================

func registrar_codigo(numero: int):
	codigo_digitado.append(numero)

	# Mantém somente os últimos 6 números digitados.
	if codigo_digitado.size() > 6:
		codigo_digitado.pop_front()

	verificar_codigo()


func verificar_codigo():

	# ==========================================
	# CÓDIGO 1
	# 3 → 1 → 4
	# ==========================================

	if codigo_digitado == [3, 1, 4]:

		tocar_som_codigo()

		if imagem_codigo_1:
			mostrar_imagem_secreta(imagem_codigo_1)

		codigo_digitado.clear()


	# ==========================================
	# CÓDIGO 2
	# 2 → 7 → 9
	# ==========================================

	elif codigo_digitado == [2, 7, 9]:

		tocar_som_codigo()

		if imagem_codigo_2:
			mostrar_imagem_secreta(imagem_codigo_2)

		codigo_digitado.clear()


	# ==========================================
	# CÓDIGO 3 — PAYSANDU
	# 1 → 11 → 4
	# ==========================================

	elif codigo_digitado == [1, 11, 4]:

		tocar_som_paysandu()

		if imagem_codigo_3:
			mostrar_imagem_secreta(imagem_codigo_3)

		codigo_digitado.clear()


	# ==========================================
	# CÓDIGO 4 — LIBERAR TODAS AS FASES
	# 9 → 9 → 9
	# ==========================================

	elif codigo_digitado == [9, 9, 9]:

		tocar_som_codigo()

		Globals.liberar_todas_as_fases()

		print("Todas as fases foram liberadas!")

		codigo_digitado.clear()


	# ==========================================
	# CÓDIGO 5 — IR PARA A CIDADE
	# 2 → 1 → 2
	# ==========================================

	elif codigo_digitado == [2, 1, 2]:

		tocar_som_codigo()

		get_tree().change_scene_to_file("res://scene/cidade.tscn")

		print("Fase da cidade")

		codigo_digitado.clear()


# ==========================================
# SOM DO CÓDIGO SECRETO
# ==========================================

func tocar_som_codigo():

	if som_codigo_secreto == null:
		print("Som do código secreto não foi configurado!")
		return

	audio_codigo_secreto.stream = som_codigo_secreto
	audio_codigo_secreto.play()


# ==========================================
# SOM DO PAYSANDU
# ==========================================

func tocar_som_paysandu():

	if som_paysandu == null:
		print("Som do Paysandu não foi configurado!")
		return

	audio_paysandu.stream = som_paysandu
	audio_paysandu.play()


# ==========================================
# MOSTRAR IMAGEM SECRETA
# ==========================================

func mostrar_imagem_secreta(textura: Texture2D):

	imagem_segredo.texture = textura
	imagem_segredo.visible = true

	await get_tree().create_timer(3.0).timeout

	imagem_segredo.visible = false
	imagem_segredo.texture = null


# ==========================================
# ESTILO DOS BOTÕES
# ==========================================

func configurar_botoes():

	var botoes = [
		botao_avancar,
		botao_voltar,
		botao_tocar,
		botao_sair
	]

	for botao in botoes:
		aplicar_estilo(botao)


func aplicar_estilo(botao: Button):

	botao.add_theme_color_override(
		"font_color",
		Color("#FFFFFF")
	)

	botao.add_theme_color_override(
		"font_hover_color",
		Color("#35E6FF")
	)

	botao.add_theme_color_override(
		"font_pressed_color",
		Color("#FFFFFF")
	)

	botao.add_theme_color_override(
		"font_focus_color",
		Color("#FFFFFF")
	)


	# ==========================================
	# BOTÃO NORMAL
	# ==========================================

	var normal := StyleBoxFlat.new()

	normal.bg_color = Color("#168BFF")

	normal.border_width_left = 3
	normal.border_width_right = 3
	normal.border_width_top = 3
	normal.border_width_bottom = 3

	normal.border_color = Color("#063B78")

	normal.corner_radius_top_left = 12
	normal.corner_radius_top_right = 12
	normal.corner_radius_bottom_left = 12
	normal.corner_radius_bottom_right = 12

	normal.content_margin_left = 15
	normal.content_margin_right = 15
	normal.content_margin_top = 8
	normal.content_margin_bottom = 8

	botao.add_theme_stylebox_override(
		"normal",
		normal
	)


	# ==========================================
	# BOTÃO HOVER
	# ==========================================

	var hover := normal.duplicate()

	hover.bg_color = Color("#35E6FF")
	hover.border_color = Color("#FFFFFF")

	botao.add_theme_stylebox_override(
		"hover",
		hover
	)


	# ==========================================
	# BOTÃO PRESSIONADO
	# ==========================================

	var pressed := normal.duplicate()

	pressed.bg_color = Color("#063B78")
	pressed.border_color = Color("#35E6FF")

	botao.add_theme_stylebox_override(
		"pressed",
		pressed
	)


	# ==========================================
	# BOTÃO COM FOCO
	# ==========================================

	var focus := normal.duplicate()

	focus.border_width_left = 4
	focus.border_width_right = 4
	focus.border_width_top = 4
	focus.border_width_bottom = 4

	focus.border_color = Color("#35E6FF")

	botao.add_theme_stylebox_override(
		"focus",
		focus
	)
