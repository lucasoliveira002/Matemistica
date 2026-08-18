extends Control

@onready var coin_couter: Label = $containererer/coinscontainer/coin_couter
@onready var coin_label: Label = $containererer/coinscontainer/coin_label
@onready var score_couter_2: Label = $containererer/scorecontainer/score_couter2
@onready var time_label: Label = $MarginContainer/timecontainer/time_label
@onready var time_counter: Label = $MarginContainer/timecontainer/time_counter

var blink_timer := 0.0
var red_state := false

var time_blink_timer := 0.0
var time_red := false


func _process(delta: float) -> void:

	update_hud_visibility()

	score_couter_2.text = str("%06d" % Globals.score)

	if not Globals.in_level:
		return

	Globals.level_time += delta

	coin_couter.text = str(Globals.coins)

	update_time()

	if Globals.coins <= 0:
		blink_timer += delta
		
		if blink_timer >= 0.2:
			red_state = !red_state
			
			var color = Color(1, 0.2, 0.2) if red_state else Color(1, 1, 1)
			
			coin_couter.modulate = color
			coin_label.modulate = color
			
			blink_timer = 0.0
	else:
		coin_couter.modulate = Color(1, 1, 1)
		coin_label.modulate = Color(1, 1, 1)
		blink_timer = 0.0


func update_hud_visibility():

	if Globals.in_level:
		coin_couter.visible = true
		coin_label.visible = true
		time_label.visible = true
		time_counter.visible = true
	else:
		coin_couter.visible = false
		coin_label.visible = false
		time_label.visible = false
		time_counter.visible = false


func update_time():

	var minutes = int(Globals.level_time) / 60
	var seconds = int(Globals.level_time) % 60

	time_counter.text = "%02d:%02d" % [minutes, seconds]


	if Globals.level_time >= 590:
		time_blink_timer += get_process_delta_time()

		if time_blink_timer >= 0.2:
			time_red = !time_red
			
			time_label.modulate = Color(1, 0.2, 0.2) if time_red else Color(1, 1, 1)
			time_counter.modulate = Color(1, 0.2, 0.2) if time_red else Color(1, 1, 1)
			time_blink_timer = 0.0
	else:
		time_label.modulate = Color(1, 1, 1)


	if Globals.in_level and Globals.level_time >= 600:
		kill_player()
		Globals.level_time = 0


func kill_player():

	var player = get_tree().get_first_node_in_group("player")

	if player and player.has_method("go_to_dead_state"):
		player.go_to_dead_state()
