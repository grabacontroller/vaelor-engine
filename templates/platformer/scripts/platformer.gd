extends Node2D

## Minimal 2D platformer starter: a CharacterBody2D, a short platform course,
## and a follow camera. Arrow keys move, Space or Enter jumps.

const SPEED := 320.0
const JUMP_VELOCITY := -560.0
const GRAVITY := 1600.0

var player: CharacterBody2D


func _ready() -> void:
	_build()


func _build() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.05, 0.07, 0.12)
	bg.position = Vector2(-2000, -1200)
	bg.size = Vector2(4000, 2400)
	bg.z_index = -10
	add_child(bg)

	_make_platform(Vector2(0, 300), Vector2(900, 40), Color(0.18, 0.30, 0.22))
	_make_platform(Vector2(-260, 180), Vector2(220, 28), Color(0.20, 0.35, 0.50))
	_make_platform(Vector2(0, 60), Vector2(180, 28), Color(0.20, 0.35, 0.50))
	_make_platform(Vector2(280, -60), Vector2(220, 28), Color(0.20, 0.35, 0.50))
	_make_platform(Vector2(520, -180), Vector2(220, 28), Color(0.20, 0.35, 0.50))

	player = CharacterBody2D.new()
	player.position = Vector2(-380, 240)

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(28, 48)
	shape.shape = rect
	player.add_child(shape)

	var visual := ColorRect.new()
	visual.size = Vector2(28, 48)
	visual.position = Vector2(-14, -24)
	visual.color = Color(0.45, 0.80, 1.0)
	player.add_child(visual)

	var camera := Camera2D.new()
	camera.position_smoothing_enabled = true
	player.add_child(camera)

	add_child(player)


func _make_platform(pos: Vector2, size: Vector2, color: Color) -> void:
	var body := StaticBody2D.new()
	body.position = pos

	var shape_node := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	shape_node.shape = rect
	body.add_child(shape_node)

	var visual := ColorRect.new()
	visual.size = size
	visual.position = -size * 0.5
	visual.color = color
	body.add_child(visual)

	add_child(body)


func _physics_process(delta: float) -> void:
	var dir := Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")
	player.velocity.x = dir * SPEED
	player.velocity.y += GRAVITY * delta

	if Input.is_action_just_pressed("ui_accept") and player.is_on_floor():
		player.velocity.y = JUMP_VELOCITY

	player.move_and_slide()
