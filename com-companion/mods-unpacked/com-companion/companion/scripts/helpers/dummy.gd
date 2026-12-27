extends RefCounted

const MaterialOverride = preload("res://mods-unpacked/com-companion/companion/scripts/helpers/material_override.gd")
const Constants = preload("res://mods-unpacked/com-companion/companion/constants.gd")

var _dummy: CharacterBody3D
var _dummy_chara: Node3D
var _dummy_armature: Node3D
var _dummy_skeleton3D: Skeleton3D
var _dummy_current_body: MeshInstance3D

var _anim_tree: AnimationTree
var _playback: AnimationNodeStateMachinePlayback

func _clear_dummy_references() -> void:
	_dummy = null

func _clear_component_references() -> void:
	_dummy_chara = null
	_dummy_armature = null
	_dummy_skeleton3D = null
	_dummy_current_body = null
	_anim_tree = null
	_playback = null

func _clear_all_references() -> void:
	_clear_dummy_references()
	_clear_component_references()
	
func get_dummy() -> CharacterBody3D:
	if game.active_stage == null:
		_clear_all_references()
		print("failed t1")
		return null

	var tree = game.active_stage.get_tree()
	if tree == null or tree.current_scene == null:
		_clear_all_references()
		print("failed t2")
		return null

	var found_dummy = tree.current_scene.find_child("dummy", true, false) as CharacterBody3D
	if not is_instance_valid(found_dummy):
		_clear_all_references()
		return null

	_dummy = found_dummy
	_ref_components()
	return _dummy

func change_state_machine(enum_state: Variant, lock_state: bool = false) -> void:
	set_companion_state(enum_state, lock_state)

func set_companion_state(new_state: Variant, lock_state: bool = true) -> void:
	var dummy := get_dummy()
	if not is_instance_valid(dummy):
		return

	dummy._prev_state = dummy._state
	dummy._state = new_state
	dummy._is_state_locked = lock_state

	dummy._leash_returning = false
	dummy._wander_moving = false
	dummy._idle_gaze_active = false
	dummy._idle_gaze_timer = 0.0
	dummy._wants_sit = false

	dummy.velocity.x = 0.0
	dummy.velocity.z = 0.0
	dummy._vel_len = 0.0

	match new_state:
		Constants.STATES.SIT:
			dummy._stand_left = -1.0
			dummy._sit_time = 0.0
			_play_animation("sit")

		Constants.STATES.CREEP_LOOK:
			dummy._creep_goal = dummy.global_position
			dummy._creep_look_time = dummy.creepy_look_time.y

		Constants.STATES.CREEP_APPROACH:
			dummy._creep_goal = _get_creepy_spot(dummy)
			dummy._creep_look_time = randf_range(
				dummy.creepy_look_time.x,
				dummy.creepy_look_time.y
			)
		_:
			_play_animation("idle_walk_run")

func unlock_companion_state() -> void:
	var dummy := get_dummy()
	if not is_instance_valid(dummy):
		return

	dummy._is_state_locked = false
	dummy._idle_time = 0.0


func command(command_name: StringName, enabled: bool = true) -> void:
	var dummy := get_dummy()
	if not is_instance_valid(dummy):
		return
	if command_name in [&"sit", &"release"] and not enabled and dummy._prev_state == Constants.STATES.SIT:
		dummy._prev_state = Constants.STATES.FOLLOW
	dummy.companion_menu.apply_command(command_name, enabled)

func _play_animation(animation_name: StringName) -> void:
	if is_instance_valid(_playback):
		_playback.travel(animation_name)

func force_state(new_state: StringName, enabled: bool) -> void:
	var dummy := get_dummy()
	if not is_instance_valid(dummy):
		return
		
	dummy._prev_state = dummy._state
	dummy._state = new_state
	dummy._is_state_locked = enabled
	dummy._leash_returning = false
	dummy._wander_moving = false

func lock_prompt(enabled: bool) -> void:
	var dummy := get_dummy()
	if not is_instance_valid(dummy):
		return

	if enabled:
		dummy.set_meta(Constants.PROMPT_LOCK_META, true)
	elif dummy.has_meta(Constants.PROMPT_LOCK_META):
		dummy.remove_meta(Constants.PROMPT_LOCK_META)

func toggle_evil(enabled: bool) -> void:
	var dummy := get_dummy()
	if not is_instance_valid(dummy):
		return

	if not is_instance_valid(_dummy_current_body):
		return

	var target_color = Color.RED if enabled else Color("#000734")
	var emission_color = Color.RED if enabled else Color.BLACK
	var emission_strength = 15.0 if enabled else 0.0

	MaterialOverride._set_surface_albedo(_dummy_current_body, 1, target_color, false)
	MaterialOverride._set_current_mat_emission(_dummy_current_body, 1, emission_color, emission_strength, true)

func stand_up() -> void:
	var dummy := get_dummy()
	if not is_instance_valid(dummy):
		return
		
	if dummy._state == Constants.STATES.SIT:
		dummy._is_state_locked = false
		dummy._stand_left = 0.0
		dummy._wants_sit = false
		_play_animation("idle_walk_run")
		
		while is_instance_valid(dummy) and dummy._state == Constants.STATES.SIT:
			await dummy.get_tree().process_frame

func hostile_stare() -> void:
	var dummy := get_dummy()
	if not is_instance_valid(dummy):
		return

	toggle_hostile(true)
	toggle_evil(true)
	lock_prompt(true)
	await stand_up()

	if not is_instance_valid(dummy):
		return
	change_state_machine(Constants.STATES.CREEP_LOOK, true)
	
func toggle_hostile(enabled: bool) -> void:
	var dummy := get_dummy()
	if not is_instance_valid(dummy):
		return
	dummy.set_meta(Constants.HOSTILE_BEHAVIOR_META, enabled)
	
func get_creepy_spot() -> Vector3:
	var dummy := get_dummy()
	if not is_instance_valid(dummy):
		return Vector3.ZERO
	return _get_creepy_spot(dummy)

func _get_creepy_spot(dummy: CharacterBody3D) -> Vector3:
	var camera := dummy.get_viewport().get_camera_3d()

	if not is_instance_valid(camera):
		return dummy.global_position

	var forward = -camera.global_basis.z
	forward.y = 0.0

	if forward.length_squared() < 0.001:
		return dummy.global_position

	forward = forward.normalized()
	var spot = camera.global_position + forward * dummy.creepy_distance

	if is_instance_valid(dummy.target):
		spot.y = dummy.target.global_position.y
	else:
		spot.y = dummy.global_position.y
	return spot

func _ref_components() -> void:
	_clear_component_references()

	if not is_instance_valid(_dummy):
		return

	_dummy_chara = _dummy.find_child("chara", false, false) as Node3D
	if _dummy_chara != null:
		_dummy_armature = _dummy_chara.find_child("Armature", false, false) as Node3D

	if _dummy_armature != null:
		_dummy_skeleton3D = _dummy_armature.find_child("Skeleton3D", false, false) as Skeleton3D

	if _dummy_skeleton3D != null:
		_dummy_current_body = _dummy_skeleton3D.find_child("nebel_body", true, false) as MeshInstance3D

	_anim_tree = _dummy.find_child("anim_tree", true, false) as AnimationTree

	if is_instance_valid(_anim_tree):
		_playback = _anim_tree.get("parameters/playback") as AnimationNodeStateMachinePlayback
