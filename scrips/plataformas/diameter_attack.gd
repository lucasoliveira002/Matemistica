extends Area2D

enum State { FORMING, WAITING, MOVING }

@export var max_length := 100.0
@export var grow_speed := 400.0
@export var move_speed := 350.0
@export var wait_time := 0.2

var state = State.FORMING
var current_length = 0.0
var wait_timer = 0.0

@onready var line = $Line2D
@onready var collision = $CollisionShape2D

func _ready():
	connect("body_entered", Callable(self, "_on_body_entered"))
	line.width = 6

func _process(delta):
	match state:
		State.FORMING:
			form_line(delta)
		
		State.WAITING:
			wait_timer -= delta
			if wait_timer <= 0:
				state = State.MOVING
		
		State.MOVING:
			move_line(delta)

func form_line(delta):
	current_length += grow_speed * delta
	
	if current_length >= max_length:
		current_length = max_length
		state = State.WAITING
		wait_timer = wait_time
	
	update_line()

func move_line(delta):
	position += Vector2.DOWN * move_speed * delta

func update_line():
	# 🔥 vertical (Y)
	var p1 = Vector2(0, -current_length)
	var p2 = Vector2(0, current_length)
	
	line.points = [p1, p2]
	
	var shape = RectangleShape2D.new()
	shape.size = Vector2(10, current_length * 2)
	collision.shape = shape

	collision.rotation = 0
	collision.position = Vector2.ZERO

func _on_body_entered(body):
	if state == State.MOVING:
		if body.is_in_group("player"):
			body.go_to_dead_state()
