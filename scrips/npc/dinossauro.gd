extends CharacterBody2D

@export var speed: float = 50.0

@export var min_y: float = 102.0
@export var max_y: float = 170.0

func _physics_process(delta):
	velocity.x = -speed
	move_and_slide()

	var camera = get_viewport().get_camera_2d()
	if camera == null:
		return

	var screen_width = get_viewport_rect().size.x

	var cam_x = camera.global_position.x
	var left_limit = cam_x - screen_width / 2
	var right_limit = cam_x + screen_width / 2

	if global_position.x < left_limit - 100:
		respawn(right_limit)


func respawn(right_limit):
	global_position.x = right_limit + randf_range(100, 300)

	global_position.y = randf_range(min_y, max_y)
