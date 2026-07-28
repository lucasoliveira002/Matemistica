extends Area2D

@export var shrink_scale := 0.5

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if body.is_in_group("player"):
		body.apply_shrink(shrink_scale)
