extends Control

@onready var coin_couter: Label = $containererer/coinscontainer/coin_couter
@onready var coin_label: Label = $containererer/coinscontainer/coin_label
@onready var score_couter_2: Label = $containererer/scorecontainer/score_couter2

var blink_timer := 0.0
var red_state := false

func _process(delta: float) -> void:
	coin_couter.text = str(Globals.coins)
	score_couter_2.text = str("%06d" % Globals.score)

	if Globals.coins <= 0:
		blink_timer += delta
		
		if blink_timer >= 0.2:
			red_state = !red_state
			
			var color = Color(1, 0.2, 0.2) if red_state else Color(1, 1, 1)
			
			coin_couter.modulate = color
			coin_label.modulate = color
			
			blink_timer = 0.0
	else:
		# volta ao normal
		coin_couter.modulate = Color(1, 1, 1)
		coin_label.modulate = Color(1, 1, 1)
		blink_timer = 0.0
