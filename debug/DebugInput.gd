extends Node

var freecam_scene = preload("res://debug/DebugFreecam.tscn")
var freecam_instance = null

func _input(event):
	if event.is_action_pressed("debug_toggle"):
		Debug.toggle()
		
		var player = get_tree().get_first_node_in_group("player")
		
		if Debug.enabled:
			if freecam_instance == null:
				freecam_instance = freecam_scene.instantiate()
				
				if player:
					var sprite = player.get_node_or_null("AnimatedSprite2D")
					
					if sprite:
						freecam_instance.global_position = sprite.global_position
					else:
						freecam_instance.global_position = player.global_position

					var cam = player.get_node_or_null("Camera2D")
					if cam:
						cam.enabled = false
				
				get_tree().current_scene.add_child(freecam_instance)
		
		else:
			if freecam_instance:
				
				if player:
					player.velocity = Vector2.ZERO
					player.global_position = freecam_instance.global_position
					
					var cam = player.get_node_or_null("Camera2D")
					if cam:
						cam.enabled = true
						cam.make_current()
						cam.reset_smoothing()
				
				freecam_instance.queue_free()
				freecam_instance = null
				
