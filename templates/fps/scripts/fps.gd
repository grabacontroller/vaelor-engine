extends Node3D

## Minimal first-person starter: mouse look, WASD movement, jumping, and
## shootable targets. Click to fire, Esc to release the mouse.

@export var speed := 6.0
@export var mouse_sensitivity := 0.0025
@export var jump_velocity := 5.0
@export var gravity := 9.8

var player: CharacterBody3D
var camera: Camera3D
var targets: Array[StaticBody3D] = []


func _ready() -> void:
	_build()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _build() -> void:
	var floor_body := StaticBody3D.new()
	var floor_shape_node := CollisionShape3D.new()
	var floor_box := BoxShape3D.new()
	floor_box.size = Vector3(60, 1, 60)
	floor_shape_node.shape = floor_box
	floor_body.add_child(floor_shape_node)

	var floor_mesh := MeshInstance3D.new()
	var floor_box_mesh := BoxMesh.new()
	floor_box_mesh.size = Vector3(60, 1, 60)
	floor_mesh.mesh = floor_box_mesh
	floor_body.add_child(floor_mesh)
	floor_body.position = Vector3(0, -0.5, 0)
	add_child(floor_body)

	for i in 8:
		var angle := TAU * float(i) / 8.0
		_add_target(Vector3(cos(angle) * 14.0, 1.0, sin(angle) * 14.0))

	player = CharacterBody3D.new()
	player.position = Vector3(0, 1.0, 0)

	var player_shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.height = 1.8
	capsule.radius = 0.4
	player_shape.shape = capsule
	player.add_child(player_shape)
	add_child(player)

	camera = Camera3D.new()
	camera.position = Vector3(0, 0.7, 0)
	player.add_child(camera)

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


func _add_target(pos: Vector3) -> void:
	var target := StaticBody3D.new()
	target.position = pos

	var shape_node := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.2, 1.6, 1.2)
	shape_node.shape = box
	target.add_child(shape_node)

	var mesh := MeshInstance3D.new()
	var box_mesh := BoxMesh.new()
	box_mesh.size = Vector3(1.2, 1.6, 1.2)
	mesh.mesh = box_mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.85, 0.25, 0.25)
	mesh.material_override = mat
	target.add_child(mesh)

	targets.append(target)
	add_child(target)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		player.rotate_y(-event.relative.x * mouse_sensitivity)
		camera.rotation.x = clampf(camera.rotation.x - event.relative.y * mouse_sensitivity, -1.4, 1.4)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_shoot()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _physics_process(delta: float) -> void:
	var input := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var dir := player.global_transform.basis * Vector3(input.x, 0.0, input.y)
	player.velocity.x = dir.x * speed
	player.velocity.z = dir.z * speed
	player.velocity.y -= gravity * delta

	if Input.is_action_just_pressed("ui_accept") and player.is_on_floor():
		player.velocity.y = jump_velocity

	player.move_and_slide()


func _shoot() -> void:
	var from := camera.global_position
	var to := from - camera.global_transform.basis.z * 100.0
	var query := PhysicsRayQueryParameters3D.create(from, to)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return

	var collider := hit.get("collider") as StaticBody3D
	if collider == null:
		return
	var idx := targets.find(collider)
	if idx >= 0:
		targets.remove_at(idx)
		collider.queue_free()
