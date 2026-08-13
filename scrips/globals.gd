extends Node

var score := 0
var score_at_start := 0
var coins := 0
var level_time := 0.0
var level_time_limit := 300.0
var in_level := false
var morreu_ultima_tentativa := false
var musica_atual: Node = null

var fases_desbloqueadas := ["numeros"]

func iniciar_fase():
	score_at_start = score
	coins = 0

	if not morreu_ultima_tentativa:
		level_time = 0.0

	morreu_ultima_tentativa = false
	in_level = true

func finalizar_fase():
	var bonus_moedas = coins * 10
	var tempo_restante = level_time_limit - level_time
	if tempo_restante < 0:
		tempo_restante = 0
	var bonus_tempo = int(tempo_restante * 10)
	var total_bonus = bonus_moedas + bonus_tempo
	score += total_bonus
	coins = 0
	level_time = 0.0
	in_level = false
	return total_bonus

func cancelar_fase():
	score = score_at_start
	coins = 0
	level_time = 0.0
	in_level = false

func desbloquear_fase(nome_fase: String):
	if not fases_desbloqueadas.has(nome_fase):
		fases_desbloqueadas.append(nome_fase)
		print("Desbloqueou:", nome_fase)

func liberar_todas_as_fases():
	var todas_as_fases := [
		"numeros",
		"soma",
		"subtracao",
		"divisao",
		"geometria",
		"multiplicacao"
	]

	for fase in todas_as_fases:
		if not fases_desbloqueadas.has(fase):
			fases_desbloqueadas.append(fase)

	print("Todas as fases foram desbloqueadas!")

func morrer_na_fase():
	score = score_at_start
	coins = 0
	in_level = true
	morreu_ultima_tentativa = true
	
func tocar_musica(player: Node):
	if musica_atual and musica_atual != player:
		musica_atual.stop()

	musica_atual = player

	if musica_atual:
		musica_atual.play()


func parar_musica():
	if musica_atual:
		musica_atual.stop()
		musica_atual = null
