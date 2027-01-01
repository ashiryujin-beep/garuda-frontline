# Mengisi area pusat 1 x 1 km dengan Terrain3D bila plugin terpasang.
extends RefCounted

const SIZE := 512      # sampel per sisi
const SPACING := 2.0   # meter per sampel


static func create(parent: Node3D, math, camera: Camera3D) -> Rect2:
	if not ClassDB.class_exists("Terrain3D"):
		return Rect2()
	var terrain = ClassDB.instantiate("Terrain3D")
	terrain.set("region_size", 256)
	terrain.set("vertex_spacing", SPACING)
	terrain.set("collision_radius", 128)
	var assets = ClassDB.instantiate("Terrain3DAssets")
	var tex = ClassDB.instantiate("Terrain3DTextureAsset")
	tex.set("name", "Ground")
	tex.set("albedo_texture", _texture(Color(0.2, 0.33, 0.13, 0.5), Color(0.33, 0.43, 0.18, 0.5)))
	tex.set("normal_texture", _texture(Color(0.5, 0.5, 1.0, 0.9), Color(0.5, 0.5, 1.0, 0.9)))
	tex.set("uv_scale", 0.1)
	var setter := "set_texture_asset" if assets.has_method("set_texture_asset") else "set_texture"
	assets.call(setter, 0, tex)
	terrain.set("assets", assets)
	parent.add_child(terrain)
	terrain.call("set_camera", camera)

	var half := SIZE * SPACING * 0.5
	var img := Image.create_empty(SIZE, SIZE, false, Image.FORMAT_RF)
	for z in SIZE:
		for x in SIZE:
			var h: float = math.height(x * SPACING - half, z * SPACING - half)
			img.set_pixel(x, z, Color(h, 0, 0))
	var images: Array[Image] = [img, null, null]
	terrain.get("data").call("import_images", images, Vector3(-half, 0, -half), 0.0, 1.0)
	return Rect2(-half, -half, half * 2.0, half * 2.0)


static func _texture(a: Color, b: Color) -> ImageTexture:
	var noise := FastNoiseLite.new()
	noise.frequency = 0.05
	var img := Image.create_empty(256, 256, false, Image.FORMAT_RGBA8)
	for y in 256:
		for x in 256:
			img.set_pixel(x, y, a.lerp(b, clampf(noise.get_noise_2d(x, y) + 0.5, 0.0, 1.0)))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)
