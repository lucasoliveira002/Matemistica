extends CharacterBody2D

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var hitbox: Area2D = $Hitbox
@onready var label_power: Label = $Label

@export var enemy_power: int = 1
@export var bounce_force: float = -250.0

var is_dead := false


func _ready():
	add_to_group("inimigo")
	update_label()
	anim.play("idle")


func update_label():
	if label_power:
		label_power.text = str(enemy_power)
		label_power.visible = true
		label_power.z_index = 10
		label_power.position = Vector2(0, -30)


func _physics_process(_delta):
	if is_dead:
		return
	
	move_and_slide()


func go_to_dead_state():
	if is_dead:
		return
	
	is_dead = true
	Globals.score += 100
	if hitbox:
		hitbox.set_deferred("monitoring", false)
		hitbox.set_deferred("monitorable", false)

	set_collision_layer(0)
	set_collision_mask(0)

	if label_power:
		label_power.visible = false

	# efeito mola
	apply_spring_effect()
	
	# efeito de morte
	var explosion = preload("res://entities/recursos/explosion.tscn").instantiate()
	get_tree().current_scene.add_child(explosion)
	explosion.global_position = global_position
	
	queue_free()

func apply_spring_effect():
	var player = get_tree().get_first_node_in_group("player")
	
	if player and player.has_method("spring_jump"):
		player.spring_jump(-450.0)
