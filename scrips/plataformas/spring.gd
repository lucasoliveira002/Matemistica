extends StaticBody2D

@onready var area: Area2D = $BounceArea
@onready var sprite: Sprite2D = $Sprite2D

@export var bounce_force := 650.0
@export var pop_scale := 1.25
@export var pop_time := 0.05
@export var return_time := 0.1

var can_bounce := true
var original_scale := Vector2.ONE

func _ready() -> void:
	original_scale = sprite.scale

func _physics_process(delta: float) -> void:
	if not can_bounce:
		return

	for body in area.get_overlapping_bodies():
		if body.is_in_group("player"):
			bounce(body)
			break

func bounce(player):
	can_bounce = false

	var dir = (player.global_position - global_position).normalized()

	if dir.length() < 0.1:
		dir = Vector2.UP

	# aplica impulso na direção correta
	if player.has_method("spring_jump"):
		player.velocity = dir * bounce_force

	# efeito visual
	sprite.scale = original_scale
	var tween = create_tween()

	tween.tween_property(sprite, "scale", original_scale * pop_scale, pop_time)\
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	tween.tween_property(sprite, "scale", original_scale, return_time)\
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	await get_tree().create_timer(0.2).timeout
	can_bounce = true
