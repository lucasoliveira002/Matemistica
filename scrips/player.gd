extends CharacterBody2D

enum PlayerState { idle, walk, jump, fall, swim, dead }

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var reload_timer: Timer = $ReloadTimer
@onready var label_power: Label = $Label

@onready var jump_sfx: AudioStreamPlayer2D = $JumpSFX
@onready var hit_sfx: AudioStreamPlayer2D = $HitSFX
@onready var knock_sfx: AudioStreamPlayer2D = $KnockSFX
@onready var shield = $Visual/Shield
@onready var shield_anim = $Visual/Shield

const SPEED = 160.0
const ACCELERATION = 800.0
const FRICTION = 1000.0
const AIR_RESISTANCE = 200.0
const JUMP_VELOCITY = -330.0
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

var is_small := false
var original_scale := Vector2.ONE
var original_zoom: Vector2

var final_da_fase := false

var in_water := false
var is_dashing_water := false
var water_last_rotation := 0.0

signal deu_dash_na_agua

func _ready() -> void:
	Globals.score_at_start = Globals.score
	
	original_zoom = $Camera2D.zoom
	go_to_idle_state()
	update_ui()
	add_to_group("player")

	shield.visible = false
	has_shield = false
	shield.scale = Vector2(0.06, 0.06)

func _physics_process(delta: float) -> void:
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
	
	if final_da_fase:
		velocity.x = SPEED
		velocity.y += get_gravity().y * delta
		
		anim.play("walk")
		move_and_slide()
		return
	
	if Debug.enabled:
		$Camera2D.enabled = false
		return

	if status == PlayerState.swim:
		swim_state()
		move_and_slide()
		return
	
	if is_on_floor():
		coyote_timer = COYOTE_TIME
	
	if Input.is_action_just_pressed("jump"):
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

func apply_movement(delta):
	if status == PlayerState.dead:
		velocity.x = move_toward(velocity.x, 0, FRICTION * delta)
		return

	var direction := Input.get_axis("left", "right")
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
		
	Globals.morrer_na_fase()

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

func go_to_swim_state():
	status = PlayerState.swim
	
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

	anim.play("damage")

	if knock_sfx:
		knock_sfx.stop()
		knock_sfx.play()

func _on_hitbox_area_entered(area: Area2D) -> void:
	if status == PlayerState.dead:
		return

	if area.is_in_group("enemy_projectile"):
		var dmg = area.damage if "damage" in area else 1
		take_damage(dmg)
		if area.has_method("destroy"):
			area.destroy()
		else:
			area.queue_free()
		return

	if area.collision_layer == 4 or area.is_in_group("inimigo"):
		var target = area.get_parent()

		if "enemy_power" in target:

			if is_dashing_water:
				if self.power >= target.enemy_power:
					if not target.is_in_group("inimigo_sem_power"):
						absorb_power(target.enemy_power)

					if target.has_method("go_to_dead_state"):
						target.go_to_dead_state()
				else:
					var dir = (global_position - target.global_position).normalized()
					rebound(dir)

				return

			var is_above = global_position.y < (target.global_position.y - 2)

			if is_above:
				if target.is_in_group("aquatic_enemy"):
					return

				if self.power >= target.enemy_power:
					if not target.is_in_group("inimigo_sem_power"):
						absorb_power(target.enemy_power)

					bounce()

					if target.has_method("go_to_dead_state"):
						target.go_to_dead_state()
				else:
					velocity.y = -150
					take_damage(target.enemy_power)

			else:
				if target.enemy_power > self.power:
					take_damage(target.enemy_power)
				else:
					var push_dir = (global_position - target.global_position).normalized()
					rebound(push_dir)

func _on_lavacolisao_body_entered(body: Node2D) -> void:
	if body.is_in_group("LethalArea"):
		take_damage(power)

func _on_reload_timer_timeout() -> void:
	get_tree().reload_current_scene()

func drop_coins(amount):
	if amount <= 0:
		return

	var scene = preload("res://entities/dropped_coin.tscn")

	for i in amount:
		var coin = scene.instantiate()
		get_tree().current_scene.add_child(coin)
		coin.global_position = global_position

		var angle = randf() * TAU
		var speed = randf_range(200, 500)

		var dir = Vector2(cos(angle), sin(angle))

		coin.velocity = dir * speed

func take_damage(amount: int = 1):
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

	power -= amount
	if power < 0:
		power = 0
	update_ui()

	if power <= 0:
		if Globals.coins > 0:
			drop_coins(Globals.coins)
			Globals.coins = 0
		go_to_dead_state()
		return

	var dir = -1 if anim.flip_h else 1
	velocity.x = 200 * dir
	velocity.y = -250

	anim.play("damage")

	if hit_sfx:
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
	if has_node("ShieldBreakSFX"):
		$ShieldBreakSFX.play()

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
	
	var dir = Input.get_axis("left", "right")
	if dir == 0:
		return false
	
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

func apply_shrink(scale_factor: float):
	if is_small:
		return

	is_small = true
	original_scale = scale
	scale = Vector2(scale_factor, scale_factor)

	var tween = create_tween()
	tween.tween_property(
		$Camera2D,
		"zoom",
		original_zoom * 1.7,
		0.2
	)

func reset_size():
	if not is_small:
		return

	is_small = false
	scale = original_scale

	var tween = create_tween()
	tween.tween_property(
		$Camera2D,
		"zoom",
		original_zoom,
		0.2
	)
	
func iniciar_final_de_fase():
	final_da_fase = true
	velocity.x = SPEED
	anim.play("walk")

func _on_water_area_body_entered(body):
	if body == self:
		in_water = true
		go_to_swim_state()
		
func _on_water_area_body_exited(body):
	if body == self:
		in_water = false
		rotation = 0
		go_to_fall_state()

func swim_state():
	if is_dashing_water:
		return

	anim.flip_h = false

	var dir = Vector2(
		Input.get_axis("left", "right"),
		Input.get_axis("up", "down")
	)

	var swim_speed = 110.0

	if Input.is_action_just_pressed("water_dash"):
		do_water_dash()
		return

	if dir != Vector2.ZERO:
		dir = dir.normalized()
		velocity = velocity.lerp(dir * swim_speed, 0.2)
		water_last_rotation = dir.angle()
		rotation = lerp_angle(rotation, water_last_rotation, 0.2)
		anim.play("water_swim")
	else:
		velocity = velocity.lerp(Vector2.ZERO, 0.1)
		velocity.y = sin(Time.get_ticks_msec() * 0.005) * 15
		rotation = lerp_angle(rotation, water_last_rotation, 0.1)
		anim.play("water_idle")
		
func do_water_dash():
	is_dashing_water = true
	emit_signal("deu_dash_na_agua")

	var dir = Vector2(
		Input.get_axis("left", "right"),
		Input.get_axis("up", "down")
	)

	if dir == Vector2.ZERO:
		dir = Vector2.RIGHT if not anim.flip_h else Vector2.LEFT

	dir = dir.normalized()
	velocity = dir * 280.0

	anim.play("water_dash")
	rotation = dir.angle()

	await get_tree().create_timer(0.2).timeout
	is_dashing_water = false

func aplicar_correnteza(direcao: Vector2, forca: float, delta: float):
	velocity += direcao.normalized() * forca * delta
