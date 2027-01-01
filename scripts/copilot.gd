# Co-pilot: mengikuti pemain dan menembak musuh terdekat.
extends Node3D

const Model := preload("res://scripts/character_model.gd")

var game
var _model: Node3D
var _wait := 1.0


func _ready() -> void:
	_model = Model.new()
	_model.setup(Color(0.16, 0.24, 0.38), Color(0.85, 0.5, 0.15))
	add_child(_model)


func _physics_process(delta: float) -> void:
	var goal: Vector3 = game.player.global_transform * Vector3(-2.0, 0, 1.5)
	var offset := goal - global_position
	var speed := 0.0
	if offset.length() > 30.0:
		global_position = goal
	elif offset.length() > 0.5:
		var step := offset.limit_length(7.5 * delta)
		global_position += step
		speed = step.length() / delta
		rotation.y = atan2(-offset.x, -offset.z)
	_model.animate(speed, delta)
	_wait -= delta
	if _wait <= 0.0:
		_wait = 0.9
		_cover_fire()


func _cover_fire() -> void:
	var space := get_world_3d().direct_space_state
	var from := global_position + Vector3.UP * 1.4
	for enemy in game.squad.members:
		if not is_instance_valid(enemy) or from.distance_to(enemy.global_position) > 30.0:
			continue
		var query := PhysicsRayQueryParameters3D.create(from, enemy.global_position + Vector3.UP, 1 | 4)
		var hit := space.intersect_ray(query)
		if not hit.is_empty() and hit.collider == enemy:
			game.sfx.play_at("shot", from)
			enemy.damage(12.0)
			return
