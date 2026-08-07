extends Area2D

@export var direcao := Vector2.RIGHT
@export var forca := 2000.0

var corpos := []

func _ready():
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body):
	if body.is_in_group("player"):
		corpos.append(body)

func _on_body_exited(body):
	if body.is_in_group("player"):
		corpos.erase(body)

func _physics_process(delta):
	for body in corpos:
		if body.has_method("aplicar_correnteza"):
			body.aplicar_correnteza(direcao, forca, delta)
