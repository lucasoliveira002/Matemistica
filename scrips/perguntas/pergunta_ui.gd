extends CanvasLayer

signal resposta_correta

var data: PerguntaData

func set_pergunta(p: PerguntaData):
	data = p

func _ready():
	get_tree().paused = true

	$Panel/Label.text = data.pergunta

	var botoes = $Panel/GridContainer.get_children()

	for i in range(botoes.size()):
		botoes[i].text = data.alternativas[i]
		botoes[i].pressed.connect(_on_resposta.bind(i))


func _on_resposta(indice: int):
	if indice == data.correta:
		print("Correto!")
		resposta_correta.emit()
		
	else:
		print("Errado!")

	fechar()


func fechar():
	get_tree().paused = false
	queue_free()
