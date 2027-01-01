# Prajurit musuh: mengikuti titik formasi dari Squad lewat navmesh (Recast).
extends CharacterBody3D

const Model := preload("res://scripts/character_model.gd")
const SPEED := 4.2

var game
var slot := Vector3.ZERO
var hp := 75.0
var _agent := NavigationAgent3D.new()
var _model: Node3D
var _shoot_wait := randf_range(1.0, 2.5)
var _path_wait := randf() * 0.5


func _ready() -> void:
	collision_layer = 4
	var col := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.4
	shape.height = 1.8
	col.shape = shape
	col.position.y = 0.9
	add_child(col)
	_model = Model.new()
	_model.setup(Color(0.4, 0.14, 0.1), Color(0.12, 0.12, 0.12))
	add_child(_model)
	_agent.path_desired_distance = 1.0
	_agent.target_desired_distance = 1.5
	add_child(_agent)


func _physics_process(delta: float) -> void:
	_path_wait -= delta
	if _path_wait <= 0.0:
		_path_wait = 0.5
		_agent.target_position = slot
	var move := Vector3.ZERO
	if not _agent.is_navigation_finished():
		move = _agent.get_next_path_position() - global_position
		move.y = 0.0
		move = move.normalized() * SPEED
	velocity.x = move.x
	velocity.z = move.z
	velocity.y -= 9.8 * delta
	move_and_slide()
	_model.animate(move.length(), delta)

	var to_player: Vector3 = game.player.global_position - global_position
	var face := to_player if to_player.length() < 35.0 else move
	if Vector2(face.x, face.z).length() > 0.1:
		rotation.y = atan2(-face.x, -face.z)
	_shoot_wait -= delta
	if _shoot_wait <= 0.0:
		_shoot_wait = randf_range(1.2, 2.4)
		_try_shoot(to_player.length())


func _try_shoot(distance: float) -> void:
	if distance > 40.0:
		return
	var from := global_position + Vector3.UP * 1.4
	var to: Vector3 = game.player.global_position + Vector3.UP * 1.1
	var query := PhysicsRayQueryParameters3D.create(from, to, 1 | 2, [get_rid()])
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty() or hit.collider != game.player:
		return
	game.sfx.play_at("shot", from)
	if randf() < 0.5:
		game.player.damage(6.0)


func damage(amount: float) -> void:
	if hp <= 0.0:
		return
	hp -= amount
	if hp <= 0.0:
		game.explode(global_position + Vector3.UP)
		queue_free()
