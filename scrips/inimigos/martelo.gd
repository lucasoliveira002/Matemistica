extends CharacterBody2D

enum SharkState {
	PATROL,
	DEAD
}

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var detector: RayCast2D = $Detector
@onready var hitbox: Area2D = $Hitbox
@onready var label_power: Label = $Label

@export var enemy_power := 5
@export var patrol_distance := 96.0
@export var tempo_virada := 0.2

const SPEED := 50.0

var status := SharkState.PATROL
var direction := 1
var start_position: Vector2
var pode_virar := true


func _ready():
	add_to_group("aquatic_enemy")

	start_position = global_position

	label_power.text = str(enemy_power)

	anim.play("move")

	hitbox.body_entered.connect(_on_hitbox_body_entered)


func _physics_process(delta):

	if status == SharkState.DEAD:
		return


	patrol_state()

	move_and_slide()


	# limite da água
	if global_position.y < -18:
		velocity.y += 200 * delta



# ================================
# PATRULHA
# ================================
func patrol_state():

	anim.play("move")

	velocity.x = direction * SPEED

	anim.flip_h = direction < 0


	if pode_virar:

		var chegou_limite = (
			global_position.x >= start_position.x + patrol_distance
			or global_position.x <= start_position.x - patrol_distance
		)

		if chegou_limite or detector.is_colliding():
			turn()
		
func turn():

	if not pode_virar:
		return

	pode_virar = false

	direction *= -1

	anim.flip_h = direction < 0

	detector.target_position.x *= -1

	await get_tree().create_timer(tempo_virada).timeout

	pode_virar = true
	

# ================================
# MORTE (SÓ DASH)
# ================================
func _on_hitbox_body_entered(body):

	if status == SharkState.DEAD:
		return

	if not body.is_in_group("player"):
		return

	if body.is_dashing_water:

		if body.power >= enemy_power:
			go_to_dead_state()
		else:
			var dir = (body.global_position - global_position).normalized()

			if body.has_method("rebound"):
				body.rebound(dir)

		return

	if body.power <= enemy_power:

		var dir = (body.global_position - global_position).normalized()

		if body.has_method("rebound"):
			body.rebound(dir)

	else:
		var dir = (body.global_position - global_position).normalized()

		if body.has_method("rebound"):
			body.rebound(dir)
			

func go_to_dead_state():

	if status == SharkState.DEAD:
		return

	status = SharkState.DEAD

	Globals.score += 100
	# efeito de morte
	var explosion = preload("res://entities/recursos/explosion.tscn").instantiate()
	get_tree().current_scene.add_child(explosion)
	explosion.global_position = global_position

	var player = get_tree().get_first_node_in_group("player")

	if player and player.has_method("absorb_power"):
		player.absorb_power(enemy_power)


	hitbox.set_deferred("monitoring", false)

	queue_free()
