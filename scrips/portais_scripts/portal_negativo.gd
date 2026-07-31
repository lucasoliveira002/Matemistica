extends Area2D

@export var next_level = ""

func _on_body_entered(_body: Node2D) -> void:
	call_deferred("load_next_scene")
	print("teste")
	
	
func load_next_scene():
	get_tree().change_scene_to_file("res://scene/negatvos.tscn")
	print("etrou")
	


func _on_area_deteccao_body_entered(body: Node2D) -> void:
	pass # Replace with function body.
