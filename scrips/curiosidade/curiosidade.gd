extends CanvasLayer

@export var falas: Array[String] = []

var fala_atual := 0

@onready var label = $ColorRect/Label
@onready var botao = $Okay


func _ready() -> void:
	visible = false
	
	# quebra de linha automática
	label.autowrap_mode = TextServer.AUTOWRAP_WORD
	
	# alinhamento (opcional)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	
	# contorno do texto
	var settings = LabelSettings.new()
	settings.outline_size = 4
	settings.outline_color = Color.BLACK
	
	label.label_settings = settings


func iniciar():
	fala_atual = 0
	visible = true
	get_tree().paused = true
	
	if falas.size() > 0:
		label.text = falas[0]
		botao.text = "Continuar"


func _on_okay_pressed() -> void:
	fala_atual += 1
	
	if fala_atual < falas.size():
		label.text = falas[fala_atual]
		
		if fala_atual == falas.size() - 1:
			botao.text = "Fechar"
	else:
		fechar()


func fechar():
	visible = false
	get_tree().paused = false
