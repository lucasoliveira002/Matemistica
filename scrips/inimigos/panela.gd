extends CharacterBody2D

const SPEED = 80.0
const CHASE_SPEED = 160.0
const TURN_TIME = 0.8
const TURN_DELAY = 0.35
const MAX_HEIGHT_DIFFERENCE = 50.0
const LOST_PLAYER_TIME = 1.2

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var ground: RayCast2D = $GroundDetector
@onready var detector_front: RayCast2D = $PlayerDetectorFront
@onready var detector_back: RayCast2D = $PlayerDetectorBack
@onready var hitbox: Area2D = $Hitbox

var direction := -1

var chasing := false
var exploding := false

var target_player = null

var lost_timer := 0.0
var chase_turn_timer := 0.0
var chase_direction := -1


func _ready() -> void:
	anim.play("walk")

	hitbox.body_entered.connect(_on_hitbox_body_entered)

	agitated_movement()


func _physics_process(delta: float) -> void:

	if exploding:
		return

	if not is_on_floor():
		velocity += get_gravity() * delta


	detect_player()


	if chasing:
		chase_player(delta)
	else:
		patrol()


	move_and_slide()



func patrol():

	velocity.x = direction * SPEED

	anim.speed_scale = 1.5
	anim.flip_h = direction > 0


	if not ground.is_colliding():
		turn()



func agitated_movement():
	while is_inside_tree():
		await get_tree().create_timer(TURN_TIME).timeout

		if not is_inside_tree():
			return

		if not chasing and not exploding:
			turn()



func turn():

	direction *= -1

	anim.flip_h = direction > 0

	ground.target_position.x *= -1
	detector_front.target_position.x *= -1
	detector_back.target_position.x *= -1



func detect_player():

	if chasing:
		return


	var targets = [
		detector_front.get_collider(),
		detector_back.get_collider()
	]


	for target in targets:

		if target and target.is_in_group("player"):

			target_player = target
			start_chase()
			return



func start_chase():

	chasing = true
	lost_timer = 0
	chase_turn_timer = 0

	chase_direction = direction

	anim.speed_scale = 2.0



func chase_player(delta):

	if target_player == null:

		stop_chase()
		return


	var height_difference = global_position.y - target_player.global_position.y


	# player está acima dele
	if height_difference > MAX_HEIGHT_DIFFERENCE:

		stop_chase()
		return



	chase_turn_timer -= delta


	var desired_direction = sign(
		target_player.global_position.x - global_position.x
	)


	if chase_turn_timer <= 0:

		if desired_direction != chase_direction:

			chase_direction = desired_direction

			anim.flip_h = chase_direction > 0


		chase_turn_timer = TURN_DELAY



	velocity.x = chase_direction * CHASE_SPEED



func stop_chase():

	chasing = false
	target_player = null

	lost_timer = 0
	chase_turn_timer = 0

	anim.speed_scale = 1.5



func _on_hitbox_body_entered(body):

	if body.is_in_group("player"):

		explode()



func explode():

	if exploding:
		return


	exploding = true

	velocity = Vector2.ZERO


	hitbox.set_deferred("monitoring", false)
	hitbox.set_deferred("monitorable", false)


	set_collision_layer(0)
	set_collision_mask(0)


	anim.scale = Vector2(3, 3)

	anim.speed_scale = 1.0

	anim.play("explosion")


	var player = get_tree().get_first_node_in_group("player")


	if player and player.has_method("take_damage"):

		player.take_damage()



	await anim.animation_finished


	queue_free()
