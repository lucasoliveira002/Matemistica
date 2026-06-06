extends CharacterBody2D

enum PlayerState { idle, walk, jump, fall, dead }

@export var player_id := 1

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var reload_timer: Timer = $ReloadTimer
@onready var label_power: Label = $Label 

@onready var jump_sfx: AudioStreamPlayer2D = $JumpSFX
@onready var hit_sfx: AudioStreamPlayer2D = $HitSFX
@onready var knock_sfx: AudioStreamPlayer2D = $KnockSFX
@onready var shield = $Visual/Shield
@onready var shield_anim = $Visual/Shield

const SPEED = 130.0
const ACCELERATION = 800.0
const FRICTION = 1000.0
const AIR_RESISTANCE = 200.0
const JUMP_VELOCITY = -320.0
const TERMINAL_VELOCITY = 400.0

const COYOTE_TIME = 0.15
const JUMP_BUFFER_TIME = 0.1
var coyote_timer = 0.0
var jump_buffer_timer = 0.0

var power: int = 1
var status: PlayerState = PlayerState.idle
var processing_absorption = false

var is_hurt := false
var invincible := false
var has_shield := false
var death_y := 0.0
var death_cam_pos := Vector2.ZERO
var death_triggered := false
var external_force := false
var is_bouncing := false
var bounce_timer := 0.0

func _ready() -> void:
	go_to_idle_state()
	update_ui()

	if player_id == 1:
		add_to_group("player1")
	else:
		add_to_group("player2")

	add_to_group("player")

	shield.visible = false
	has_shield = false
	shield.scale = Vector2(0.06, 0.06)

	if player_id == 2:
		if GameManager.player2 != null:
			queue_free()
			return
		
		GameManager.player2 = self
		
		get_parent().remove_child(self)
		get_tree().root.add_child(self)
		get_tree().node_added.connect(_on_node_added)

func get_axis_input() -> float:
	if player_id == 1:
		return Input.get_axis("left", "right")
	else:
		return Input.get_axis("left_p2", "right_p2")

func is_jump_pressed() -> bool:
	if player_id == 1:
		return Input.is_action_just_pressed("jump")
	else:
		return Input.is_action_just_pressed("jump_p2")

func _physics_process(delta: float) -> void:
	if player_id == 2:
		var p1 = get_tree().get_first_node_in_group("player1")
		
		if p1:
			if global_position.distance_to(p1.global_position) > 300:
				global_position = p1.global_position + Vector2(40, 0)
	if is_bouncing:
		bounce_timer -= delta
		
		velocity += get_gravity() * delta
		move_and_slide()
		
		if bounce_timer <= 0:
			is_bouncing = false
		
		return
	if status == PlayerState.dead:
		velocity += get_gravity() * delta
		move_and_slide()

		$Camera2D.global_position = death_cam_pos
		death_triggered = true

		return
	coyote_timer -= delta
	jump_buffer_timer -= delta
	
	if Debug.enabled:
		$Camera2D.enabled = false
		return
	
	if is_on_floor():
		coyote_timer = COYOTE_TIME
	
	if is_jump_pressed():
		jump_buffer_timer = JUMP_BUFFER_TIME

	if not is_on_floor():
		if not external_force:
			velocity += get_gravity() * delta
		velocity.y = min(velocity.y, TERMINAL_VELOCITY)
		if velocity.y > 0 and status != PlayerState.fall and status != PlayerState.dead:
			go_to_fall_state()

	match status:
		PlayerState.idle: idle_state()
		PlayerState.walk: walk_state()
		PlayerState.jump: jump_state()
		PlayerState.fall: fall_state() 
		PlayerState.dead: dead_state() 
			
	apply_movement(delta)
	move_and_slide()
	keep_on_screen()

func apply_movement(delta):
	if status == PlayerState.dead:
		velocity.x = move_toward(velocity.x, 0, FRICTION * delta)
		return

	var direction := get_axis_input()
	if direction != 0:
		var accel = ACCELERATION if is_on_floor() else AIR_RESISTANCE
		velocity.x = move_toward(velocity.x, direction * SPEED, accel * delta)
		anim.flip_h = (direction < 0)
	else:
		var friction_amount = FRICTION if is_on_floor() else AIR_RESISTANCE
		velocity.x = move_toward(velocity.x, 0, friction_amount * delta)

