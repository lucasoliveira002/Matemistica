extends CharacterBody2D

@export var speed := 500

func _ready():
	$Camera2D.enabled = true
	$AnimatedSprite2D.scale = Vector2(0.05, 0.05)
	add_to_group("debug")
	
func _physics_process(delta):
	if !Debug.enabled:
		return
	
	var dir = Vector2.ZERO
	
	if Input.is_action_pressed("ui_right"):
		dir.x += 1
	if Input.is_action_pressed("ui_left"):
		dir.x -= 1
	if Input.is_action_pressed("ui_down"):
		dir.y += 1
	if Input.is_action_pressed("ui_up"):
		dir.y -= 1
	
	# 🔥 MOVIMENTO SEM FÍSICA (ESSENCIAL)
	global_position += dir.normalized() * speed * delta

@export var objetos: Array[PackedScene]
var index := 0

func update_visual():
	if objetos.size() == 0:
		return
	
	var temp = objetos[index].instantiate()
	
	var anim = temp.get_node_or_null("AnimatedSprite2D")
	var sprite = temp.get_node_or_null("Sprite2D")
	
	if anim:
		# usa animação
		$AnimatedSprite2D.sprite_frames = anim.sprite_frames
		$AnimatedSprite2D.animation = anim.animation
		$AnimatedSprite2D.frame = 0
		$AnimatedSprite2D.play()
	
	elif sprite:
		# converte sprite estático em animação simples
		var frames = SpriteFrames.new()
		frames.add_animation("default")
		frames.add_frame("default", sprite.texture)
		
		$AnimatedSprite2D.sprite_frames = frames
		$AnimatedSprite2D.animation = "default"
		$AnimatedSprite2D.frame = 0
		$AnimatedSprite2D.play()
	
	else:
		print("Objeto sem sprite:", temp.name)
	
	temp.queue_free()

func _input(event):
	if !Debug.enabled:
		return
	
	if event.is_action_pressed("debug_next"):
		index = (index + 1) % objetos.size()
		update_visual()
		print("Trocando para:", index)
	
	if event.is_action_pressed("debug_prev"):
		index = (index - 1 + objetos.size()) % objetos.size()
		update_visual()
	
	if event.is_action_pressed("debug_spawn"):
		var obj = objetos[index].instantiate()
		obj.global_position = $AnimatedSprite2D.global_position + Vector2(0, -8)
		get_tree().current_scene.add_child(obj)
