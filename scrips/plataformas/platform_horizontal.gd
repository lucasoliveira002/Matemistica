extends AnimatableBody2D

@export var amplitude := 120.0
@export var speed := 1.0

var start_pos := Vector2.ZERO
var time := 0.0

func _ready():
	start_pos = global_position

func _physics_process(delta):
	time += delta

	global_position.x = start_pos.x + sin(time * speed) * amplitude
