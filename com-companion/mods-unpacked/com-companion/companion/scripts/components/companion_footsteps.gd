extends RefCounted

var _dummy 
var _distance := 0.0
var _last_ms := 0

func setup(companion: CharacterBody3D) -> void:
	_dummy = companion
	
func teardown() -> void:
	_dummy = null

func update(moved: Vector3, sitting: bool) -> void:
	if _dummy.stride_steps and _dummy.is_on_floor() and not sitting:
		_distance += Vector2(moved.x, moved.z).length()
	if _distance >= (_dummy.stride_run if _dummy._vel_len > 3.5 else _dummy.stride_walk):
		_distance = 0.0
		take_step()

func take_step() -> void:
	if not is_instance_valid(_dummy):
		return
		
	var speed = Vector2(_dummy.velocity.x, _dummy.velocity.z).length()
	if speed < _dummy.min_step_speed:
		return

	var now = Time.get_ticks_msec()
	if now - _last_ms < 100:
		return
	_last_ms = now

	var sounds: Array = []
	match game.active_stage.weather:
		1:
			sounds.append(game.loadres("step_boot"))
			if not (is_instance_valid(_dummy.target) and _dummy.target._beneath_ceiling):
				sounds.append(game.loadres("step_rain"))
		2, 4:
			sounds.append(game.loadres("step_snowy"))
	sounds.append(game.loadres("step_regular"))

	var pitch = randf_range(0.9, 1.1) + _dummy.step_pitch_offset
	if _dummy._vel_len > 3.5:
		pitch += 0.2
	pitch = clampf(pitch, 0.4, 2.0)

	for stream in sounds:
		if stream == null:
			continue
		var vol_adjust: float = stream.bpm if stream.bpm else 0.0
		audio.play_snd_spatial(stream, _dummy.global_position, 16.0, pitch,
				clampf(randf_range(2.4, 2.8) - vol_adjust, 0.0, 5.0))
