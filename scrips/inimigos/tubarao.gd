extends CharacterBody2D


enum SharkState {
	PATROL,
	CHASE,
	RETURN,
	DEAD
}


@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var detector_player: RayCast2D = $DetectorPlayer
@onready var detector_wall: RayCast2D = $DetectorWall
@onready var bite: Area2D = $Bite
@onready var hitbox: Area2D = $Hitbox
@onready var label_power: Label = $Label


@export var enemy_power := 5

const PATROL_SPEED := 40.0
const CHASE_SPEED := 130.0
const RETURN_SPEED := 90.0


@export var patrol_distance := 120.0
@export var lose_distance := 250.0


var status := SharkState.PATROL

var start_position := Vector2.ZERO

var direction := 1

var target_player: Node2D = null



func _ready():

	add_to_group("aquatic_enemy")

	start_position = global_position

	label_power.text = str(enemy_power)

	anim.play("move")


	bite.body_entered.connect(_on_bite_body_entered)
	hitbox.body_entered.connect(_on_hitbox_body_entered)



func _physics_process(delta):

	if status == SharkState.DEAD:
		return


	match status:

		SharkState.PATROL:
			patrol_state()


		SharkState.CHASE:
			chase_state()


		SharkState.RETURN:
			return_state()



	move_and_slide()


	# limite da água
	if global_position.y < -18:
		velocity.y += 200 * delta



# ================================
# PATRULHA
# ================================

func patrol_state():

	anim.play("move")


	velocity.x = direction * PATROL_SPEED


	anim.flip_h = direction < 0



	# limite da área

	if global_position.x > start_position.x + patrol_distance:

		if direction == 1:
			turn()



	if global_position.x < start_position.x - patrol_distance:

		if direction == -1:
			turn()



	# parede

	if detector_wall.is_colliding():

		turn()



	detect_player()



# ================================
# VIRAR
# ================================

func turn():

	direction *= -1


	anim.flip_h = direction < 0


	# inverte os dois Raycasts

	detector_player.target_position.x = (
		abs(detector_player.target_position.x) * direction
	)


	detector_wall.target_position.x = (
		abs(detector_wall.target_position.x) * direction
	)



# ================================
# DETECTAR PLAYER
# ================================

func detect_player():

	if detector_player.is_colliding():

		var body = detector_player.get_collider()


		if body.is_in_group("player"):

			target_player = body

			status = SharkState.CHASE

			anim.play("attack")



# ================================
# PERSEGUIÇÃO
# ================================

func chase_state():


	if target_player == null:

		status = SharkState.RETURN

		return



	# bateu em parede

	if detector_wall.is_colliding():

		turn()

		target_player = null

		status = SharkState.RETURN

		return



	var distancia = global_position.distance_to(
		target_player.global_position
	)



	if distancia > lose_distance:

		target_player = null

		status = SharkState.RETURN

		return



	var dir = (
		target_player.global_position -
		global_position
	).normalized()



	velocity = dir * CHASE_SPEED


	anim.play("attack")



	if velocity.x != 0:

		anim.flip_h = velocity.x < 0



# ================================
# BITE
# ================================

func _on_bite_body_entered(body):

	if status != SharkState.CHASE:

		return



	if body.is_in_group("player"):


		print("TUBARÃO MORDEU")


		if body.has_method("take_damage"):

			body.take_damage()



		target_player = null

		status = SharkState.RETURN



# ================================
# VOLTAR
# ================================

func return_state():


	var dx: float = start_position.x - global_position.x

	var dy: float = start_position.y - global_position.y



	var vx: float = sign(dx) * RETURN_SPEED


	var vy: float = dy * 2.0

	vy = clamp(vy, -80.0, 80.0)



	velocity.x = vx

	velocity.y = lerp(
		velocity.y,
		vy,
		0.1
	)



	anim.play("move")



	if velocity.x != 0:

		anim.flip_h = velocity.x < 0



	if abs(dx) < 10.0 and abs(dy) < 10.0:

		global_position = start_position

		velocity = Vector2.ZERO

		status = SharkState.PATROL



# ================================
# WATER DASH MATA
# ================================

func _on_hitbox_body_entered(body):

	if status == SharkState.DEAD:

		return



	if not body.is_in_group("player"):

		return



	if body.is_dashing_water:

		if body.power >= enemy_power:

			go_to_dead_state()



# ================================
# MORTE
# ================================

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

	bite.set_deferred("monitoring", false)



	queue_free()
