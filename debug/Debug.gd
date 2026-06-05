extends Node

var enabled := false

func toggle():
	enabled = !enabled
	print("Debug:", enabled)
	
	
var debug_ui_scene = preload("res://debug/DebugUI.tscn")

func _ready():
	var ui = debug_ui_scene.instantiate()
	get_tree().current_scene.add_child(ui)
