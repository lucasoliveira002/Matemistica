extends Node

var enabled := false
var debug_ui

var debug_ui_scene = preload("res://debug/DebugUI.tscn")

func _ready():
	debug_ui = debug_ui_scene.instantiate()
	get_tree().root.add_child(debug_ui)
	debug_ui.visible = false

func toggle():
	enabled = !enabled

	if debug_ui:
		debug_ui.visible = enabled

	print("Debug:", enabled)
