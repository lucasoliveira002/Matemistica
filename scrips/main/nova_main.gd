extends CanvasLayer

@onready var fade = $ColorRect
@onready var logo = $Logo
@onready var splash = $Splash
@onready var nuvens = $Nuvens
@onready var titulo = $Titulo

@onready var bg_music = $bg_music
@onready var logo_sound = $LogoSound

@onready var animados = $Animados
@onready var jogar = $BotaoJogar
@onready var creditos = $BotaoCreditos
@onready var sair = $BotaoSair

# =========================
# 🎬 CONFIG TEMPOS
# =========================
@export var tempo_logo := 2.0
@export var tempo_splash := 2.0
@export var velocidade_fade := 1.5

# =========================
# ☁️ NUVENS
# =========================
@export var velocidade_nuvens := 50.0
@export var limite_esquerda := -200.0
@export var respawn_direita := 1200.0

# =========================
# 🏷️ TÍTULO
# =========================
@export var velocidade_entrada := 300.0
@export var posicao_final_titulo_x := 400.0
@export var amplitude_flutuacao := 10.0
@export var velocidade_flutuacao := 2.0

# =========================
# 🧠 CONTROLE
# =========================
var estado := "fade_in_logo"
var timer := 0.0

var titulo_entrou := false
var tempo := 0.0
var titulo_base_y := 0.0

var logo_tocou := false
var atual_anim := ""

func _ready():
	# =========================
	# INTRO SETUP
	# =========================
	logo.visible = true
	splash.visible = false
	nuvens.visible = false
	titulo.visible = false

	fade.color.a = 1.0
	titulo_base_y = titulo.position.y

	# =========================
	# MENU SETUP
	# =========================
	_hide_animados()

	jogar.mouse_entered.connect(func(): _show_anim("animacao1"))
	creditos.mouse_entered.connect(func(): _show_anim("animacao2"))
	sair.mouse_entered.connect(func(): _show_anim("animacao3"))

	jogar.mouse_exited.connect(_hide_animados)
	creditos.mouse_exited.connect(_hide_animados)
	sair.mouse_exited.connect(_hide_animados)
	
	jogar.visible = false
	creditos.visible = false
	sair.visible = false

	jogar.disabled = true
	creditos.disabled = true
	sair.disabled = true
func _process(delta):
	match estado:

		"fade_in_logo":
			fade.color.a -= velocidade_fade * delta
			if fade.color.a <= 0:
				fade.color.a = 0
				estado = "mostra_logo"
				timer = tempo_logo

		"mostra_logo":
			if not logo_tocou:
				logo_sound.play()
				logo_tocou = true

			timer -= delta
			if timer <= 0:
				estado = "fade_out_logo"

		"fade_out_logo":
			fade.color.a += velocidade_fade * delta
			if fade.color.a >= 1:
				fade.color.a = 1
				logo.visible = false
				splash.visible = true
				estado = "fade_in_splash"

		"fade_in_splash":
			fade.color.a -= velocidade_fade * delta
			if fade.color.a <= 0:
				fade.color.a = 0
				estado = "mostra_splash"
				timer = tempo_splash

		"mostra_splash":
			timer -= delta
			if timer <= 0:
				estado = "fade_para_menu"

		"fade_para_menu":
			fade.color.a += velocidade_fade * delta
			if fade.color.a >= 1:
				fade.color.a = 1
				splash.visible = false
				nuvens.visible = true
				titulo.visible = true

				bg_music.volume_db = -30
				bg_music.play()

				var tween = create_tween()
				tween.tween_property(bg_music, "volume_db", 0, 2.0)

				estado = "fade_in_menu"

		"fade_in_menu":
			fade.color.a -= velocidade_fade * delta
			if fade.color.a <= 0:
				fade.color.a = 0
				estado = "menu"


		"menu":
			_animar_nuvens(delta)
			_animar_titulo(delta)

func _animar_nuvens(delta):
	nuvens.position.x -= velocidade_nuvens * delta
	
	if nuvens.position.x < limite_esquerda:
		nuvens.position.x = respawn_direita

func _animar_titulo(delta):
	if not titulo_entrou:
		titulo.position.x += velocidade_entrada * delta
		
		if titulo.position.x >= posicao_final_titulo_x:
			titulo.position.x = posicao_final_titulo_x
			titulo_entrou = true

			_ativar_botoes()
	else:
		tempo += delta
		titulo.position.y = titulo_base_y + sin(tempo * velocidade_flutuacao) * amplitude_flutuacao

func _hide_animados():
	for anim in animados.get_children():
		if anim is AnimatedSprite2D:
			anim.stop()
			anim.visible = false

func _show_anim(nome: String):
	if atual_anim == nome:
		return

	atual_anim = nome
	_hide_animados()

	var anim = animados.get_node(nome)

	if anim is AnimatedSprite2D:
		anim.visible = true
		anim.play()
		
func _ativar_botoes():
	jogar.visible = true
	creditos.visible = true
	sair.visible = true

	jogar.disabled = false
	creditos.disabled = false
	sair.disabled = false


func _on_botao_jogar_pressed() -> void:
	get_tree().change_scene_to_file("res://scene/cutsceneInicial.tscn")


func _on_botao_sair_pressed() -> void:
	get_tree().quit()
