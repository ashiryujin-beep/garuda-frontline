# Pesawat parkir dengan material PBR prosedural (albedo panel, roughness, normal).
extends StaticBody3D


func _ready() -> void:
	var skin := _skin()
	var fuselage := CapsuleMesh.new()
	fuselage.radius = 1.1
	fuselage.height = 11.0
	_add(fuselage, Vector3(0, 2.2, 0), Vector3(PI / 2, 0, 0), skin)
	_add(_box(Vector3(13, 0.18, 2.2)), Vector3(0, 2.1, 0.3), Vector3.ZERO, skin)
	_add(_box(Vector3(4.6, 0.12, 1.1)), Vector3(0, 2.5, 4.9), Vector3.ZERO, skin)
	_add(_box(Vector3(0.14, 2.2, 1.4)), Vector3(0, 3.5, 4.8), Vector3.ZERO, skin)
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.1, 0.2, 0.3, 0.6)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.metallic = 0.6
	glass.roughness = 0.05
	var canopy := SphereMesh.new()
	canopy.radius = 0.75
	canopy.height = 1.5
	_add(canopy, Vector3(0, 3.1, -2.4), Vector3.ZERO, glass)
	for x in [-1.4, 1.4]:
		_add(_box(Vector3(0.2, 1.4, 0.4)), Vector3(x, 0.7, -0.5), Vector3.ZERO, skin)
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.4, 2.4, 11)
	col.shape = shape
	col.position.y = 2.2
	add_child(col)


func _skin() -> StandardMaterial3D:
	var albedo := Image.create_empty(256, 256, false, Image.FORMAT_RGB8)
	var grime := FastNoiseLite.new()
	grime.frequency = 0.02
	for y in 256:
		for x in 256:
			var c := Color(0.5, 0.55, 0.58).darkened(maxf(grime.get_noise_2d(x, y), 0.0) * 0.4)
			if x % 64 < 2 or y % 48 < 2:
				c = c.darkened(0.45)
			albedo.set_pixel(x, y, c)
	albedo.generate_mipmaps()
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = ImageTexture.create_from_image(albedo)
	mat.metallic = 0.85
	mat.roughness = 0.5
	var rough := NoiseTexture2D.new()
	rough.width = 256
	rough.height = 256
	rough.seamless = true
	mat.roughness_texture = rough
	var normal: NoiseTexture2D = rough.duplicate()
	normal.as_normal_map = true
	normal.bump_strength = 1.5
	mat.normal_enabled = true
	mat.normal_texture = normal
	mat.normal_scale = 0.3
	mat.uv1_triplanar = true
	mat.uv1_scale = Vector3(0.35, 0.35, 0.35)
	return mat


func _box(size: Vector3) -> BoxMesh:
	var box := BoxMesh.new()
	box.size = size
	return box


func _add(mesh: Mesh, at: Vector3, rot: Vector3, mat: Material) -> void:
	var view := MeshInstance3D.new()
	view.mesh = mesh
	view.position = at
	view.rotation = rot
	view.material_override = mat
	add_child(view)
