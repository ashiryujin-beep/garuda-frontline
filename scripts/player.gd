# Pilot: gerak orang ketiga, menembak hitscan, kontrol sentuh dan keyboard/mouse.
extends CharacterBody3D

signal died

const Model := preload("res://scripts/character_model.gd")
const SPEED := 7.0
const JUMP := 6.0
const DRAG := 0.004 # kecepatan jatuh terminal sekitar 50 m/s

var game
var camera: Camera3D
var hp := 100.0
var ammo := 30
var move_input := Vector2.ZERO # diisi HUD
var firing := false
var _yaw := 0.0
var _pitch := -0.2
var _cooldown := 0.0
var _reload := 0.0
var _pivot := Node3D.new()
var _model: Node3D


func _ready() -> void:
	collision_layer = 2
	var col := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.4
	shape.height = 1.8
	col.shape = shape
	col.position.y = 0.9
	add_child(col)
	_model = Model.new()
	_model.setup(Color(0.23, 0.3, 0.18), Color(0.8, 0.75, 0.65))
	add_child(_model)
	_pivot.position.y = 1.7
	add_child(_pivot)
	var arm := SpringArm3D.new()
	arm.spring_length = 4.0
	arm.position.x = 0.7
	arm.add_excluded_object(get_rid())
	_pivot.add_child(arm)
	camera = Camera3D.new()
	camera.far = 1400.0
	camera.fov = 70.0
	arm.add_child(camera)
	camera.make_current()


func look(delta_px: Vector2) -> void:
	_yaw -= delta_px.x * 0.004
	_pitch = clampf(_pitch - delta_px.y * 0.004, -1.1, 0.9)


func jump() -> void:
	if is_on_floor():
		velocity.y = JUMP


func reload() -> void:
	if _reload <= 0.0 and ammo < 30:
		_reload = 1.4


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		look(event.relative)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		firing = event.pressed
	elif event is InputEventKey and event.pressed:
		if event.keycode == KEY_ESCAPE:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		elif event.keycode == KEY_R:
			reload()
		elif event.keycode == KEY_SPACE:
			jump()


func _physics_process(delta: float) -> void:
	rotation.y = _yaw
	_pivot.rotation.x = _pitch
	var dir := move_input
	dir.x += float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A))
	dir.y += float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W))
	dir = dir.limit_length(1.0)
	var wish := transform.basis * Vector3(dir.x, 0, dir.y) * SPEED
	velocity.x = wish.x
	velocity.z = wish.z
	velocity.y -= 9.8 * delta
	velocity.y -= DRAG * velocity.y * absf(velocity.y) * delta
	move_and_slide()
	_model.animate(Vector2(velocity.x, velocity.z).length(), delta)
	if global_position.y < -20.0:
		global_position = Vector3(0, 8, 0)
		velocity = Vector3.ZERO

	_cooldown -= delta
	if _reload > 0.0:
		_reload -= delta
		if _reload <= 0.0:
			ammo = 30
	elif firing and _cooldown <= 0.0:
		_shoot()


func _shoot() -> void:
	if ammo <= 0:
		reload()
		return
	ammo -= 1
	_cooldown = 0.12
	game.sfx.play_at("shot", global_position + Vector3.UP * 1.4)
	var from := camera.global_position
	var to := from - camera.global_transform.basis.z * 300.0
	var query := PhysicsRayQueryParameters3D.create(from, to, 0xFFFFFFFF, [get_rid()])
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		game.apply_hit(hit, (to - from).normalized(), 25.0)


func damage(amount: float) -> void:
	hp -= amount
	if hp <= 0.0:
		hp = 100.0
		global_position = Vector3(0, 5, 10)
		died.emit()
