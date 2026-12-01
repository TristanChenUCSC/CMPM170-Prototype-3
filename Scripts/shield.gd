extends StaticBody2D

signal shield_broken

@onready var shields_label : Label = $"../../UI/Shields_label"

@export var max_hp : int = 3
var cur_hp : int = max_hp
var broken : bool = false

func _ready() -> void:
	shields_label.text = "Shield Health: " + str(cur_hp)

func take_damage(dmg: int):
	cur_hp -= dmg
	if cur_hp <= 0:
		cur_hp = 0
		broken = true
		shield_broken.emit()
		
	shields_label.text = "Shield Health: " + str(cur_hp)
		
func recover():
	cur_hp = max_hp
	shields_label.text = "Shield Health: " + str(cur_hp)
	broken = false
