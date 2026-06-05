extends CharacterBody2D

@export var radius := 100.0
@export var speed := 1.5

var center := Vector2.ZERO
var angle := 0.0

func _ready():
	center = global_position

func _physics_process(delta):
	angle += speed * delta

	var target_pos = Vector2(
		center.x + cos(angle) * radius,
		center.y + sin(angle) * radius
	)

	velocity = (target_pos - global_position) / delta
	move_and_slide()
