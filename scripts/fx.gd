# Efek partikel: Effekseer bila plugin dan berkas efek ada, CPUParticles bila tidak.
extends Node3D


func spawn(kind: String, at: Vector3) -> void:
	var path := "res://effects/%s.efkefc" % kind
	if ClassDB.class_exists("EffekseerEmitter3D") and ResourceLoader.exists(path):
		var emitter: Node3D = ClassDB.instantiate("EffekseerEmitter3D")
		emitter.set("effect", load(path))
		emitter.position = at
		add_child(emitter)
		emitter.call("play")
		get_tree().create_timer(4.0).timeout.connect(emitter.queue_free)
		return
	var boom := kind != "smoke" # "explosion" dan "impact" sekali semburan
	var p := particles(Color(1.0, 0.45, 0.1) if boom else Color(0.25, 0.25, 0.25, 0.5),
			0.35 if boom else 0.6, 40 if boom else 16)
	p.position = at
	if kind == "impact":
		p.amount = 8
		p.scale_amount_min = 0.3
		p.scale_amount_max = 0.5
	p.one_shot = boom
	p.explosiveness = 0.95 if boom else 0.0
	p.lifetime = 0.9 if boom else 3.0
	p.spread = 180.0 if boom else 15.0
	p.initial_velocity_min = 4.0 if boom else 1.0
	p.initial_velocity_max = 12.0 if boom else 2.0
	p.gravity = Vector3(0, -6 if boom else 0.6, 0)
	add_child(p)
	if boom:
		get_tree().create_timer(2.0).timeout.connect(p.queue_free)


func particles(tint: Color, size: float, amount: int) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(size, size)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	quad.material = mat
	p.mesh = quad
	p.amount = amount
	p.direction = Vector3.UP
	return p
