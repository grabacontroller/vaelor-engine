extends Node3D

## Minimal arcade racer starter: a car, a ring of markers, and a chase camera.
## Arrow keys drive. Replace the procedural geometry with your own assets.

@export var acceleration := 26.0
@export var max_speed := 30.0
@export var turn_rate := 1.6
@export var drag := 8.0

var speed := 0.0
var car: Node3D
var camera: Camera3D


func _ready() -> void:
	_build_world()


func _build_world() -> void:
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(140, 140)
	ground.mesh = plane
	var ground_mat := StandardMaterial3D.new()
	ground_mat.albedo_color = Color(0.13, 0.15, 0.18)
	ground.material_override = ground_mat
	add_child(ground)

	for i in 40:
		var angle := TAU * float(i) / 40.0
		var marker := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(3.0, 0.4, 3.0)
		marker.mesh = box
		marker.position = Vector3(cos(angle) * 42.0, 0.2, sin(angle) * 42.0)
		add_child(marker)

	car = Node3D.new()
	var body := MeshInstance3D.new()
	var body_mesh := BoxMesh.new()
	body_mesh.size = Vector3(1.8, 0.6, 4.0)
	body.mesh = body_mesh
	var body_mat := StandardMaterial3D.new()
	body_mat.albedo_color = Color(0.55, 0.25, 0.9)
	body.material_override = body_mat
	car.add_child(body)
	car.position = Vector3(0, 0.4, 0)
	add_child(car)

	camera = Camera3D.new()
	camera.position = Vector3(0, 5, 10)
	add_child(camera)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, -35, 0)
	sun.shadow_enabled = true
	add_child(sun)

	var world_env := WorldEnvironment.new()
	world_env.environment = Environment.new()
	world_env.environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	sky.sky_material = ProceduralSkyMaterial.new()
	world_env.environment.sky = sky
	add_child(world_env)


func _process(delta: float) -> void:
	var throttle := Input.get_action_strength("ui_up") - Input.get_action_strength("ui_down")
	var steer := Input.get_action_strength("ui_left") - Input.get_action_strength("ui_right")

	speed += throttle * acceleration * delta
	if is_zero_approx(throttle):
		speed = move_toward(speed, 0.0, drag * delta)
	speed = clampf(speed, -max_speed * 0.4, max_speed)

	car.rotate_y(steer * turn_rate * delta * clampf(absf(speed) / max_speed, 0.0, 1.0))
	car.position -= car.global_transform.basis.z * speed * delta

	var desired := car.position + car.global_transform.basis.z * 10.0 + Vector3.UP * 5.0
	camera.position = camera.position.lerp(desired, 1.0 - pow(0.001, delta))
	camera.look_at(car.position + Vector3.UP * 0.5)
