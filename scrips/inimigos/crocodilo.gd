extends CharacterBody2D

const SPEED: float = 80.0

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var ground: RayCast2D = $GroundDetector
@onready var wall: RayCast2D = $WallDetector
@onready var hitbox: Area2D = $Hitbox
@onready var label_power: Label = $Label

@export var enemy_power: int = 4
@export var crocodile_scene: PackedScene

var direction: int = -1
var estado: String = "andando"
var is_dead: bool = false
var invincible: bool = false

# só filhos podem dar power
var gives_power: bool = false


func _ready() -> void:
	add_to_group("inimigo")

	anim.play("walk")
	update_label()

	hitbox.area_entered.connect(_on_hitbox_area_entered)


func update_label() -> void:
	if label_power:
		label_power.text = str(enemy_power)
		label_power.visible = true
		label_power.z_index = 10


# =========================
# MOVIMENTO
# =========================
func _physics_process(delta: float) -> void:
	if is_dead:
		return

	if not is_on_floor():
		velocity += get_gravity() * delta

	if estado == "andando":
		if not ground.is_colliding() or wall.is_colliding():
			turn()

		velocity.x = SPEED * direction

	move_and_slide()


func turn() -> void:
	direction *= -1
	anim.flip_h = direction > 0
	ground.target_position.x = abs(ground.target_position.x) * direction
	wall.target_position.x = abs(wall.target_position.x) * direction


# =========================
# HITBOX
# =========================
func _on_hitbox_area_entered(area: Area2D) -> void:
	if is_dead or invincible:
		return

	if not area.is_in_group("player"):
		return

	var player: Node = area.get_parent()

	if not player.has_method("take_damage"):
		return

	player.take_damage()


# =========================
# MORTE (SEM POWER NO PAI)
# =========================
func go_to_dead_state() -> void:
	if is_dead:
		return

	is_dead = true

	Globals.score += 100
	
	# efeito de morte
	var explosion = preload("res://entities/recursos/explosion.tscn").instantiate()
	get_tree().current_scene.add_child(explosion)
	explosion.global_position = global_position
	
	# ❌ PAI NÃO DÁ POWER MAIS

	var player: Node = get_tree().get_first_node_in_group("player")

	if crocodile_scene != null and enemy_power > 1:
		split()

	set_collision_layer(0)
	set_collision_mask(0)

	hitbox.set_deferred("monitoring", false)
	label_power.visible = false

	queue_free()


# =========================
# SPLIT
# =========================
func split() -> void:
	var new_power: int = maxi(int(enemy_power / 2), 1)

	for i in range(2):
		var child: CharacterBody2D = crocodile_scene.instantiate()
		get_tree().current_scene.add_child(child)

		child.global_position = global_position + Vector2(-20 if i == 0 else 20, 0)

		child.enemy_power = new_power
		
		# 🔥 Define a direção oposta para cada filho (Esquerda = -1, Direita = 1)
		child.direction = -1 if i == 0 else 1
		
		# 🔥 Ajusta o sprite e os raycasts para olharem na direção correta desde o nascimento
		child.anim.flip_h = child.direction > 0
		child.ground.target_position.x = abs(child.ground.target_position.x) * child.direction
		child.wall.target_position.x = abs(child.wall.target_position.x) * child.direction

		child.scale = Vector2(0.75, 0.75)

		# 🔥 FILHOS podem dar power
		child.gives_power = true

		child.call_deferred("update_label")
		child.call_deferred("start_invincibility")


# =========================
# INVENCIBILIDADE
# =========================
func start_invincibility() -> void:
	invincible = true

	hitbox.set_deferred("monitoring", false)

	await get_tree().create_timer(1.5).timeout

	invincible = false
	hitbox.set_deferred("monitoring", true)
