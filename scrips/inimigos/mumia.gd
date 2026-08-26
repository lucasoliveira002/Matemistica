extends CharacterBody2D

enum EnemyState {
	CROUCH,
	JUMP,
	DEAD
}

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var hitbox: Area2D = $Hitbox
@onready var ground: RayCast2D = $GroundDetector
@onready var wall: RayCast2D = $WallDetector
@onready var label_power: Label = $Label

@export var enemy_power: int = 3

const JUMP_FORCE = -280.0
const JUMP_SPEED = 80.0
const MIN_WAIT_TIME = 0.35
const MAX_WAIT_TIME = 0.7
const JUMPS_BEFORE_TURN = 3


var direction := -1
var state := EnemyState.CROUCH
var is_dead := false

var jump_count := 0


func _ready() -> void:
	add_to_group("inimigo")

	label_power.text = str(enemy_power)
	label_power.visible = true
	label_power.z_index = 10

	hitbox.body_entered.connect(_on_hitbox_body_entered)

	start_crouch()



func _physics_process(delta: float) -> void:

	if is_dead:
		return


	if not is_on_floor():
		velocity += get_gravity() * delta


	match state:

		EnemyState.CROUCH:
			velocity.x = 0


		EnemyState.JUMP:

			velocity.x = direction * JUMP_SPEED

			if is_on_floor() and velocity.y >= 0:

				start_crouch()


	move_and_slide()



func start_crouch():

	state = EnemyState.CROUCH

	velocity.x = 0

	anim.play("crouch")


	await get_tree().create_timer(
		randf_range(MIN_WAIT_TIME, MAX_WAIT_TIME)
	).timeout


	if not is_dead:
		jump()



func jump():

	if not ground.is_colliding():

		turn()


	state = EnemyState.JUMP

	anim.play("jump")

	velocity.y = JUMP_FORCE

	jump_count += 1


	if jump_count >= JUMPS_BEFORE_TURN:

		turn()

		jump_count = 0



func turn():

	direction *= -1

	anim.flip_h = direction > 0

	ground.target_position.x *= -1
	wall.target_position.x *= -1



func _on_hitbox_body_entered(body):

	if not body.is_in_group("player"):
		return


	if body.global_position.y < global_position.y - 10:

		if body.power >= enemy_power:

			body.absorb_power(enemy_power)
			body.bounce()

			go_to_dead_state()

		else:

			body.take_damage()

	else:

		body.take_damage()



func go_to_dead_state():

	if is_dead:
		return


	is_dead = true
	
	Globals.score += 100
	
	state = EnemyState.DEAD

	label_power.visible = false

	hitbox.set_deferred("monitoring", false)
	hitbox.set_deferred("monitorable", false)

	set_collision_layer(0)
	set_collision_mask(0)


	var explosion = preload("res://entities/recursos/explosion.tscn").instantiate()

	get_tree().current_scene.add_child(explosion)

	explosion.global_position = global_position


	queue_free()
