extends CharacterBody2D


const SPEED = 300.0
const JUMP_VELOCITY = -400.0

@export var max_hp : int = 3
var cur_hp : int = max_hp

@export var reload_timer : float = 0.5
@export var invulnerable_timer : float = 1.0

@onready var shield = $Shield
@onready var shield_collision = $Shield/CollisionShape2D
@onready var sprite = $Sprite2D
@onready var lives_label = $"../UI/Lives_label"
@onready var death_screen = $"../UI/DeathScreen"

var can_shoot : bool = true
var invulnerable : bool = false

var projectile_scene : PackedScene = preload("res://Scenes/Projectiles/projectile.tscn")

func _ready() -> void:
	lives_label.text = "Lives: " + str(cur_hp)
	shield.visible = false
	shield_collision.disabled = true
	death_screen.visible = false

func _physics_process(_delta: float) -> void:

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_vector("move_left", "move_right","move_up","move_down")
	if direction:
		velocity = direction * SPEED
	else:
		velocity = Vector2.ZERO

	move_and_slide()
	
func _process(_delta: float) -> void:
	var mouse_pos : Vector2 = get_global_mouse_position()
	var mouse_dir : Vector2 = (mouse_pos - global_position).normalized()
	
	rotation = mouse_dir.angle() + PI / 2
	
	if Input.is_action_just_pressed("shoot") and can_shoot and !shield.visible:
		shoot(mouse_dir)
		
		can_shoot = false
		await get_tree().create_timer(reload_timer).timeout
		can_shoot = true
		
	if Input.is_action_just_pressed("toggle_mode"):
		if shield.visible:
			shield.visible = false
			shield_collision.disabled = true
		else:
			if !shield.broken:
				shield.visible = true
				shield_collision.disabled = false
	
func shoot(mouse_dir: Vector2) -> void:
	var projectile = projectile_scene.instantiate()
	get_tree().current_scene.add_child(projectile)
	
	var spawn_offset = 40
	
	projectile.direction = mouse_dir
	projectile.global_position = global_position + (mouse_dir * spawn_offset)
	
func take_damage(dmg: int):
	if invulnerable:
		return
	cur_hp -= dmg
	lives_label.text = "Lives: " + str(cur_hp)
	if cur_hp <= 0:
		cur_hp = 0
		lives_label.text = "Lives: " + str(cur_hp)
		death_screen.visible = true
		set_physics_process(false)
		set_process(false)
		return
	
	sprite.modulate.a = 0.5
	await get_tree().create_timer(0.1).timeout
	sprite.modulate.a = 1.0
	
	invulnerable = true
	await get_tree().create_timer(invulnerable_timer).timeout
	invulnerable = false

func _on_shield_shield_broken() -> void:
	shield.visible = false
	shield_collision.set_deferred("disabled", true)
	
func recover_shield() -> void:
	shield.recover()
