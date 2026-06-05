extends CanvasLayer

@onready var label = $Label

func _process(delta):
	
	# 🔥 só aparece no debug
	visible = Debug.enabled
	if !Debug.enabled:
		return
	
	# 🔥 pega a freecam (debug)
	var cam = get_tree().get_first_node_in_group("debug")
	
	if cam:
		var pos = cam.global_position
		label.text = "X: " + str(int(pos.x)) + "\nY: " + str(int(pos.y))
