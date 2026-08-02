extends Area2D

@export var distancia := 30
@export var player: Node2D
@export var mundo: Node2D
@export var caminhos: Node2D
@export var flash: ColorRect
@export var plano_cartesiano: Node2D
@export var fase: Node2D

@export var tutorial: CanvasLayer
@onready var texto_pulo = tutorial.get_node("PainelTutorial/TextoPulo")
@onready var texto_posicao = tutorial.get_node("PainelTutorial/TextoPosicao")
@onready var icone_estrela = tutorial.get_node("PainelTutorial/IconeEstrela")

@export var posicoes := [
	Vector2(6,1),
	Vector2(-4,2),
	Vector2(5,3),
	Vector2(-6,4),
	Vector2(3,4),
	Vector2(-5,3)
]

@export var posicao_final := Vector2(4,2)

@onready var cauda: Line2D = $Cauda

var pontos_cauda := []
var tamanho_cauda := 12

var indice := 0
var ativa := true
var pos_base := Vector2.ZERO
var movendo := false
var evento_final := false

func _ready():

	atualizar_posicao()
	connect("body_entered",_on_body_entered)
	esconder_caminhos()
	
	if tutorial:
		tutorial.visible = false
		
	if cauda:
		cauda.clear_points()
		cauda.default_color = Color(1,1,1,0.8)
		cauda.width = 3

	if flash:
		flash.visible = true
		flash.modulate.a = 0

	if mundo:
		mundo.visible = false


func _process(_delta):

	if movendo or evento_final:
		return

	position.y = pos_base.y + sin(Time.get_ticks_msec()/200.0)*5

	atualizar_cauda()

func _input(event):
	if tutorial and tutorial.visible:
		if event.is_action_pressed("jump"):
			if texto_pulo and texto_pulo.visible:
				var tween = create_tween()
				tween.tween_property(
					texto_pulo,
					"modulate:a",
					0.0,
					0.5
				)
				await tween.finished
				texto_pulo.visible = false
			
func atualizar_cauda():

	if cauda == null:
		return

	pontos_cauda.push_front(Vector2.ZERO)

	if pontos_cauda.size() > tamanho_cauda:
		pontos_cauda.pop_back()

	cauda.clear_points()

	for ponto in pontos_cauda:
		cauda.add_point(ponto)

func atualizar_texto_posicao():
	if texto_posicao == null:
		return
	var pos = posicoes[indice]
	texto_posicao.text = "(" + str(int(pos.x)) + ", " + str(int(pos.y)) + ")"

func atualizar_posicao():
	var pos = posicoes[indice]
	position = Vector2(
		pos.x * distancia,
		-pos.y * distancia
	)
	pos_base = position
	atualizar_texto_posicao()
	
func _on_body_entered(body):

	print("ENCOSTOU:",body.name)

	if not body.is_in_group("player"):
		return

	coletar()


func coletar():

	if not ativa:
		return

	ativa = false

	print("COLETOU ESTRELA ",indice+1)

	# 👉 PRIMEIRA COLETA = MOSTRA TUTORIAL COMPLETO
	if indice == 0 and tutorial:

		tutorial.visible = true

		if texto_pulo:
			texto_pulo.visible = true

		if texto_posicao:
			texto_posicao.visible = true

		if icone_estrela:
			icone_estrela.visible = true

	var tween = create_tween()

	tween.tween_property(
		self,
		"scale",
		Vector2(1.5,1.5),
		0.15
	)

	tween.tween_property(
		self,
		"scale",
		Vector2.ZERO,
		0.15
	)

	await tween.finished

	indice += 1

	if indice >= posicoes.size():

		await iniciar_final()
		return

	atualizar_texto_posicao()

	atualizar_caminho()

	scale = Vector2.ONE

	mover_para_coordenada()

	await get_tree().create_timer(0.8).timeout

	var tween2 = create_tween()

	tween2.tween_property(
		self,
		"scale",
		Vector2.ONE,
		0.2
	)

	await tween2.finished

	ativa = true


