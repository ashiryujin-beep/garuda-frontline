# HUD dan kontrol sentuh: kiri = gerak, kanan = arahkan kamera, tombol di kanan bawah.
extends CanvasLayer

const STICK_RADIUS := 90.0

var game
var _info := Label.new()
var _fire := Button.new()
var _jump := Button.new()
var _reload := Button.new()
var _move_finger := -1
var _look_finger := -1
var _fire_finger := -1
var _stick_origin := Vector2.ZERO


func _ready() -> void:
	_info.position = Vector2(24, 16)
	_info.add_theme_font_size_override("font_size", 24)
	add_child(_info)
	var cross := Label.new()
	cross.text = "+"
	cross.add_theme_font_size_override("font_size", 32)
	cross.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	add_child(cross)
	_button(_fire, "TEMBAK", Vector2(-200, -230), Vector2(160, 160))
	_button(_jump, "LOMPAT", Vector2(-340, -130), Vector2(110, 100))
	_button(_reload, "ISI", Vector2(-180, -350), Vector2(110, 90))


func _button(b: Button, text: String, offset: Vector2, size: Vector2) -> void:
	b.text = text
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE # sentuhan ditangani di _input
	b.modulate.a = 0.65
	b.anchor_left = 1.0
	b.anchor_right = 1.0
	b.anchor_top = 1.0
	b.anchor_bottom = 1.0
	b.offset_left = offset.x
	b.offset_top = offset.y
	b.offset_right = offset.x + size.x
	b.offset_bottom = offset.y + size.y
	add_child(b)


func _process(_delta: float) -> void:
	_info.text = "HP %d   Peluru %d/30   Gelombang %d   Musuh %d   FPS %d" % [
			int(game.player.hp), game.player.ammo, game.squad.wave,
			game.squad.members.size(), Engine.get_frames_per_second()]


func _input(event: InputEvent) -> void:
	var player = game.player
	if event is InputEventScreenTouch:
		if event.pressed:
			if _fire.get_global_rect().has_point(event.position):
				_fire_finger = event.index
				player.firing = true
			elif _jump.get_global_rect().has_point(event.position):
				player.jump()
			elif _reload.get_global_rect().has_point(event.position):
				player.reload()
			elif event.position.x < get_viewport().get_visible_rect().size.x * 0.45:
				_move_finger = event.index
				_stick_origin = event.position
			else:
				_look_finger = event.index
		else:
			if event.index == _move_finger:
				_move_finger = -1
				player.move_input = Vector2.ZERO
			if event.index == _look_finger:
				_look_finger = -1
			if event.index == _fire_finger:
				_fire_finger = -1
				player.firing = false
	elif event is InputEventScreenDrag:
		if event.index == _move_finger:
			player.move_input = ((event.position - _stick_origin) / STICK_RADIUS).limit_length(1.0)
		elif event.index == _look_finger or event.index == _fire_finger:
			player.look(event.relative)
