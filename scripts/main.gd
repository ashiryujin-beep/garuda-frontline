# Perakit semua sistem.
extends Node3D

const TerrainMath := preload("res://scripts/terrain_math.gd")
const World := preload("res://scripts/world.gd")
const Terrain3DBackend := preload("res://scripts/terrain3d_backend.gd")
const Destructible := preload("res://scripts/destructible.gd")
const Debris := preload("res://scripts/debris.gd")
const Player := preload("res://scripts/player.gd")
const Squad := preload("res://scripts/squad.gd")
const Copilot := preload("res://scripts/copilot.gd")
const Navigation := preload("res://scripts/navigation.gd")
const Aircraft := preload("res://scripts/aircraft.gd")
const SkyCycle := preload("res://scripts/sky.gd")
const Fx := preload("res://scripts/fx.gd")
const Sfx := preload("res://scripts/sfx.gd")
const Hud := preload("res://scripts/hud.gd")

var math := TerrainMath.new()
var player
var squad
var sfx
var fx
var wall


func _ready() -> void:
	for plugin in ["Terrain3D", "VoxelTerrain", "EffekseerEmitter3D"]:
		var found := ClassDB.class_exists(plugin)
		print("Plugin %s: %s" % [plugin, "aktif" if found else "tidak ada (fallback)"])
	sfx = Sfx.new()
	add_child(sfx)
	fx = Fx.new()
	add_child(fx)

	player = Player.new()
	player.game = self
	player.position = Vector3(0, math.GROUND + 2.0, 10)
	add_child(player)

	var world := World.new()
	world.skip_rect = Terrain3DBackend.create(self, math, player.camera)
	add_child(world)
	world.setup(math, player)

	var nav := Navigation.new()
	nav.math = math
	nav.buildings = world.buildings
	nav.focus = player
	add_child(nav)

	wall = Destructible.new()
	wall.position = Vector3(20, math.GROUND, -28)
	add_child(wall)
	wall.setup(player.camera)

	var plane := Aircraft.new()
	plane.position = Vector3(-16, math.GROUND, -8)
	plane.rotation.y = 0.5
	add_child(plane)
	fx.spawn("smoke", plane.position + Vector3(0, 2.5, 5))

	var sky := SkyCycle.new()
	sky.focus = player
	sky.fx = fx
	sky.sfx = sfx
	add_child(sky)

	squad = Squad.new()
	squad.game = self
	add_child(squad)

	var copilot := Copilot.new()
	copilot.game = self
	copilot.position = player.position + Vector3(-2, 0, 1)
	add_child(copilot)

	var hud := Hud.new()
	hud.game = self
	add_child(hud)


func apply_hit(hit: Dictionary, direction: Vector3, amount: float) -> void:
	var target = hit.collider
	if target != null and target.has_method("damage"):
		target.damage(amount)
	elif target != null and target.has_method("knock"):
		target.knock(direction * 300.0)
	wall.hit(hit.position, 1.5)
	fx.spawn("impact", hit.position)


func explode(at: Vector3) -> void:
	fx.spawn("explosion", at)
	sfx.play_at("explosion", at)
	for i in 5:
		var piece := Debris.new()
		piece.setup(Vector3(0.25, 0.25, 0.25), Color(0.2, 0.05, 0.03), 2.0)
		piece.lifetime = 4.0
		piece.collision_layer = 8
		piece.collision_mask = 1
		piece.position = at
		add_child(piece)
		piece.knock(Vector3(randf_range(-6, 6), randf_range(4, 10), randf_range(-6, 6)))
