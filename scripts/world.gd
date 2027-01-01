# Dunia prosedural: chunk dibuat di thread, tanpa loading screen. Kota dan hutan.
extends Node3D

const CHUNK := 64.0
const RES := 32
const RADIUS := 5

var math
var focus: Node3D
var skip_rect := Rect2() # area yang digambar Terrain3D
var buildings: Array[AABB] = []

var _chunks := {}
var _pending := {}
var _tasks: Array[int] = []
var _material := StandardMaterial3D.new()
var _tree_mesh: Mesh
var _ocean: MeshInstance3D


func setup(p_math, p_focus: Node3D) -> void:
	math = p_math
	focus = p_focus
	_material.vertex_color_use_as_albedo = true
	_material.roughness = 0.95
	_tree_mesh = _make_tree()
	_make_city()
	_make_ocean()
	# Petak di bawah pemain dibuat langsung supaya ia tidak jatuh saat mulai.
	for x in range(-1, 2):
		for z in range(-1, 2):
			var key := Vector2i(x, z)
			_pending[key] = true
			_build_chunk(key)


func _exit_tree() -> void:
	for id in _tasks:
		WorkerThreadPool.wait_for_task_completion(id)


func _process(_delta: float) -> void:
	if focus == null:
		return
	var cx := floori(focus.global_position.x / CHUNK)
	var cz := floori(focus.global_position.z / CHUNK)
	_ocean.global_position = Vector3(focus.global_position.x, 0.0, focus.global_position.z)

	for i in range(_tasks.size() - 1, -1, -1):
		if WorkerThreadPool.is_task_completed(_tasks[i]):
			WorkerThreadPool.wait_for_task_completion(_tasks[i])
			_tasks.remove_at(i)

	# Maksimal 2 tugas bersamaan, yang terdekat dulu.
	for r in range(RADIUS + 1):
		for x in range(cx - r, cx + r + 1):
			for z in range(cz - r, cz + r + 1):
				var key := Vector2i(x, z)
				if _tasks.size() >= 2:
					break
				if _chunks.has(key) or _pending.has(key):
					continue
				_pending[key] = true
				_tasks.append(WorkerThreadPool.add_task(_build_chunk.bind(key)))

	for key in _chunks.keys():
		if absi(key.x - cx) > RADIUS + 1 or absi(key.y - cz) > RADIUS + 1:
			_chunks[key].queue_free()
			_chunks.erase(key)


func _covered(key: Vector2i) -> bool:
	var rect := Rect2(Vector2(key) * CHUNK, Vector2(CHUNK, CHUNK))
	return skip_rect.has_area() and skip_rect.encloses(rect)


func _build_chunk(key: Vector2i) -> void:
	var origin := Vector3(key.x * CHUNK, 0.0, key.y * CHUNK)
	var step := CHUNK / RES
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for z in range(RES + 1):
		for x in range(RES + 1):
			var h: float = math.height(origin.x + x * step, origin.z + z * step)
			st.set_color(math.color(h))
			st.add_vertex(Vector3(x * step, h, z * step))
	for z in range(RES):
		for x in range(RES):
			var a := z * (RES + 1) + x
			var c := a + RES + 1
			for i in [a, a + 1, c, a + 1, c + 1, c]:
				st.add_index(i)
	st.generate_normals()
	var mesh := st.commit()

	var trees: Array[Transform3D] = []
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(key)
	for i in range(40):
		var p := Vector3(rng.randf() * CHUNK, 0.0, rng.randf() * CHUNK)
		var wx := origin.x + p.x
		var wz := origin.z + p.z
		p.y = math.height(wx, wz)
		if p.y > 2.0 and p.y < 35.0 and Vector2(wx, wz).length() > 180.0:
			var s := rng.randf_range(0.8, 1.6)
			trees.append(Transform3D(Basis().scaled(Vector3(s, s, s)), p))
	_add_chunk.call_deferred(key, origin, mesh, mesh.get_faces(), trees)


func _add_chunk(key: Vector2i, origin: Vector3, mesh: ArrayMesh,
		faces: PackedVector3Array, trees: Array[Transform3D]) -> void:
	_pending.erase(key)
	var body := StaticBody3D.new()
	body.position = origin
	# Di area Terrain3D petak ini hanya membawa pepohonan.
	if not _covered(key):
		_add_ground(body, mesh, faces)
	if not trees.is_empty():
		_add_forest(body, trees)
	add_child(body)
	body.reset_physics_interpolation()
	_chunks[key] = body


func _add_ground(body: StaticBody3D, mesh: ArrayMesh, faces: PackedVector3Array) -> void:
	var view := MeshInstance3D.new()
	view.mesh = mesh
	view.material_override = _material
	body.add_child(view)
	var shape := ConcavePolygonShape3D.new()
	shape.set_faces(faces)
	var col := CollisionShape3D.new()
	col.shape = shape
	body.add_child(col)


func _add_forest(body: StaticBody3D, trees: Array[Transform3D]) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = _tree_mesh
	mm.instance_count = trees.size()
	for i in trees.size():
		mm.set_instance_transform(i, trees[i])
	var forest := MultiMeshInstance3D.new()
	forest.multimesh = mm
	forest.visibility_range_end = 280.0
	body.add_child(forest)


func _make_tree() -> Mesh:
	var cone := CylinderMesh.new()
	cone.top_radius = 0.0
	cone.bottom_radius = 1.8
	cone.height = 5.0
	cone.radial_segments = 6
	cone.rings = 1
	var st := SurfaceTool.new()
	st.append_from(cone, 0, Transform3D(Basis(), Vector3(0, 3.0, 0)))
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.09, 0.24, 0.11)
	st.set_material(mat)
	return st.commit()


func _make_city() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 17
	var mats: Array[StandardMaterial3D] = []
	for c in [Color(0.55, 0.52, 0.48), Color(0.4, 0.43, 0.48), Color(0.5, 0.33, 0.25)]:
		var m := StandardMaterial3D.new()
		m.albedo_color = c
		m.roughness = 0.8
		mats.append(m)
	for gx in range(-3, 4):
		for gz in range(-3, 4):
			# Sisakan alun-alun: pemain, pesawat, dan zona hancur.
			if absi(gx) <= 1 and absi(gz) <= 1:
				continue
			var size := Vector3(rng.randf_range(10, 18), rng.randf_range(8, 30), rng.randf_range(10, 18))
			var pos := Vector3(gx * 30.0, math.GROUND + size.y * 0.5, gz * 30.0)
			buildings.append(AABB(pos - size * 0.5, size))
			var body := StaticBody3D.new()
			body.position = pos
			var view := MeshInstance3D.new()
			var box := BoxMesh.new()
			box.size = size
			view.mesh = box
			view.material_override = mats[rng.randi() % mats.size()]
			body.add_child(view)
			var col := CollisionShape3D.new()
			var shape := BoxShape3D.new()
			shape.size = size
			col.shape = shape
			body.add_child(col)
			add_child(body)


func _make_ocean() -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2(2400, 2400)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.03, 0.17, 0.26)
	mat.roughness = 0.08
	mat.metallic = 0.4
	_ocean = MeshInstance3D.new()
	_ocean.mesh = plane
	_ocean.material_override = mat
	_ocean.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(_ocean)
