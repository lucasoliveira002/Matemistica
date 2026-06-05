extends Node2D

# Carrega a cena do Title Card que criamos
const TITLE_CARD = preload("res://entities/TitleCard.tscn")

func _ready() -> void:
	# 1. Instancia a tela de entrada
	var intro = TITLE_CARD.instantiate()
	add_child(intro)
	
	# 2. Passa os nomes que você quer que apareçam
	intro.iniciar_entrada("Jardins Somados", "ACT 1")
	
	# (Opcional) Bloqueie os comandos do jogador aqui se não quiser 
	# que ele ande enquanto a intro acontece, liberando depois.
