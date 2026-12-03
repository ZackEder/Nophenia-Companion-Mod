extends RefCounted

const Dummy = preload("res://mods-unpacked/com-companion/companion/scripts/helpers/dummy.gd")
const Constants = preload("res://mods-unpacked/com-companion/companion/constants.gd")

static func run_it() -> void:
	var _world_env: WorldEnvironment
	var _active_stage = game.active_stage
	var environment: Environment
	var dummy = Dummy.new()
	
	dummy.toggle_hostile(true)
	dummy.toggle_evil(true)
	dummy.lock_prompt(true)
	dummy.change_state_machine(Constants.STATES.APPROACH)
	dummy.change_state_machine(Constants.STATES.CREEP_LOOK, true)
	
	_active_stage.anomaly_occurring = true
	
	for _ev in _active_stage.get_children(): if _ev is WorldEnvironment:
		_world_env = _ev
		if _ev.environment:
			environment = _ev.environment
		break
	
	_active_stage.get_window().request_attention()
	_active_stage.get_viewport().minimize_disabled = true
	_world_env.environment.fog_enabled = true
	_world_env.environment.fog_light_color = Color.BLACK
	_world_env.environment.fog_depth_begin = 0.0
	_world_env.environment.fog_depth_end = 12.0

	_world_env.environment.fog_sky_affect = 0.0
	_world_env.environment.fog_density = 1.0

	_world_env.environment.background_mode = Environment.BG_SKY
	_world_env.environment.sky = preload("res://resource/sky_eyes.tres")
	_world_env.environment.adjustment_enabled = true
	_world_env.environment.adjustment_contrast = 1.2
	_world_env.environment.adjustment_brightness = 0.5
	_world_env.environment.adjustment_saturation = 0.5
	var _looper = game.tween(_active_stage.create_tween())
	_looper.set_loops(0)
	_looper.tween_property(_world_env.environment.sky.sky_material, "shader_parameter/exposure", 1.0, 6.0).set_trans(Tween.TRANS_SINE)
	_looper.tween_property(_world_env.environment.sky.sky_material, "shader_parameter/exposure", 0.2, 6.0).set_trans(Tween.TRANS_SINE)
	for _amb in game.active_stage.get_children():
		if _amb is AudioStreamPlayer3D:
			_amb.pitch_scale = randf_range(0.1, 0.4)
	if game.nia:
		game.nia.empty_face()
		audio.play_snd_spatial(preload("res://audio/amb/heartbeat.ogg"), game.nia.global_position, 12, 0.6)
	DisplayServer.window_set_title("you don't belong to there")
	_active_stage.get_window().exclude_from_capture = true
	game.active_stage._bye()
	await _active_stage.get_tree().process_frame
	
	if game.find("stage_bgm"): game.find("stage_bgm").pitch_scale = randf_range(0.1, 0.3)
