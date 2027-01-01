# Satu sumber ketinggian untuk semua sistem: chunk, Terrain3D, navigasi, spawn.
extends RefCounted

const CITY_RADIUS := 130.0
const GROUND := 3.0

var hills := FastNoiseLite.new()
var mountains := FastNoiseLite.new()


func _init(world_seed: int = 1945) -> void:
	hills.seed = world_seed
	hills.frequency = 0.004
	mountains.seed = world_seed + 7
	mountains.frequency = 0.0011
	mountains.fractal_type = FastNoiseLite.FRACTAL_RIDGED


func height(x: float, z: float) -> float:
	var h := 6.0 + hills.get_noise_2d(x, z) * 16.0
	var far := smoothstep(300.0, 900.0, Vector2(x, z).length())
	h += maxf(mountains.get_noise_2d(x, z), 0.0) * 150.0 * far
	var flat := 1.0 - smoothstep(CITY_RADIUS, CITY_RADIUS + 120.0, Vector2(x, z).length())
	return lerpf(h, GROUND, flat)


func color(h: float) -> Color:
	if h < 1.0:
		return Color(0.62, 0.55, 0.38)
	if h < 30.0:
		return Color(0.18, 0.34, 0.12)
	if h < 75.0:
		return Color(0.33, 0.28, 0.22)
	return Color(0.85, 0.87, 0.9)
