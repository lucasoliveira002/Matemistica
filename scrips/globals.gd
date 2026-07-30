extends Node


var score := 0
var score_at_start := 0
var coins := 0
var level_time := 0.0
var level_time_limit := 300.0 
var in_level := false


func iniciar_fase():
	score_at_start = score
	coins = 0
	level_time = 0.0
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
