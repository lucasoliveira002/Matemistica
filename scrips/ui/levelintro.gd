extends CanvasLayer

@onready var top = $Control/ColorRectTop
@onready var middle = $Control/ColorRectMiddle
@onready var bottom = $Control/ColorRectBottom

@onready var title = $Control/TitleLabel
@onready var theme = $Control/ThemeLabel

@export var fase_nome := "Floresta dos Números"
@export var fase_tema := "Operações Básicas"

# Referência para o player
var Player: CharacterBody2D


func _ready():
	title.text = fase_nome
	theme.text = fase_tema
	visible = true

	# Procura o Player na cena (grupo 'player') e congela a movimentação dele
	Player = get_tree().get_first_node_in_group("player")
	if Player and "pode_mover" in Player:
		Player.pode_mover = false

	show_intro()


func show_intro():
	top.position.x = -2000
	middle.position.x = 2000
	bottom.position.x = -2000
	
	title.modulate.a = 0
	theme.modulate.a = 0

	var tween = create_tween()
	tween.tween_property(top, "position:x", 0, 0.5)
	tween.parallel().tween_property(middle, "position:x", 0, 0.6)
	tween.parallel().tween_property(bottom, "position:x", 0, 0.7)

	await tween.finished

	var text_tween = create_tween()
	text_tween.tween_property(title, "modulate:a", 1.0, 0.3)
	text_tween.parallel().tween_property(theme, "modulate:a", 1.0, 0.3)

	await text_tween.finished
	await get_tree().create_timer(1.2).timeout

	hide_intro()


func hide_intro():
	var tween = create_tween()

	tween.tween_property(title, "modulate:a", 0.0, 0.2)
	tween.parallel().tween_property(theme, "modulate:a", 0.0, 0.2)

	tween.parallel().tween_property(middle, "position:x", -2000, 0.5)
	tween.parallel().tween_property(top, "position:x", 2000, 0.6)
	tween.parallel().tween_property(bottom, "position:x", 2000, 0.7)

	await tween.finished

	# Libera a movimentação do Player novamente
	if Player and "pode_mover" in Player:
		Player.pode_mover = true

	queue_free()