func idle_state():
	check_jump()

	if is_on_edge() and abs(velocity.x) < 5:
		anim.play("balance")
		return

	if is_pushing():
		anim.play("push")
		return

	if abs(velocity.x) > 0.1:
		go_to_walk_state()

	if not is_on_floor() and velocity.y > 0:
		go_to_fall_state()

func walk_state():
	check_jump()

	if is_pushing():
		anim.play("push")
		return

	if abs(velocity.x) < 0.1:
		go_to_idle_state()

	if not is_on_floor() and velocity.y > 0:
		go_to_fall_state()

func jump_state():
	if is_on_floor() and velocity.y >= 0:
		go_to_idle_state()

func fall_state():
	check_jump()
	if is_on_floor():
		go_to_idle_state() if velocity.x == 0 else go_to_walk_state()

func dead_state():
	velocity += get_gravity() * get_physics_process_delta_time()

func check_jump():
	if jump_buffer_timer > 0 and coyote_timer > 0:
		jump_buffer_timer = 0
		coyote_timer = 0
		go_to_jump_state()

func go_to_idle_state():
	status = PlayerState.idle
	anim.play("idle")

func go_to_walk_state():
	status = PlayerState.walk
	anim.play("walk")

func go_to_jump_state():
	status = PlayerState.jump
	anim.play("jump")
	velocity.y = JUMP_VELOCITY
	jump_sfx.play()

func go_to_fall_state():
	status = PlayerState.fall
	anim.play("fall")

func go_to_dead_state():
	if status == PlayerState.dead:
		return

	status = PlayerState.dead
	anim.play("dead")

	print("LOG: Player morreu!")

	set_collision_layer(0)
	set_collision_mask(0)

	death_cam_pos = $Camera2D.global_position

	velocity = Vector2(0, -400)

	if has_node("DeathSFX"):
		$DeathSFX.play()

	await get_tree().create_timer(1.4).timeout
	get_tree().reload_current_scene()

func update_ui():
	if label_power:
		label_power.text = str(power)

func absorb_power(amount: int):
	if processing_absorption: return
	processing_absorption = true
	power += amount
	update_ui() 
	await get_tree().physics_frame
	processing_absorption = false

func bounce():
	velocity.y = JUMP_VELOCITY * 0.8

func rebound(direction: Vector2):
	velocity = direction * 200.0
	velocity.y = -150.0

	anim.play("damage") # opcional, se quiser reforçar impacto

	if knock_sfx:
		knock_sfx.stop()
		knock_sfx.play()
func _on_hitbox_area_entered(area: Area2D) -> void:
	if status == PlayerState.dead: return
	
	if area.collision_layer == 4 or area.is_in_group("inimigo"):
		var target = area.get_parent()
		if "enemy_power" in target:
			
			var is_above = global_position.y < (target.global_position.y - 2)

			if is_above:
				if self.power >= target.enemy_power:
					absorb_power(target.enemy_power)
					bounce()
					if target.has_method("go_to_dead_state"):
						target.go_to_dead_state()
				else:
					velocity.y = -150
					take_damage()
			else:
				if target.enemy_power > self.power:
					take_damage()
				else:
					var push_dir = (global_position - target.global_position).normalized()
					rebound(push_dir)

func _on_lavacolisao_body_entered(body: Node2D) -> void:
	if body.is_in_group("LethalArea"):
		take_damage()

func _on_reload_timer_timeout() -> void:
	get_tree().reload_current_scene()

# 🔥 SISTEMA DE MOEDAS

func drop_coins(amount):
	if amount <= 0:
		return

	var scene = preload("res://entities/dropped_coin.tscn")

	for i in amount:
		var coin = scene.instantiate()
		get_tree().current_scene.add_child(coin)
		coin.global_position = global_position

		# direção totalmente aleatória em 360°
		var angle = randf() * TAU
		var speed = randf_range(200, 500)

		var dir = Vector2(cos(angle), sin(angle))

		coin.velocity = dir * speed

