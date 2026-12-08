extends Node3D

## Minimal city-builder starter: an orthographic top-down camera and a grid you
## place buildings on with the left mouse button.

const GRID := 20
const TILE := 2.0

var camera: Camera3D
var cells := {}


func _ready() -> void:
	_build()


func _build() -> void:
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(GRID * TILE, GRID * TILE)
	ground.mesh = plane
	ground.position = Vector3(GRID * TILE * 0.5, 0, GRID * TILE * 0.5)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.2, 0.24, 0.22)
	ground.material_override = mat
	add_child(ground)

	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = GRID * TILE + 8.0
	camera.position = Vector3(GRID * TILE * 0.5, 30.0, GRID * TILE * 0.5)
	camera.rotation_degrees = Vector3(-90, 0, 0)
	add_child(camera)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-60, -30, 0)
	sun.shadow_enabled = true
	add_child(sun)

	var world_env := WorldEnvironment.new()
	world_env.environment = Environment.new()
	world_env.environment.background_mode = Environment.BG_COLOR
	world_env.environment.background_color = Color(0.08, 0.09, 0.12)
	add_child(world_env)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var mouse := get_viewport().get_mouse_position()
		var from := camera.project_ray_origin(mouse)
		var dir := camera.project_ray_normal(mouse)
		var hit = Plane(Vector3.UP, 0.0).intersects_ray(from, dir)
		if hit != null:
			_place(Vector2i(floori(hit.x / TILE), floori(hit.z / TILE)))


func _place(cell: Vector2i) -> void:
	if cell.x < 0 or cell.y < 0 or cell.x >= GRID or cell.y >= GRID or cells.has(cell):
		return

	var building := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(TILE * 0.85, 1.0, TILE * 0.85)
	building.mesh = box
	building.position = Vector3((cell.x + 0.5) * TILE, 0.5, (cell.y + 0.5) * TILE)

	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color.from_hsv(fmod(cell.x * 0.13 + cell.y * 0.07, 1.0), 0.45, 0.85)
	building.material_override = mat

	add_child(building)
	cells[cell] = building
