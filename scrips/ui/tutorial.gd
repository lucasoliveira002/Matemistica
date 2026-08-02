extends CanvasLayer


func esconder_tutorial():
	var t = create_tween()
	t.tween_property(self,"modulate:a",0.0,0.4)
	await t.finished
	visible = false
