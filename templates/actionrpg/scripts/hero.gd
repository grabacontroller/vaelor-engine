extends Node3D

## Minimal action-RPG starter: move with the arrow keys, hit Space to attack.
## Enemies drift toward the hero; replace the boxes with real scenes.

@export var speed := 6.0
@export var enemy_speed := 1.8
@export var attack_range := 3.0

var hero: MeshInstance3D
var camera: Camera3D
var enemies: Array[MeshInstance3D] = []


func _ready() -> void:
	_build()


func _build() -> void:
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(60, 60)
	ground.mesh = plane
	var ground_mat := StandardMaterial3D.new()
	ground_mat.albedo_color = Color(0.14, 0.15, 0.17)
	ground.material_override = ground_mat
	add_child(ground)

	hero = MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.height = 1.8
	capsule.radius = 0.5
	hero.mesh = capsule
	hero.position = Vector3(0, 0.9, 0)
	var hero_mat := StandardMaterial3D.new()
	hero_mat.albedo_color = Color(0.3, 0.75, 0.95)
	hero.material_override = hero_mat
	add_child(hero)

	for i in 6:
		var enemy := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(1.0, 1.0, 1.0)
		enemy.mesh = box
		enemy.position = Vector3(cos(i) * 6.0, 0.5, sin(i) * 6.0)
		var enemy_mat := StandardMaterial3D.new()
		enemy_mat.albedo_color = Color(0.85, 0.25, 0.25)
		enemy.material_override = enemy_mat
		enemies.append(enemy)
		add_child(enemy)

	camera = Camera3D.new()
	camera.position = Vector3(0, 9, 9)
	add_child(camera)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, -35, 0)
	sun.shadow_enabled = true
	add_child(sun)

	var world_env := WorldEnvironment.new()
	world_env.environment = Environment.new()
	world_env.environment.background_mode = Environment.BG_COLOR
	world_env.environment.background_color = Color(0.07, 0.08, 0.11)
	add_child(world_env)


func _process(delta: float) -> void:
	var dir := Vector3(
		Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left"),
		0.0,
		Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up"))
	if dir.length_squared() > 0.0:
		dir = dir.normalized()
	hero.position += dir * speed * delta

	for enemy in enemies:
		enemy.position = enemy.position.move_toward(hero.position, enemy_speed * delta)

	camera.position = hero.position + Vector3(0, 9, 9)
	camera.look_at(hero.position)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE:
		_attack()


func _attack() -> void:
	var hit := enemies.filter(func(e): return e.position.distance_to(hero.position) <= attack_range)
	for enemy in hit:
		enemies.erase(enemy)
		enemy.queue_free()
