extends Area2D

var coins := 1

@onready var anim: AnimatedSprite2D = $anim
@onready var coin_sfx: AudioStreamPlayer2D = $CoinSFX

var is_collected := false


func _ready() -> void:
	pass


func _on_body_entered(body: Node2D) -> void:
	if is_collected:
		return

	if body.is_in_group("Player") or body.has_method("absorb_power"):
		is_collected = true

		Globals.coins += coins

		# animação
		if anim:
			anim.play("collect")

		# som (não corta mais)
		if coin_sfx:
			coin_sfx.pitch_scale = randf_range(0.9, 1.1)
			coin_sfx.play()

		# desativa colisão imediatamente (evita double hit)
		set_deferred("monitoring", false)

		# some rápido depois do feedback
		await get_tree().create_timer(0.15).timeout
		queue_free()
