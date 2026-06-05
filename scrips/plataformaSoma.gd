extends AnimatableBody2D

@export var required_power: int = 24  
@export var move_speed: float = 0.3   
@export var distance: Vector2 = Vector2(390, 0) 

@onready var label: Label = $Label
@onready var initial_position: Vector2 = global_position
@onready var target_position: Vector2 = global_position + distance

var is_active: bool = false
var progress: float = 0.0

func _ready() -> void:
	
	label.text = "Min: " + str(required_power)
	label.modulate = Color.RED

func _physics_process(delta: float) -> void:
	if is_active:
		move_platform(delta)

func move_platform(delta: float) -> void:
	progress += delta * move_speed
	progress = clamp(progress, 0.0, 1.0)
	
	global_position = initial_position.lerp(target_position, progress)
	
	
	if progress >= 1.0:
		is_active = false
		label.visible = false 



func _on_activation_area_body_entered(body: Node2D) -> void:
	if progress < 1.0:
		
		if "power" in body or body.has_method("absorb_power"):
			if body.power >= required_power:
				is_active = true
				label.modulate = Color.GREEN 
				
			else:
				label.modulate = Color.RED
				print("Poder insuficiente!")

func _on_activation_area_body_exited(body: Node2D) -> void:
	
	if progress < 1.0 and not is_active:
		label.modulate = Color.RED
