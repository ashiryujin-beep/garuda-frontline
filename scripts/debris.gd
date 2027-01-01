# Benda fisika (Jolt) dengan drag udara kuadratik.
extends RigidBody3D

const AIR_DENSITY := 1.225
var drag_coefficient := 1.05
var area := 1.0
var lifetime := 0.0


func setup(size: Vector3, tint: Color, p_mass: float) -> void:
	mass = p_mass
	area = size.x * size.y
	var view := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	view.mesh = box
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	view.material_override = mat
	add_child(view)
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	col.shape = shape
	add_child(col)


func knock(impulse: Vector3) -> void:
	freeze = false
	apply_central_impulse(impulse)


func _physics_process(delta: float) -> void:
	if freeze:
		return
	var v := linear_velocity
	apply_central_force(-0.5 * AIR_DENSITY * drag_coefficient * area * v.length() * v)
	if lifetime > 0.0:
		lifetime -= delta
		if lifetime <= 0.0:
			queue_free()
