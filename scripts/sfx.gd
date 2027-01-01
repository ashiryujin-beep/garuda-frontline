# Suara disintesis saat start, jadi tidak perlu berkas audio. Ganti dengan rekaman asli nanti.
extends Node3D

const RATE := 22050
var _streams := {}
var _rain: AudioStreamPlayer


func _ready() -> void:
	_streams["shot"] = _noise(0.18, 18.0, 0.5, false)
	_streams["explosion"] = _noise(1.2, 3.5, 0.06, false)
	var wind := AudioStreamPlayer.new()
	wind.stream = _noise(2.0, 0.0, 0.02, true)
	wind.volume_db = -14.0
	add_child(wind)
	wind.play()
	_rain = AudioStreamPlayer.new()
	_rain.stream = _noise(2.0, 0.0, 0.7, true)
	_rain.volume_db = -80.0
	add_child(_rain)
	_rain.play()


func set_rain(amount: float) -> void:
	_rain.volume_db = linear_to_db(maxf(amount * 0.2, 0.0001))


func play_at(sound: String, at: Vector3) -> void:
	var p := AudioStreamPlayer3D.new()
	p.stream = _streams[sound]
	p.unit_size = 12.0
	p.pitch_scale = randf_range(0.92, 1.08)
	p.position = at
	p.finished.connect(p.queue_free)
	add_child(p)
	p.play()


func _noise(seconds: float, decay: float, smooth: float, loop: bool) -> AudioStreamWAV:
	var n := int(seconds * RATE)
	var data := PackedByteArray()
	data.resize(n * 2)
	var last := 0.0
	var gain := 0.8 / sqrt(smooth / (2.0 - smooth))
	for i in n:
		last = lerpf(last, randf_range(-1.0, 1.0), smooth)
		var v := clampf(last * gain * 0.6 * exp(-decay * i / float(RATE)), -1.0, 1.0)
		data.encode_s16(i * 2, int(v * 32000.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.data = data
	if loop:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_end = n
	return wav
