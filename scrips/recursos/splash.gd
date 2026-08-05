extends Node2D

@export var som_fraco: AudioStream
@export var som_forte: AudioStream

@onready var anim = $AnimatedSprite2D
@onready var audio = $AudioStreamPlayer2D

var pronto := false

func _ready():
	pronto = true


func tocar(velocidade: float):

	if not pronto:
		await ready

	anim.play("splash")

	if velocidade > 250:
		audio.stream = som_forte
		audio.volume_db = 0
	else:
		audio.stream = som_fraco
		audio.volume_db = -5

	audio.play()
