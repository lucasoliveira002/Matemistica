extends CharacterBody2D

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var area: Area2D = $BounceArea
@onready var spring_sfx: AudioStreamPlayer2D = $SpringSFX

@export var bounce_force := -500.0

var can_bounce := true

func _ready():
	anim.play("idle")

func _physics_process(delta):
	# mantém no chão
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	velocity.x = 0
	move_and_slide()

func _on_bounce_area_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return

	var is_above = body.global_position.y < global_position.y
	var is_falling = body.velocity.y >= 0

	if is_above and is_falling:
		bounce(body)

	if body.velocity.y > 0:
		bounce(body)
	if not body.is_in_group("player"):
		return

	# só ativa se estiver caindo
	if body.velocity.y > 0:
		bounce(body)


func bounce(player):
	if not can_bounce:
		return
	
	can_bounce = false

	anim.play("mola")
	
	if spring_sfx:
		spring_sfx.play()
		spring_sfx.pitch_scale = randf_range(0.9, 1.1)
		spring_sfx.play()

	if player.has_method("apply_bounce"):
		player.spring_jump(bounce_force)

	await get_tree().create_timer(0.3).timeout

	anim.play("idle")
	can_bounce = true
