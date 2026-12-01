extends Area2D

func _ready() -> void:
	await get_tree().create_timer(0.6).timeout
	queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemies"):
		body.take_damage(3)
	if body.is_in_group("player"):
		body.take_damage(1)
