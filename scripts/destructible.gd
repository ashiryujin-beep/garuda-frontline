# Benteng yang bisa ditembak sampai hancur. Voxel Tools bila ada, balok fisika bila tidak.
extends Node3D

const Debris := preload("res://scripts/debris.gd")
const ZONE := AABB(Vector3(-16, -1, -4), Vector3(32, 10, 8))
const MODE_ADD := 0
const MODE_REMOVE := 1
const CHANNEL_SDF := 1

var _voxel: Node3D
var _tool
var _built := false


func setup(viewer_parent: Node3D) -> void:
	if not ClassDB.class_exists("VoxelTerrain"):
		_build_blocks()
		return
	var generator = ClassDB.instantiate("VoxelGeneratorFlat")
	generator.set("channel", CHANNEL_SDF)
	generator.set("height", -100.0) # awalnya kosong
	_voxel = ClassDB.instantiate("VoxelTerrain")
	_voxel.set("generator", generator)
	_voxel.set("mesher", ClassDB.instantiate("VoxelMesherTransvoxel"))
	_voxel.set("generate_collisions", true)
	_voxel.set("max_view_distance", 96)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.6, 0.55, 0.45)
	mat.roughness = 1.0
	_voxel.set("material_override", mat)
	add_child(_voxel)
	var viewer = ClassDB.instantiate("VoxelViewer")
	viewer.set("view_distance", 96)
	viewer_parent.add_child(viewer)


func _process(_delta: float) -> void:
	if _voxel == null:
		return
	if _tool == null:
		_tool = _voxel.call("get_voxel_tool")
		_tool.set("channel", CHANNEL_SDF)
	var editable: bool = _tool.call("is_area_editable", ZONE)
	if editable and not _built:
		_tool.set("mode", MODE_ADD)
		_tool.call("do_box", Vector3i(-14, 0, -1), Vector3i(14, 6, 1))
		for x in range(-12, 13, 6):
			_tool.call("do_sphere", Vector3(x, 6, 0), 2.0)
		_built = true
	elif not editable:
		_built = false


func hit(point: Vector3, radius: float) -> void:
	var local := to_local(point)
	if _tool == null or not ZONE.grow(1.0).has_point(local):
		return
	_tool.set("mode", MODE_REMOVE)
	_tool.call("do_sphere", local, radius)


func _build_blocks() -> void:
	for x in range(-9, 10):
		for y in range(4):
			var block := Debris.new()
			block.setup(Vector3(1.4, 1.0, 1.0), Color(0.6, 0.55, 0.45), 40.0)
			block.freeze = true
			block.position = Vector3(x * 1.42, 0.5 + y * 1.01, 0)
			add_child(block)