func iniciar_final():

	print("INICIANDO TRANSFORMAÇÃO")

	evento_final = true

	esconder_caminhos()

	tamanho_cauda = 25

	scale = Vector2.ONE

	var destino = Vector2(
		posicao_final.x * distancia,
		-posicao_final.y * distancia
	)

	var tween = create_tween()

	tween.set_trans(Tween.TRANS_QUAD)
	tween.set_ease(Tween.EASE_IN_OUT)

	tween.tween_property(
		self,
		"position",
		destino,
		1.0
	)

	await tween.finished

	pos_base = destino

	await chacoalhar()


func chacoalhar():
	for i in range(60):

		var intensidade = lerpf(8,20,i/60.0)

		position = pos_base + Vector2(
			randf_range(-intensidade,intensidade),
			randf_range(-intensidade,intensidade)
		)

		await get_tree().create_timer(0.03).timeout

	position = pos_base
	await piscar_tela()
	print("MUNDO DESPERTANDO")
	if tutorial:
		tutorial.visible = false
	if get_parent().has_method("finalizar_arena"):
		get_parent().finalizar_arena()

	sair_de_cena()


func esconder_caminhos():

	if caminhos == null:
		return

	for caminho in caminhos.get_children():

		caminho.visible = false

		if caminho is TileMapLayer:
			caminho.collision_enabled = false


func mostrar_caminho(nome):

	if caminhos == null:
		return

	esconder_caminhos()

	if caminhos.has_node(nome):

		var caminho = caminhos.get_node(nome)

		caminho.visible = true
		caminho.modulate.a = 0

		if caminho is TileMapLayer:
			caminho.collision_enabled = false

		var tween = create_tween()

		tween.tween_property(
			caminho,
			"modulate:a",
			1.0,
			0.8
		)

		await tween.finished

		if caminho is TileMapLayer:
			caminho.collision_enabled = true

		print("CAMINHO ATIVADO:",nome)


func atualizar_caminho():

	if caminhos == null:
		return

	print("Atualizando caminhos. Índice:",indice)

	if indice == 2:
		mostrar_caminho("Caminho3")

	elif indice == 3:
		mostrar_caminho("Caminho4")

	elif indice == 4:
		mostrar_caminho("Caminho5")

	elif indice == 5:
		mostrar_caminho("Caminho6")


func mover_para_coordenada():

	movendo = true

	var pos = posicoes[indice]

	atualizar_texto_posicao()

	var destino = Vector2(
		clamp(pos.x,-7,7)*distancia,
		-pos.y*distancia
	)

	var tween = create_tween()

	tween.set_trans(Tween.TRANS_QUAD)
	tween.set_ease(Tween.EASE_IN_OUT)

	tween.tween_property(
		self,
		"position",
		destino,
		1.0
	)

	await tween.finished

	pos_base = destino
	movendo = false

func piscar_tela():

	if flash == null:
		return

	flash.visible = true
	flash.modulate.a = 0

	var tween = create_tween()

	tween.tween_property(
		flash,
		"modulate:a",
		1.0,
		0.15
	)

	await tween.finished


	if mundo:
		mundo.visible = true


	if plano_cartesiano:

		var tween_plano = create_tween()

		tween_plano.tween_property(
			plano_cartesiano,
			"modulate:a",
			0.0,
			0.5
		)

		await tween_plano.finished

		plano_cartesiano.visible = false


	await get_tree().create_timer(0.2).timeout


	var tween2 = create_tween()

	tween2.tween_property(
		flash,
		"modulate:a",
		0.0,
		0.5
	)

	await tween2.finished

	print("FLASH FINALIZADO")


func sair_de_cena():

	var tween_cauda = create_tween()

	tween_cauda.tween_property(
		cauda,
		"modulate:a",
		0.0,
		0.5
	)

	await tween_cauda.finished


	var tween = create_tween()

	tween.set_trans(Tween.TRANS_QUAD)
	tween.set_ease(Tween.EASE_IN_OUT)

	tween.parallel().tween_property(
		self,
		"position:y",
		position.y - 120,
		1.0
	)

	tween.parallel().tween_property(
		self,
		"modulate:a",
		0.0,
		1.0
	)

	await tween.finished

	if fase:
		fase.finalizar_arena()

	queue_free()
