extends Node

@export var cena_objeto: PackedScene

func _input(event):
	if Debug.enabled and event.is_action_pressed("spawn"):
		var obj = cena_objeto.instantiate()
		var mouse_pos = get_viewport().get_camera_2d().get_global_mouse_position()
		obj.global_position = mouse_pos
		get_tree().current_scene.add_child(obj)
