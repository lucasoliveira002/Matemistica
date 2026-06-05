extends AnimatableBody2D

@export var amplitude := 80.0
@export var speed := 2.0

var start_pos := Vector2.ZERO
var time := 0.0

func _ready():
	start_pos = global_position

func _physics_process(delta):
	time += delta

	global_position.y = start_pos.y + sin(time * speed) * amplitude
