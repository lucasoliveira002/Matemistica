extends Node2D

@onready var texto_dash: Label = $TextoDash
@onready var player = get_tree().get_first_node_in_group("player")

var tutorial_dash_ativo := true
var tempo := 0.0

func _ready():
	player.deu_dash_na_agua.connect(esconder_tutorial)

func _process(delta):
	if player == null or not texto_dash.visible:
		return

	if player.in_water:
		tempo += delta

		var escala_x = 1.0 + sin(tempo * 2.0) * 0.02
		var escala_y = 1.0 + cos(tempo * 2.5) * 0.03
		texto_dash.scale = Vector2(escala_x, escala_y)

		texto_dash.rotation = sin(tempo * 1.8) * 0.02
		texto_dash.modulate.a = 0.9 + sin(tempo * 3.0) * 0.05


func esconder_tutorial():
	if not tutorial_dash_ativo:
		return
	tutorial_dash_ativo = false

	var tween = create_tween()
	tween.tween_property(
		texto_dash,
		"modulate:a",
		0.0,
		0.5
	)
	await tween.finished
	texto_dash.visible = false
