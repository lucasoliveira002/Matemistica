extends CanvasLayer

func _ready() -> void:
	visible = false
	get_tree().paused= false

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ajuda"):
		if get_tree().paused:
			visible = false
			get_tree().paused = false
		else:
			visible = true
			get_tree().paused = true

func _on_okay_pressed() -> void:
	visible = false
	get_tree().paused = false
