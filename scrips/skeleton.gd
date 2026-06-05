extends CharacterBody2D

enum SkeletonState { walk, dead }

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var hitbox: Area2D = $Hitbox
@onready var walldetector: RayCast2D = $Walldetector
@onready var grounddetector: RayCast2D = $Grounddetector
@onready var label_power: Label = $Label

@export var enemy_power: int = 5
const SPEED = 30.0

var status: SkeletonState = SkeletonState.walk
var direction = 1

func _ready() -> void:
	label_power.text = str(enemy_power)
	anim.animation_finished.connect(_on_animation_finished)
	go_to_walk_state()

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	if status == SkeletonState.walk:
		walk_state(delta)
	else:
		velocity.x = 0
	
	move_and_slide()

func walk_state(_delta):
	velocity.x = SPEED * direction
	
	if walldetector.is_colliding() or not grounddetector.is_colliding():
		direction *= -1
		anim.flip_h = (direction == -1)
		walldetector.target_position.x *= -1
		grounddetector.position.x *= -1

func go_to_walk_state():
	status = SkeletonState.walk
	anim.play("walk")

func go_to_dead_state():
	if status == SkeletonState.dead: return
	
	status = SkeletonState.dead
	anim.play("dead")
	Globals.score += 100
	
	hitbox.set_deferred("monitoring", false)
	hitbox.set_deferred("monitorable", false)
	set_collision_layer_value(3, false)
	
	label_power.visible = false

func _on_animation_finished():
	if anim.animation == "dead":
		queue_free()
