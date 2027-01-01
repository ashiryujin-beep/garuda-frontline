# Karakter placeholder dengan animasi jalan. Ganti dengan model rig (GLB) nanti.
extends Node3D

var _arms: Array[Node3D] = []
var _legs: Array[Node3D] = []
var _phase := 0.0


func setup(suit: Color, helmet: Color) -> void:
	_part(self, Vector3(0.55, 0.65, 0.32), Vector3(0, 1.18, 0), suit)
	_part(self, Vector3(0.36, 0.36, 0.36), Vector3(0, 1.7, 0), helmet)
	_part(self, Vector3(0.3, 0.1, 0.05), Vector3(0, 1.71, -0.19), Color(0.05, 0.08, 0.12))
	for side in [-1.0, 1.0]:
		_arms.append(_limb(Vector3(side * 0.37, 1.45, 0), Vector3(0.16, 0.65, 0.18), suit))
		_legs.append(_limb(Vector3(side * 0.15, 0.85, 0), Vector3(0.22, 0.85, 0.24), suit.darkened(0.3)))


func animate(speed: float, delta: float) -> void:
	_phase += delta * speed * 2.0
	var swing := sin(_phase) * clampf(speed / 6.0, 0.0, 0.9)
	for i in 2:
		var s := swing if i == 0 else -swing
		_legs[i].rotation.x = s
		_arms[i].rotation.x = -s


func _limb(pivot_at: Vector3, size: Vector3, tint: Color) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = pivot_at
	add_child(pivot)
	_part(pivot, size, Vector3(0, -size.y * 0.5, 0), tint)
	return pivot


func _part(parent: Node3D, size: Vector3, at: Vector3, tint: Color) -> void:
	var view := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	view.mesh = box
	view.position = at
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.roughness = 0.7
	view.material_override = mat
	parent.add_child(view)
