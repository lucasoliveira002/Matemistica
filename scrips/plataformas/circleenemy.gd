extends Node2D

@export var shoot_interval := 1.2
@export var ray_scene: PackedScene
@export var diameter_scene: PackedScene

@export var float_amplitude := 10.0
@export var float_speed := 2.0

var timer := 0.0
var attack_index := 0

var base_y := 0.0
var time := 0.0

@onready var collision = $CollisionShape2D

func _ready():
	base_y = global_position.y

func _process(delta):
	time += delta
	global_position.y = base_y + sin(time * float_speed) * float_amplitude
	
	timer -= delta
	
	if timer <= 0:
		timer = shoot_interval
		shoot()

func shoot():
	match attack_index:
		0:
			shoot_ray()
		1:
			shoot_ray()
		2:
			shoot_diameter()
	
	attack_index += 1
	
	if attack_index > 2:
		attack_index = 0

func shoot_ray():
	if ray_scene == null:
		print("ray_scene não definido")
		return
	
	var ray = ray_scene.instantiate()
	ray.global_position = global_position
	
	get_tree().current_scene.add_child(ray)


func shoot_diameter():
	if diameter_scene == null:
		print("diameter_scene não definido")
		return
	
	var d = diameter_scene.instantiate()
	d.global_position = global_position
	
	if collision.shape is CircleShape2D:
		d.max_length = collision.shape.radius
	
	get_tree().current_scene.add_child(d)
