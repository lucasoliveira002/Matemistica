extends Node2D

@export var proxima_fase: PackedScene

func _ready():
	add_to_group("level")
	print("PROXIMA FASE DEBUG:", proxima_fase)
