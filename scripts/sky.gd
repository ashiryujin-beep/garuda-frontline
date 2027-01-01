# Siklus siang-malam, awan, kabut, dan hujan.
extends Node3D

const DAY_SECONDS := 480.0

var focus: Node3D
var fx
var sfx
var time := 0.27 # 0.25 = matahari terbit, 0.75 = terbenam
var _sun := DirectionalLight3D.new()
var _env := Environment.new()
var _sky := ProceduralSkyMaterial.new()
var _rain: CPUParticles3D
var _weather := 0.0
var _target := 0.0
var _next := 45.0


func _ready() -> void:
	_sun.shadow_enabled = true
	_sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	_sun.directional_shadow_max_distance = 80.0
	add_child(_sun)
	var clouds := NoiseTexture2D.new()
	clouds.width = 512
	clouds.height = 256
	clouds.seamless = true
	var ramp := Gradient.new()
	ramp.set_color(0, Color.BLACK)
	ramp.set_offset(0, 0.45)
	ramp.set_color(1, Color(0.6, 0.6, 0.6))
	clouds.color_ramp = ramp
	_sky.sky_cover = clouds
	var sky := Sky.new()
	sky.sky_material = _sky
	sky.radiance_size = Sky.RADIANCE_SIZE_64
	_env.background_mode = Environment.BG_SKY
	_env.sky = sky
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	_env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	_env.fog_enabled = true
	_env.glow_enabled = true
	var world_env := WorldEnvironment.new()
	world_env.environment = _env
	add_child(world_env)


func _process(delta: float) -> void:
	time = fmod(time + delta / DAY_SECONDS, 1.0)
	_next -= delta
	if _next <= 0.0:
		_next = randf_range(40.0, 90.0)
		_target = 1.0 if _target < 0.5 else 0.0
	_weather = move_toward(_weather, _target, delta * 0.1)

	var elevation := sin((time - 0.25) * TAU)
	_sun.rotation = Vector3(-(time - 0.25) * TAU, deg_to_rad(35.0), 0)
	var day := smoothstep(-0.08, 0.25, elevation)
	var dusk := 1.0 - smoothstep(0.0, 0.4, absf(elevation))
	_sun.light_energy = day * (1.3 - _weather * 0.8)
	_sun.light_color = Color(1.0, 0.96, 0.9).lerp(Color(1.0, 0.5, 0.25), dusk)
	var top := Color(0.01, 0.015, 0.05).lerp(Color(0.2, 0.42, 0.75), day)
	var horizon := Color(0.03, 0.04, 0.09).lerp(Color(0.65, 0.75, 0.85), day)
	horizon = horizon.lerp(Color(0.98, 0.5, 0.25), dusk * 0.8)
	var grey := Color(0.3, 0.32, 0.35) * maxf(day, 0.15)
	_sky.sky_top_color = top.lerp(grey, _weather * 0.8)
	_sky.sky_horizon_color = horizon.lerp(grey, _weather * 0.6)
	_sky.ground_horizon_color = _sky.sky_horizon_color
	_env.fog_light_color = _sky.sky_horizon_color
	_env.fog_density = 0.0012 + _weather * 0.007

	sfx.set_rain(_weather)
	if _rain == null:
		_rain = fx.particles(Color(0.7, 0.8, 0.95, 0.45), 0.05, 500)
		(_rain.mesh as QuadMesh).size = Vector2(0.03, 0.6)
		_rain.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		_rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		_rain.emission_box_extents = Vector3(18, 1, 18)
		_rain.direction = Vector3.DOWN
		_rain.spread = 2.0
		_rain.initial_velocity_min = 18.0
		_rain.initial_velocity_max = 22.0
		_rain.lifetime = 0.8
		_rain.local_coords = false
		add_child(_rain)
	_rain.emitting = _weather > 0.3
	if focus:
		_rain.global_position = focus.global_position + Vector3.UP * 14.0
