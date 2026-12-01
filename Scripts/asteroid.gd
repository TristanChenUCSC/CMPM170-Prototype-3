extends StaticBody2D

@onready var sprite : Sprite2D = $Sprite2D
@onready var label : Label = $Label

@export var max_hp : int = 5
var cur_hp : int = max_hp

var explosion_scene : PackedScene = preload("res://Scenes/explosion.tscn")

func _ready() -> void:
	label.text = str(cur_hp)

func take_damage(dmg: int):
	cur_hp -= dmg
	label.text = str(cur_hp)
	if cur_hp <= 0:
		var explosion = explosion_scene.instantiate()
		get_tree().current_scene.add_child.call_deferred(explosion)
		explosion.global_position = global_position
		explosion.scale = Vector2(2.5, 2.5)
		queue_free()
	
	sprite.modulate.a = 0.5
	await get_tree().create_timer(0.1).timeout
	sprite.modulate.a = 1.0
