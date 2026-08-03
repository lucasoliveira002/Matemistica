extends Node2D

@export var textura_custom: Texture2D

@onready var sprite := $Crystal/AnimatedSprite2D

func _ready():
	if textura_custom:
		var frames = SpriteFrames.new()
		frames.add_animation("idle")
		frames.add_frame("idle", textura_custom)
		
		sprite.sprite_frames = frames
		sprite.play("idle")
