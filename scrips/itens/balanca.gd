extends Area2D

var tempo := 0.0
var amplitude := 10.0
var velocidade := 2.0
var posicao_inicial := Vector2.ZERO

func _ready() -> void:
	posicao_inicial = position

func _process(delta: float) -> void:
	tempo += delta * velocidade
	position.y = posicao_inicial.y + sin(tempo) * amplitude

func _on_body_entered(body: Node2D) -> void:
	if body.name != "Player":
		return

	$CollisionShape2D.disabled = true
	visible = false
	
	var som = AudioStreamPlayer.new()
	som.stream = $AudioStreamPlayer.stream
	som.process_mode = Node.PROCESS_MODE_ALWAYS

	get_tree().current_scene.add_child(som)

	som.play()
	som.finished.connect(som.queue_free)
	
	var popup_scene = preload("res://popup/itens/popup_info_balanca.tscn")
	var popup = popup_scene.instantiate()

	get_tree().root.add_child(popup)
	popup.abrir()

	queue_free()
