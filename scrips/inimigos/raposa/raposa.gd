extends CharacterBody2D

@onready var anim: AnimatedSprite2D = $Visual/AnimatedSprite2D
@onready var muzzle: Marker2D = $Visual/Muzzle
@onready var shoot_timer: Timer = $ShootTimer

@export var projectile_scene: PackedScene
@export var shoot_interval := 2.0

var is_shooting := false


func _ready():
	anim.frame_changed.connect(_on_frame_changed)

	shoot_timer.wait_time = shoot_interval
	shoot_timer.one_shot = false
	shoot_timer.start()


func _physics_process(delta):
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	move_and_slide()


# ⏱️ TIMER (LOOP)
func _on_ShootTimer_timeout():
	if not is_shooting:
		start_shoot()


# 🎬 COMEÇA TIRO
func start_shoot():
	is_shooting = true
	anim.play("shoot")


# 🎯 CONTROLE POR FRAME
func _on_frame_changed():
	if anim.animation != "shoot":
		return

	# DISPARA NO FRAME 2
	if anim.frame == 2:
		shoot()

	# TERMINOU ANIMAÇÃO
	if anim.frame == anim.sprite_frames.get_frame_count("shoot") - 1:
		anim.play("idle")
		is_shooting = false


# 💥 DISPARO
func shoot():
	if projectile_scene == null:
		push_error("Projectile não definido!")
		return

	if muzzle == null:
		push_error("Muzzle não encontrado!")
		return

	var projectile = projectile_scene.instantiate()
	get_tree().current_scene.add_child(projectile)

	projectile.global_position = muzzle.global_position

	# 🔥 SEMPRE ESQUERDA
	projectile.direction = Vector2.LEFT
