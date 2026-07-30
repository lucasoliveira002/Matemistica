extends CharacterBody2D

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var hitbox: Area2D = $Hitbox
@onready var label_power: Label = $Label

@export var enemy_power: int = 1

var is_dead := false


func _ready() -> void:
	add_to_group("inimigo")

	if label_power:
		label_power.text = str(enemy_power)

	anim.play("idle")


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	velocity.x = 0
	move_and_slide()


func go_to_dead_state():
	if is_dead:
		return

	is_dead = true

	Globals.score += 100

	hitbox.set_deferred("monitoring", false)
	hitbox.set_deferred("monitorable", false)

	set_collision_layer(0)
	set_collision_mask(0)

	queue_free()
