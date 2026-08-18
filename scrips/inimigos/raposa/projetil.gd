extends Area2D

@export var speed := 150.0
var direction := Vector2.LEFT
var damage := 1

func _ready() -> void:
	add_to_group("enemy_projectile")
	body_entered.connect(_on_body_entered)

func _physics_process(delta):
	position += direction * speed * delta

func _on_body_entered(body):
	if body.is_in_group("player"):
		if body.has_method("take_damage"):
			body.take_damage(damage)
		queue_free()
	elif body is TileMap or body is StaticBody2D:
		queue_free()

func destroy():
	queue_free()
