extends CharacterBody2D

@export var gravity := 800.0
@export var bounce := 0.7
@export var lifetime := 4.0

@onready var coin_sfx: AudioStreamPlayer2D = $CoinSFX

var can_collect := false
var is_collected := false


func _ready():
	await get_tree().create_timer(0.4).timeout
	can_collect = true

	await get_tree().create_timer(lifetime - 1).timeout
	
	if is_collected:
		return
	
	for i in 6:
		visible = !visible
		await get_tree().create_timer(0.1).timeout
	
	if not is_collected:
		queue_free()


func _physics_process(delta):
	velocity.y += gravity * delta

	var collision = move_and_collide(velocity * delta)

	if collision:
		velocity = velocity.bounce(collision.get_normal()) * bounce


func _on_area_2d_body_entered(body):
	if not can_collect or is_collected:
		return
	
	if body.is_in_group("Player") or body.has_method("absorb_power"):
		is_collected = true
		Globals.coins += 1

		coin_sfx.pitch_scale = randf_range(0.9, 1.1)
		coin_sfx.play()

		# evita re-trigger
		set_deferred("monitoring", false)
		visible = false

		# deixa o som tocar
		await get_tree().create_timer(0.2).timeout
		queue_free()
