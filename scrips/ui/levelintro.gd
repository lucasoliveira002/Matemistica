extends CanvasLayer

@onready var top = $Control/ColorRectTop
@onready var middle = $Control/ColorRectMiddle
@onready var bottom = $Control/ColorRectBottom

@onready var title = $Control/TitleLabel
@onready var theme = $Control/ThemeLabel


@export var fase_nome := "Floresta dos Números"
@export var fase_tema := "Operações Básicas"


func _ready():

	title.text = fase_nome
	theme.text = fase_tema

	visible = true

	get_tree().paused = true

	show_intro()

func show_intro():

	top.position.x = -2000
	middle.position.x = 2000
	bottom.position.x = -2000
	
	title.modulate.a = 0
	theme.modulate.a = 0

	var tween = create_tween()

	tween.tween_property(
		top,
		"position:x",
		0,
		0.5
	)

	tween.parallel().tween_property(
		middle,
		"position:x",
		0,
		0.6
	)

	tween.parallel().tween_property(
		bottom,
		"position:x",
		0,
		0.7
	)


	await tween.finished


	# texto aparece

	var text_tween = create_tween()

	text_tween.tween_property(
		title,
		"modulate:a",
		1,
		0.3
	)

	text_tween.parallel().tween_property(
		theme,
		"modulate:a",
		1,
		0.3
	)


	await get_tree().create_timer(1.2).timeout



	hide_intro()



func hide_intro():

	var tween = create_tween()


	# saída em ordem diferente

	tween.tween_property(
		middle,
		"position:x",
		-2000,
		0.5
	)


	tween.parallel().tween_property(
		top,
		"position:x",
		2000,
		0.6
	)


	tween.parallel().tween_property(
		bottom,
		"position:x",
		2000,
		0.7
	)


	await tween.finished


	get_tree().paused = false

	queue_free()
