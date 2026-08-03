extends Control

# Arraste o nó VideoStreamPlayer para cá segurando Ctrl

@onready var video_player: VideoStreamPlayer = $video

func _ready():
	# Conecta o sinal que avisa quando o vídeo acabou
	video_player.finished.connect(_on_video_finished)

func _on_video_finished():
	# Muda para a cena do seu nível
	get_tree().change_scene_to_file("res://scene/tutorial.tscn")

func _input(event):
	# Opcional: Pular a cutscene ao apertar 'Espaço' ou 'Esc'
	if event.is_action_pressed("accept"):
		_on_video_finished()
