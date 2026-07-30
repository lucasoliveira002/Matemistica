extends CanvasLayer

@onready var title = $Control/Title
@onready var coins_label = $Control/CoinsBonus
@onready var time_label = $Control/TimeBonus
@onready var total_label = $Control/TotalScore

var pos_title
var pos_coins
var pos_time
var pos_total

func _ready():
	visible = false
	pos_title = title.position
	pos_coins = coins_label.position
	pos_time = time_label.position
	pos_total = total_label.position

func mostrar_resultado():
	visible = true

	var bonus_moedas = Globals.coins * 10
	var tempo_restante = Globals.level_time_limit - Globals.level_time

	if tempo_restante < 0:
		tempo_restante = 0

	var bonus_tempo = int(tempo_restante * 10)
	var total = bonus_moedas + bonus_tempo

	title.position = pos_title
	coins_label.position = pos_coins
	time_label.position = pos_time
	total_label.position = pos_total

	title.position.x -= 600
	time_label.position.x -= 600
	coins_label.position.x += 600
	total_label.position.x += 600

	var tween = create_tween()
	tween.set_parallel(true)

	tween.tween_property(title,"position:x",pos_title.x,0.6).set_trans(Tween.TRANS_BACK)
	tween.tween_property(time_label,"position:x",pos_time.x,0.8).set_trans(Tween.TRANS_BACK)
	tween.tween_property(coins_label,"position:x",pos_coins.x,0.7).set_trans(Tween.TRANS_BACK)
	tween.tween_property(total_label,"position:x",pos_total.x,0.9).set_trans(Tween.TRANS_BACK)

	await tween.finished

	await animar_numero(coins_label,"Moedas Bonus: ",bonus_moedas,1.0).finished
	await animar_numero(time_label,"Tempo Bonus: ",bonus_tempo,1.0).finished
	await animar_numero(total_label,"Total: ",total,1.5).finished

	Globals.score += total

	await get_tree().create_timer(2.5).timeout

	print("Chamando troca de fase...")

	var fase = get_tree().get_first_node_in_group("level")

	print(fase)
	print(fase != null and fase.has_method("ir_para_proxima_fase"))

	if fase and fase.has_method("ir_para_proxima_fase"):
		fase.ir_para_proxima_fase()
	else:
		print("Fase não encontrada ou sem método!")




func animar_numero(label: Label, texto: String, valor_final: int, duracao: float):
	var tween = create_tween()
	tween.tween_method(
		func(valor):
			label.text = texto + str(int(valor)),
		0,
		valor_final,
		duracao
	)
	return tween
