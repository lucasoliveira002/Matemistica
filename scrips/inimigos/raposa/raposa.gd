extends CharacterBody2D

@onready var anim: AnimatedSprite2D = $Visual/AnimatedSprite2D
@onready var muzzle: Marker2D = $Visual/Muzzle
@onready var shoot_timer: Timer = $ShootTimer
@onready var hitbox: Area2D = $Hitbox
@onready var label_power: Label = $Label

@export var projectile_scene: PackedScene
@export var shoot_interval := 5.0 # Mude o tempo aqui
@export var enemy_power: int = 3

var is_shooting := false
var is_dead := false


func _ready():
	anim.frame_changed.connect(_on_frame_changed)

	if shoot_timer:
		shoot_timer.stop()
		shoot_timer.wait_time = shoot_interval
		shoot_timer.one_shot = true # Mudado para True para ser controlado manualmente
		
		if not shoot_timer.timeout.is_connected(_on_ShootTimer_timeout):
			shoot_timer.timeout.connect(_on_ShootTimer_timeout)
			
		shoot_timer.start()

	add_to_group("inimigo")
	update_label()


func update_label():
	if label_power:
		label_power.text = str(enemy_power)
		label_power.visible = true
		label_power.z_index = 10


func _physics_process(delta):
	if is_dead:
		return

	if not is_on_floor():
		velocity += get_gravity() * delta
	
	move_and_slide()


func _on_ShootTimer_timeout():
	if is_dead:
		return
	
	if not is_shooting:
		start_shoot()


func start_shoot():
	if is_dead:
		return
	
	is_shooting = true
	anim.play("shoot")


func _on_frame_changed():
	if is_dead:
		return
	
	if anim.animation != "shoot":
		return

	# DISPARA NO FRAME 2
	if anim.frame == 2:
		shoot()

	# TERMINOU ANIMAÇÃO DE TIRO
	if anim.frame == anim.sprite_frames.get_frame_count("shoot") - 1:
		anim.play("idle")
		is_shooting = false
		
		# REINICIA O TIMER SÓ AGORA (Inicia a contagem dos segundos do intervalo)
		if shoot_timer:
			shoot_timer.start(shoot_interval)


func shoot():
	if projectile_scene == null:
		push_error("Projectile nao definido!")
		return

	if muzzle == null:
		push_error("Muzzle nao encontrado!")
		return

	var projectile = projectile_scene.instantiate()
	get_tree().current_scene.add_child(projectile)

	projectile.global_position = muzzle.global_position
	projectile.direction = Vector2.LEFT

	if "damage" in projectile:
		projectile.damage = enemy_power


func go_to_dead_state():
	if is_dead:
		return
	
	is_dead = true

	if shoot_timer:
		shoot_timer.stop()

	if hitbox:
		hitbox.set_deferred("monitoring", false)
		hitbox.set_deferred("monitorable", false)

	set_collision_layer(0)
	set_collision_mask(0)

	if label_power:
		label_power.visible = false

	var explosion = preload("res://entities/recursos/explosion.tscn").instantiate()
	get_tree().current_scene.add_child(explosion)
	explosion.global_position = global_position

	queue_free()
