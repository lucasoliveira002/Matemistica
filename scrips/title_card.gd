extends CanvasLayer

@onready var label_nome = $Control/Label_NomeFase
@onready var label_subtitulo = $Control/Label_Subtitulo
@onready var animation_player = $AnimationPlayer

func _ready() -> void:
	# Oculta por padrão até que seja chamada
	hide()

# Função que as suas fases vão chamar para iniciar o texto
func iniciar_entrada(nome_da_fase: String, subtitulo: String) -> void:
	show()
	label_nome.text = nome_da_fase
	label_subtitulo.text = subtitulo
	
	# Dá o play na animação que criamos
	animation_player.play("entrar_e_sair")
	
	# Espera a animação terminar antes de sumir com o nó de vez
	await animation_player.animation_finished
	queue_free() # Remove a tela de introdução da memória
