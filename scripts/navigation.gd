# Navmesh Recast di sekitar pemain, dipanggang ulang di latar belakang saat berpindah.
extends NavigationRegion3D

const HALF := 96.0
const STEP := 4.0

var math
var buildings: Array[AABB] = []
var focus: Node3D
var _center := Vector3(INF, 0, INF)
var _baking := false


func _process(_delta: float) -> void:
	if focus == null or _baking:
		return
	var p := focus.global_position
	if Vector2(p.x - _center.x, p.z - _center.z).length() < 40.0:
		return
	_center = Vector3(snappedf(p.x, STEP), 0, snappedf(p.z, STEP))
	_bake()


func _bake() -> void:
	_baking = true
	var mesh := NavigationMesh.new()
	mesh.cell_size = 0.5
	mesh.cell_height = 0.25
	mesh.agent_radius = 0.5
	mesh.agent_height = 2.0
	mesh.agent_max_climb = 0.5
	var faces := PackedVector3Array()
	var n := int(HALF * 2.0 / STEP)
	for z in n:
		for x in n:
			var a := _point(x, z)
			var b := _point(x + 1, z)
			var c := _point(x, z + 1)
			var d := _point(x + 1, z + 1)
			faces.append_array(PackedVector3Array([a, b, c, b, d, c]))
	var source := NavigationMeshSourceGeometryData3D.new()
	source.add_faces(faces, Transform3D.IDENTITY)
	var blocks := buildings.duplicate()
	blocks.append(AABB(Vector3(4, 0, -30), Vector3(32, 10, 4))) # benteng
	for box in blocks:
		var e: Vector3 = box.end
		var s: Vector3 = box.position
		var outline := PackedVector3Array([Vector3(s.x, 0, s.z), Vector3(e.x, 0, s.z),
				Vector3(e.x, 0, e.z), Vector3(s.x, 0, e.z)])
		source.add_projected_obstruction(outline, s.y - 1.0, box.size.y + 1.0, true)
	NavigationServer3D.bake_from_source_geometry_data_async(mesh, source, _done.bind(mesh))


func _point(x: int, z: int) -> Vector3:
	var wx := _center.x - HALF + x * STEP
	var wz := _center.z - HALF + z * STEP
	var h: float = math.height(wx, wz)
	return Vector3(wx, h, wz)


func _done(mesh: NavigationMesh) -> void:
	set_deferred("navigation_mesh", mesh)
	set_deferred("_baking", false)