func take_damage():
	if status == PlayerState.dead:
		return
	
	if invincible:
		return

	if has_shield:
		break_shield()

		var dir = -1 if anim.flip_h else 1
		velocity.x = 150 * dir
		velocity.y = -200

		anim.play("damage")

		if hit_sfx:
			hit_sfx.play()

		start_invincibility()
		return

	if Globals.coins <= 0:
		go_to_dead_state()
		return

	drop_coins(Globals.coins)
	Globals.coins = 0

	var dir = -1 if anim.flip_h else 1
	velocity.x = 200 * dir
	velocity.y = -250

	anim.play("damage")

	hit_sfx.play()

	start_invincibility()


func start_invincibility():
	invincible = true

	var duration := 2.0
	var timer := 0.0

	while timer < duration:
		modulate.a = 0.3
		await get_tree().create_timer(0.1).timeout

		modulate.a = 1.0
		await get_tree().create_timer(0.1).timeout

		timer += 0.2

	modulate.a = 1.0
	invincible = false
	is_hurt = false

func show_shield_break_effect():
	$ShieldBreakSFX.play()

	# opcional: flash
	modulate = Color(1, 1, 1, 1)
	await get_tree().create_timer(0.1).timeout
	modulate = Color(1, 1, 1, 1)
	
func activate_shield():
	has_shield = true
	shield.visible = true
	
	shield.scale = Vector2(0.06, 0.06)
	
	shield_anim.play("idle")
	
func break_shield():
	has_shield = false

	if has_node("ShieldBreakSFX"):
		$ShieldBreakSFX.play()

	shield.scale = Vector2(0.1, 0.1)
	shield.modulate.a = 1.0

	var tween = create_tween()
	tween.tween_property(shield, "modulate:a", 0.0, 0.1)
	tween.tween_callback(func():
		shield.visible = false
		shield.scale = Vector2(0.06, 0.06)
		shield.modulate.a = 1.0
	)
	
func apply_bounce(force: float):
	is_bouncing = true
	bounce_timer = 0.3
	
	velocity.y = force
	anim.play("jump")

func spring_jump(force: float):
	is_bouncing = true
	
	velocity.y = force
	
	status = PlayerState.jump
	anim.play("jump")

	await get_tree().create_timer(0.2).timeout
	
	is_bouncing = false

func is_pushing() -> bool:
	if not is_on_floor():
		return false
	
	var dir = get_axis_input()
	
	if dir == 0:
		return false
	
	# bateu na parede e não anda
	if is_on_wall() and abs(velocity.x) < 5:
		return true
	
	return false


func is_on_edge() -> bool:
	if not is_on_floor():
		return false

	var dir = 1 if not anim.flip_h else -1

	var space_state = get_world_2d().direct_space_state

	var from = global_position + Vector2(dir * 6, 5)
	var to = global_position + Vector2(dir * 6, 20)

	var query = PhysicsRayQueryParameters2D.create(from, to)
	query.exclude = [self]

	var result = space_state.intersect_ray(query)

	return result.is_empty()

func keep_on_screen():
	if player_id != 2:
		return
	
	var cam = get_viewport().get_camera_2d()
	if cam == null:
		return
	
	var screen_size = get_viewport_rect().size
	var zoom = cam.zoom
	
	var world_size = screen_size * zoom
	
	var screen_rect = Rect2(
		cam.global_position - world_size / 2,
		world_size
	)
	
	if not screen_rect.has_point(global_position):
		var p1 = get_tree().get_first_node_in_group("player1")
		
		if p1:
			global_position = p1.global_position + Vector2(40, 0)

func _on_node_added(node):
	if player_id != 2:
		return
	
	if node == get_tree().current_scene:
		# entra na nova cena
		get_parent().remove_child(self)
		node.add_child(self)
		
		call_deferred("_reposicionar")
		
func _reposicionar():
	var p1 = get_tree().get_first_node_in_group("player1")
	
	if p1:
		global_position = p1.global_position + Vector2(40, 0)
