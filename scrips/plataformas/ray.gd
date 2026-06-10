extends Area2D

@export var speed := 300

func _ready():
	connect("body_entered", Callable(self, "_on_body_entered"))


func _process(delta):
	position += Vector2.DOWN * speed * delta

func _on_body_entered(body):
	if body.is_in_group("player"):
		body.take_damage()
	
	queue_free()
