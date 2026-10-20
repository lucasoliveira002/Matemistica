extends CharacterBody2D

const SPEED = 30.0
const TEMPO_PARADO = 0.6  
const TEMPO_ANDANDO = 2.0

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var ground: RayCast2D = $GroundDetector
@onready var hitbox: Area2D = $Hitbox
@onready var label_power: Label = $Label

@export var enemy_power: int = 2

var direction := -1
var estado := "andando"
var is_dead := false


func _ready() -> void:
	anim.play("walk")

	add_to_group("inimigo")
	update_label()

	ciclo_movimento()


func update_label():
	if label_power:
		label_power.text = str(enemy_power)
		label_power.visible = true
		label_power.z_index = 10
		
		# Centraliza o texto e ajusta a posição X para ficar perfeitamente no meio da cabeça
		label_power.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label_power.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label_power.position = Vector2(-18, -35)


func _physics_process(delta: float) -> void:
	if is_dead:
		return

	if not is_on_floor():
		velocity += get_gravity() * delta

	if estado == "andando":
		if not ground.is_colliding():
			virar()
		
		velocity.x = SPEED * direction
	else:
		velocity.x = 0

	move_and_slide()


func ciclo_movimento() -> void:
	while true:
		if is_dead:
			return

		estado = "andando"
		anim.play("walk")

		await get_tree().create_timer(TEMPO_ANDANDO).timeout

		estado = "parado"
		anim.stop()

		await get_tree().create_timer(TEMPO_PARADO).timeout
		
		virar()


func virar():
	direction *= -1
	anim.flip_h = direction > 0
	
	ground.target_position.x *= -1


func go_to_dead_state():
	if is_dead:
		return
	
	is_dead = true
	Globals.score += 100
	
	# desliga interação com player
	if hitbox:
		hitbox.set_deferred("monitoring", false)
		hitbox.set_deferred("monitorable", false)

	set_collision_layer(0)
	set_collision_mask(0)

	if label_power:
		label_power.visible = false

	# efeito de morte
	var explosion = preload("res://entities/recursos/explosion.tscn").instantiate()
	get_tree().current_scene.add_child(explosion)
	explosion.global_position = global_position

	queue_free()
