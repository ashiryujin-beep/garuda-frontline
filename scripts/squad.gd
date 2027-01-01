# Komandan regu: memilih formasi (baji, garis, kepung) dan titik tiap anggota.
extends Node3D

const Enemy := preload("res://scripts/enemy.gd")

var game
var wave := 0
var members: Array = []
var _wait := 4.0
var _tick := 0.0


func _physics_process(delta: float) -> void:
	members = members.filter(func(m): return is_instance_valid(m))
	if members.is_empty():
		_wait -= delta
		if _wait <= 0.0:
			_spawn()
		return
	_tick -= delta
	if _tick <= 0.0:
		_tick = 0.5
		_update_formation()


func _spawn() -> void:
	wave += 1
	_wait = 6.0
	var angle := randf() * TAU
	var base: Vector3 = game.player.global_position + Vector3(cos(angle), 0, sin(angle)) * 55.0
	for i in mini(3 + wave, 10):
		var enemy := Enemy.new()
		enemy.game = game
		var p := base + Vector3(i % 4 * 2.0, 0, i / 4 * 2.0)
		p.y = game.math.height(p.x, p.z) + 1.0
		enemy.position = p
		enemy.slot = p
		add_child(enemy)
		members.append(enemy)


func _update_formation() -> void:
	var target: Vector3 = game.player.global_position
	var center := Vector3.ZERO
	for m in members:
		center += m.global_position
	center /= members.size()
	var forward := target - center
	forward.y = 0.0
	var distance := forward.length()
	forward = forward.normalized()
	var right := forward.cross(Vector3.UP)
	var map := get_world_3d().navigation_map
	if NavigationServer3D.map_get_iteration_id(map) == 0:
		return
	for i in members.size():
		var side := 1.0 if i % 2 == 0 else -1.0
		var rank := float((i + 1) / 2)
		var point: Vector3
		if distance > 45.0: # baji saat mendekat
			point = center + forward * 12.0 + right * side * rank * 3.0 - forward * rank * 2.5
		elif members.size() >= 4: # kepung
			var a := TAU * i / members.size()
			point = target + Vector3(cos(a), 0, sin(a)) * 16.0
		else: # garis tembak
			point = target - forward * 18.0 + right * side * rank * 4.0
		members[i].slot = NavigationServer3D.map_get_closest_point(map, point)
