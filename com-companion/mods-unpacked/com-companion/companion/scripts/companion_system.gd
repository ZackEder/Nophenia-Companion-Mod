extends CharacterBody3D

## There seb some part of this module can be hardcoded and can be moved to a constant script.
## For now im limiting myself to leave aside good practices due to how this can turn out.

## Something to take in mind the companion does not use any sort of pathfinder/agent to dodge obstacles.
## This was done due to a simple reason and it is due to the performance cost of calculating using any sort of  A* (star) algorithm .

const DialogueHandlers = preload("res://mods-unpacked/com-companion/companion/scripts/dialogue_handlers.gd")
const Memory = preload("res://mods-unpacked/com-companion/companion/scripts/dialogue_memory.gd")
const Runner = preload("res://mods-unpacked/com-companion/companion/scripts/dialogue_runner.gd")
const Events = preload("res://mods-unpacked/com-companion/companion/scripts/companion_events.gd")
const Constants = preload("res://mods-unpacked/com-companion/companion/constants.gd")
const Footsteps = preload("res://mods-unpacked/com-companion/companion/scripts/components/companion_footsteps.gd")
const MainIcon = preload("res://mods-unpacked/com-companion/companion/assets/nebel_icon.png")
const CompanionMenu = preload( "res://mods-unpacked/com-companion/companion/scripts/controller/companion_menu.tscn")

const OPTIONS_LIST = "options/margin_container/scroll_container/v_box_container"
const STAND_BUTTON_PATH = "margin_container/v_box_container/option_stand"
const SIT_BUTTON_PATH = "margin_container/v_box_container/option_sit"
const STARE_BUTTON_PATH = "margin_container/v_box_container/option_stare"
const SUB_LABEL_PATH = "margin_container/v_box_container/header/sub_label"

const HOLD_ACTION := &"companion_hold_hands"

# EXPORTS
# ═══════════════════════════════════════════
@export_group("Camera")
@export var cam_back_distance := 1.6
@export var cam_height := 1.6
@export var cam_side_offset := 1.4
@export var cam_tween_time := 0.6
@export_subgroup("Wobble")
@export var cam_wobble_amount := 0.08
@export var cam_wobble_speed := 0.35
@export var cam_wobble_roll := 0.4
@export var cam_wobble_ramp := 1.2

@export_group("Hold Hands")
@export var hold_player_hand := "hand_L"
@export var hold_distance := 0.6
@export var hold_start_distance := 6.0
@export var hold_speed := 8.5
@export var hold_gain := 6.0

@export_group("Movement")
@export_subgroup("Speeds")
@export var walk_speed := 2.0
@export var run_speed := 5.4
@export var follow_speed := 4.6
@export var turn_speed := 8.0
@export_range(0.0, 1.0, 0.1) var run_chance := 0.4
@export_subgroup("Follow")
@export var follow_distance := 1.0
@export var follow_deadzone := 0.12
@export_subgroup("Model")
@export_range(-180.0, 180.0, 90.0) var model_yaw_offset_deg := 0.0
@export var model_y_offset := 0.0

@export_group("Distance Control")
@export var max_follow_distance := 12.0
@export var return_distance := 8.0
@export var return_speed := 5.4
@export var return_acceleration := 12.0
@export_subgroup("Teleport")
@export var teleport_distance := 25.0
@export var teleport_height := 8.0
@export var stuck_teleport_time := 6.0

@export_group("Autonomous")
@export var wander_after_idle := 5.0
@export var wander_radius := 6.0
@export var wander_min_radius := 1.2
@export var wander_speed := 1.5
@export var wander_pause := Vector2(2.0, 7.0)
@export var wander_travel_time := Vector2(2.0, 4.0)

@export_group("Visiting")
@export var visit_after_idle := 3.0
@export var visit_distance := 1.6
@export var visit_speed := 3.0
@export var visit_cooldown := 10.0
@export var look_distance := 3.0
@export var look_time_range := Vector2(3.0, 8.0)

@export_group("Sitting")
@export var sit_after_idle := 8.0
@export var sit_min_time := 3.0
@export var stand_delay := 0.5
@export var run_wake_speed := 3.5
@export_range(0.0, 1.0, 0.1) var sit_chance := 0.5

@export_group("Creepy Behavior")
@export var creepy_after_idle := 18.0
@export var creepy_cooldown := 25.0
@export var creepy_speed := 1.2
@export var creepy_distance := 0.55
@export var creepy_escape_distance := 2.5
@export var creepy_escape_speed := 5.4
@export var creepy_look_time := Vector2(3.0, 6.0)
@export_range(0.0, 1.0, 0.05) var creepy_chance := 0.60

@export_group("Idle Gaze")
@export var idle_gaze_min_time := 2.0
@export var idle_gaze_max_time := 5.0
@export var idle_gaze_distance := 3.0
@export_range(0.0, 1.0, 0.05) var gaze_player_chance := 0.45
@export_range(0.0, 1.0, 0.05) var gaze_away_chance := 0.30
@export_range(0.0, 1.0, 0.05) var gaze_camera_chance := 0.25

@export_group("Footsteps")
@export var stride_steps := false
@export var stride_walk := 0.9
@export var stride_run := 1.5
@export var min_step_speed := 0.5
@export var step_pitch_offset := -0.15

@export_group("Dialogue")
@export_subgroup("Interaction")
@export var interact_distance := 2.4
@export var talk_cooldown := 1.0
@export var dialogue_distance := 1.4
@export var dialogue_speed := 2.0
@export var dialogue_stop_distance := 0.12

@export_group("Ambient Talk")
@export var ambient_cooldown := Vector2(5.0, 12.0)
@export var ambient_hold_time := 3.5
@export var ambient_fade_time := 1.2
@export var ambient_float_distance := 40.0
@export var ambient_max_distance := 8.0

@export_subgroup("Bubble")
@export var head_height := 1.7
@export var bubble_width := 340.0
@export var type_speed := 0.045

@export_subgroup("Voice")
@export var voice_sound := "amelia_talk"
@export var voice_pitch := Vector2(1.3, 1.5)
@export var voice_volume := 0.3

@export var hostile_voice_pitch = Vector2(1.3, 1.5)
@export var hostile_voice_sound = "emi_giggle"
@export var hostile_voice_volume = 0.6

@export_group("Choices")
@export var choice_width := 260.0
@export var choice_offset := Vector2(140.0, 0.0)
@export var choice_gap := 8.0

@export_group("Special Triggers")
@export var special_exit_margin := 1.0
@export var special_hint_color := Color("000000ff", 0.7)
@export var special_hint_bob := 4.0
@export var special_hint_speed := 1.2
@export var special_hint_wave := false
@export var special_vignette := true

@export_subgroup("Hint Halo")
@export var hint_halo_color := Color("000000d4", 0.6)
@export var hint_halo_scale := 2.6
@export var hint_halo_pulse_speed := 0.8
@export var hint_halo_pulse_amount := 0.12

@export_group("Text Box")
@export var box_bg_alpha := 0.0
@export var box_outline_size := 0
@export var box_border_color := Color("ffffff00")
@export var box_border_width := 2
@export var box_padding := Vector2(14.0, 14.0)  
@export var choice_glow_size := 10

@export_group("Howl Call")
@export var call_enabled := true
@export var call_distance := 1.3
@export var call_speed := 6.5
@export var call_hold_time := 4.0
@export var call_timeout := 8.0

@export_group("Blocked Detection")
@export var blocked_check_enabled := true
@export var blocked_abort_time := 1.0
@export var blocked_teleport_time := 3.5
@export_range(0.05, 0.9, 0.05) var blocked_min_speed_ratio := 0.25

@export_group("Hop Obstacles")
@export var hop_enabled := true
@export var hop_max_height := 0.7
@export var hop_probe_distance := 0.7
@export var hop_cooldown := 0.6

@export_group("") 

# NODES
# ═══════════════════════════════════════════
@onready var model: Node3D = $chara
@onready var anim_tree: AnimationTree = $anim_tree
@onready var playback := anim_tree.get("parameters/playback") as AnimationNodeStateMachinePlayback
@onready var control_hint: Control = $control_hint
@onready var tailwag_marker: Node3D = %tailwag_marker

# INTERNAL STATE
# ═══════════════════════════════════════════
var target: player

# PRIVATED_VARIABLES
# ═══════════════════════════════════════════
var _state := Constants.STATES.FOLLOW
var _prev_state := Constants.STATES.FOLLOW
var _is_state_locked := false
var _vel_len := 0.0
var _idle_time := 0.0
var _was_idle := false
var _cooldown := 0.0
var _is_hostile := false

# [WANDER]
var _wander_goal := Vector3.ZERO
var _wander_timer := 0.0
var _wander_moving := false

# [VISIT - LOOK]
var _visit_move_speed := 2.0
var _look_left := 0.0

# [SIT]
var _wants_sit := false
var _sit_time := 0.0
var _stand_left := -1.0

# [CREEPY BEHAVIOR]
var _creep_cooldown := 0.0
var _creep_done_this_idle := false
var _creep_look_time := 0.0
var _creep_goal := Vector3.ZERO
var _creep_escape_goal := Vector3.ZERO

# [IDLE GAZE]
var _idle_gaze_timer := 0.0
var _idle_gaze_yaw := 0.0
var _idle_gaze_active := false

# [LEASH]
var _leash_returning := false
var _leash_time := 0.0

# [FOOTSTEPS]
var footsteps := Footsteps.new()

# [DIALOGUE NEW]
var dialogue := DialogueHandlers.new()
var _dialogue_goal := Vector3.ZERO
var _talking := false
var _typing := false
var _runner = null
var _talk_special_step: StringName = &""
var _talk_count := 0
var _talk_cd := 0.0
var _last_chars := 0
var _type_tween: Tween
var _ui: CanvasLayer
var _bubble: RichTextLabel

# [CHOICES]
var _choosing := false
var _choices_box: VBoxContainer
var _mouse_restore := false

# [OFFER]
var _offer: Dictionary = {}
var _offer_spot: StringName = &""
var _offer_stage: StringName = &""

# [HOWL CALL]
var _howl_prev := false
var _howl_started := false
var _call_left := -1.0
var _call_elapsed := 0.0

# [AMBIENT TALK]
var _ambient_timer := 0.0
var _ambient_showing := false
var _ambient_tween: Tween
var _ambient_label: RichTextLabel
var _ambient_float := 0.0

# [CAMERA]
var _cam_tween: Tween
var _dlg_cam: Camera3D
var _cam_orig: Camera3D
var _cam_goal := Transform3D.IDENTITY
var _wobble_on := false
var _wobble_weight := 0.0
var _wobble_t := 0.0

# [SPECIAL TRIGGERS]
var _special_id: StringName = &""
var _hint_text_node: Control
var _hint_text_default := ""
var _hint_modulate_default := Color.WHITE
var _talk_special_id: StringName = &""
var _hint_halo: TextureRect
var _halo_weight := 0.0

# [SCRIPTS]
var _script_pending: Array = []
var _script_runner = null
var _trigger_inside: StringName = &""

# [BLOCKED]
var _blocked_time := 0.0
var _blocked_aborted := false
var _hop_cd := 0.0
var _hopping := false
var _hop_air := 0.0

# [SIT]
var _tail_marker_default_y: float

# [MENU OVERRIDES]
var _force_sit := false
var _force_stand := false
var _sit_check: BaseButton
var _stand_check: BaseButton
var _force_stare := false
var _stare_check: BaseButton
var _sub_label: RichTextLabel
var _say_id := 0
var _say_reset_time = 2.0
var _sub_tween: Tween

const SAY_TYPE_SPEED = 0.03 
const SUB_DEFAULT_TEXT = "[wave amp=12 freq=3]listening...[/wave]"

func _ready() -> void:

	if not get_tree().get_nodes_in_group(&"dummy_group").is_empty():
		set_physics_process(false)  
		queue_free()
		return
	
	add_to_group(&"dummy_group")
	footsteps.setup(self)
	set_process_unhandled_input(true)
	_build_ui()
	control_hint.reparent(_ui) 
	_cache_hint()
	_ignore_mouse(control_hint)
	_build_hint_halo() 
	floor_snap_length = 0.3
	floor_max_angle = deg_to_rad(45.0)
	floor_stop_on_slope = true
	_tail_marker_default_y = tailwag_marker.position.y
	
	if is_instance_valid(target):
		add_collision_exception_with(target)
		target.add_collision_exception_with(self)
	
	_ambient_timer = randf_range(ambient_cooldown.x, ambient_cooldown.y)
	_register_input()
	_check_arrival()
	
	call_deferred("_configure_companion_menu")

func _physics_process(delta: float) -> void:
	if not is_instance_valid(target):
		queue_free()
		return
		
	if delta <= 0.0: return
	
	# Gravity
	if not is_on_floor():
		velocity.y -= Constants.GRAVITY * delta
	else:
		velocity.y = -0.1
		
	var facing: Node3D = target.chara
	var idle = _target_is_idle()
	
	# MENU CONTROL
	# ═══════════════════════════════════════════
	## Once she enters in the hostile status she will break all your toggled commands from the menu.
	var hostile = _has_meta_tag(Constants.HOSTILE_BEHAVIOR_META)
	if hostile and not _is_hostile:
		_break_states()
	_is_hostile = hostile

	# DISTANCE CONTROL
	# ═══════════════════════════════════════════
	var to_player = target.global_position - global_position
	to_player.y = 0.0

	var player_distance = to_player.length()

	if player_distance >= max_follow_distance:
		_leash_returning = true
	elif _leash_returning and player_distance <= return_distance:
		_leash_returning = false
	if _force_stand:
		_leash_returning = false
		
	_leash_time = _leash_time + delta if _leash_returning else 0.0
	var height_diff = absf(target.global_position.y - global_position.y)
	if not _force_stand and (player_distance >= teleport_distance
		or height_diff >= teleport_height
		or _leash_time >= stuck_teleport_time):
			_teleport_to_player()
			return
	#if (player_distance >= teleport_distance
	#		or height_diff >= teleport_height
	#		or _leash_time >= stuck_teleport_time):
	#	_teleport_to_player()
	#	return
	
	_update_hold()
	_update_call_state(delta)
	
	if _leash_returning:
		if _state == Constants.STATES.SIT: 
			_stand_up()  
			
		_state = Constants.STATES.FOLLOW
		_wander_moving = false
		_idle_gaze_active = false
		_idle_gaze_timer = 0.0
		_idle_time = 0.0
		_wants_sit = false
	elif _state == Constants.STATES.HOLD_HANDS or _state == Constants.STATES.CALLED:
		pass
	## ON FORCE SIT will avoid the companion to move to other areas when you walking aways from the max distance
	elif _force_sit and _state != Constants.STATES.TALK: 
		if _state != Constants.STATES.SIT:              
			_sit_down()  
	## ON FORCE STAND will avoid the companion to move from the given spot
	elif _force_stand and _state != Constants.STATES.TALK:
		_state = Constants.STATES.FOLLOW
		_wander_moving = false
		_wants_sit = false
		_idle_time = 0.0
	else:
		_update_state(delta, idle)
	
	# MOVEMENT TARGET
	# ═══════════════════════════════════════════
	var goal = global_position
	var speed = follow_speed
	var max_speed = INF

	# STATES
	# ═══════════════════════════════════════════
	match _state:
		Constants.STATES.FOLLOW:
			goal = (target.global_position + facing.global_basis.z.normalized() * follow_distance)
		Constants.STATES.WANDER:
			if _wander_moving:
				goal = _wander_goal
				speed = wander_speed
				max_speed = wander_speed
		Constants.STATES.APPROACH, Constants.STATES.LOOK:
			goal = _visit_spot()
			speed = visit_speed
			max_speed = _visit_move_speed
		Constants.STATES.SIT:
			goal = global_position
		Constants.STATES.CREEP_APPROACH, Constants.STATES.CREEP_LOOK:
			goal = _creep_goal
			speed = creepy_speed
			max_speed = creepy_speed
		Constants.STATES.CREEP_ESCAPE:
			goal = _creep_escape_goal
			speed = creepy_escape_speed
			max_speed = creepy_escape_speed
		Constants.STATES.TALK:
			goal = _dialogue_goal
			speed = dialogue_speed
			max_speed = dialogue_speed
		Constants.STATES.HOLD_HANDS:
			goal = _hold_goal(facing)
			var gap = Vector2(goal.x - global_position.x, goal.z - global_position.z).length()
			speed = clampf(gap * hold_gain, 0.0, hold_speed)
			max_speed = hold_speed
		Constants.STATES.CALLED:
			goal = _call_spot()
			speed = call_speed
			max_speed = call_speed
			
	# RETURN OVERRIDE
	# ═══════════════════════════════════════════
	if _leash_returning:
		goal = (target.global_position + facing.global_basis.z.normalized() * follow_distance)
		speed = return_speed
		max_speed = return_speed
	if _force_stand:
		goal = global_position

	# PHYSICAL MOVEMENT
	# ═══════════════════════════════════════════
	var before = global_position
	var difference = goal - global_position
	difference.y = 0.0

	var desired_velocity = Vector3.ZERO
	var deadzone = follow_deadzone

	if _state == Constants.STATES.WANDER:
		deadzone = 0.2
	elif _state == Constants.STATES.APPROACH:
		deadzone = 0.15
	elif _state == Constants.STATES.CREEP_APPROACH:
		deadzone = 0.08
	elif _state == Constants.STATES.CREEP_ESCAPE:
		deadzone = 0.25
	elif _state == Constants.STATES.TALK:
		deadzone = dialogue_stop_distance
	elif _state == Constants.STATES.HOLD_HANDS:
		deadzone = 0.05
	elif _state == Constants.STATES.CALLED:
		deadzone = 0.15
		
	if difference.length() > deadzone:
		var direction = difference.normalized()
		var movement_speed = minf(speed, max_speed)
		desired_velocity = direction * movement_speed

	# Horizontal acceleration and deceleration
	var acceleration = return_acceleration if _leash_returning else 14.0
	velocity.x = move_toward(
		velocity.x,
		desired_velocity.x,
		acceleration * delta
	)

	velocity.z = move_toward(
		velocity.z,
		desired_velocity.z,
		acceleration * delta
	)
	
	_try_hop(delta, desired_velocity)
	# Actual collision movement
	move_and_slide() #Previously the companion was using a lerp formula to perform the movement
	_update_hop_anim(delta)
	
	# Real movement for animation and rotation
	var d = global_position - before
	footsteps.update(d, _state == Constants.STATES.SIT)
	var raw = Vector2(d.x, d.z).length() / delta

	# There can be a certain issue with the companion if she is wandering and there is a invisible wall she can get stuck until you get away from her.
	if _update_blocked(delta, desired_velocity.length(), raw):
		return
	
	_vel_len = lerpf(_vel_len, raw, 1.0 - exp(-10.0 * delta))
	
	if _vel_len < 0.1 and raw < 0.1:
		_vel_len = 0.0
	var to_target = target.global_position - global_position
	to_target.y = 0.0

	var dist = to_target.length()
	var cam = get_viewport().get_camera_3d()
	var yaw = model.global_rotation.y - deg_to_rad(model_yaw_offset_deg)

	var actual_speed = Vector2(d.x, d.z).length() / delta
	var moving_now = actual_speed > 0.12
	var player_yaw = (atan2(-to_target.x, -to_target.z)
	
	if dist > 0.05 else facing.global_rotation.y)

	var idle_gaze = false
	if (dist < idle_gaze_distance and not moving_now
		and (
			_state == Constants.STATES.FOLLOW
			or _state == Constants.STATES.WANDER
			or _state == Constants.STATES.APPROACH
		)
	):
		idle_gaze = _update_idle_gaze(delta, player_yaw, cam)
	else:
		_idle_gaze_active = false
		_idle_gaze_timer = 0.0
	## STARE BACK -> look at the target while still
	if _force_stare and not moving_now and _state != Constants.STATES.TALK:
		if dist > 0.05:
			yaw = atan2(-to_target.x, -to_target.z)
	## SIT -> preserve orientation
	if _state == Constants.STATES.SIT:
		pass
	## CREEPY -> look at camera
	elif _state == Constants.STATES.CREEP_APPROACH or _state == Constants.STATES.CREEP_LOOK:
		if cam:
			var direction = cam.global_position - global_position
			direction.y = 0.0

			if direction.length() > 0.05:
				yaw = atan2(-direction.x, -direction.z)
				
	## TALK -> look directly at the player
	elif _state == Constants.STATES.TALK:
		if dist > 0.05:
			yaw = atan2(-to_target.x, -to_target.z)
	## HOLD_HANDS -> look directly at the player
	elif _state == Constants.STATES.HOLD_HANDS:
		yaw = facing.global_rotation.y
	## CALLED -> looks toward where it is running; upon arrival, it looks at the player
	elif _state == Constants.STATES.CALLED:
		if moving_now:
			yaw = atan2(-d.x, -d.z)
		elif dist > 0.05:
			yaw = atan2(-to_target.x, -to_target.z)
	## ESCAPE -> look where Nia runs
	elif _state == Constants.STATES.CREEP_ESCAPE:
		if moving_now:
			yaw = atan2(-d.x, -d.z)
	## Autonomous gaze
	elif idle_gaze:
		yaw = _idle_gaze_yaw
	## LOOK -> always look at player
	elif _state == Constants.STATES.LOOK:
		if dist > 0.05:
			yaw = atan2(-to_target.x, -to_target.z)

	## WANDER -> movement has priority over looking
	elif _state == Constants.STATES.WANDER:
		if moving_now:
			yaw = atan2(-d.x, -d.z)
		elif dist < look_distance and dist > 0.05:
			yaw = atan2(-to_target.x, -to_target.z)
	## APPROACH -> face movement until reaching destination
	elif _state == Constants.STATES.APPROACH:
		if moving_now:
			yaw = atan2(-d.x, -d.z)
		elif dist > 0.05:
			yaw = atan2(-to_target.x, -to_target.z)
	## FOLLOW -> face movement while walking
	else:
		if moving_now:
			yaw = atan2(-d.x, -d.z)
		elif dist < look_distance and dist > 0.05:
			yaw = atan2(-to_target.x, -to_target.z)
			
	yaw += deg_to_rad(model_yaw_offset_deg)
	model.global_rotation.y = lerp_angle(
		model.global_rotation.y,
		yaw,
		1.0 - exp(-turn_speed * delta)
	)
	
	model.position.y = model_y_offset
	#_is_hostile = _has_meta_tag(Constants.HOSTILE_BEHAVIOR_META)
	anim_tree.set("parameters/idle_walk_run/blend_position", Vector2(_vel_len * 0.2, 0))

static func _unlock_player(plr: player) -> void:
	if is_instance_valid(plr):
		plr.is_paused = false

func _halt_player() -> void:
	if not is_instance_valid(target):
		return
	target.velocity.x = 0.0
	target.velocity.z = 0.0
	target._walk_vel = Vector3.ZERO
	target._is_jumping = false
	target._is_running = false
	target._is_runnig_slow = false
	target._move_speed = target._walk_speed
	var tree := target.get_node_or_null("anim_tree") as AnimationTree
	if tree:
		tree.set("parameters/idle_walk_run/blend_position", Vector2.ZERO)

func _sync_vignette() -> void:
	if not is_instance_valid(target):
		return
	var in_special = special_vignette and _special_id != &""
	target.vignette(target.is_sitting or in_special)

func _update_hint_halo(delta: float) -> void:
	if not is_instance_valid(_hint_halo):
		return
	var active = _special_id != &"" and control_hint.visible
	_halo_weight = move_toward(_halo_weight, 1.0 if active else 0.0, delta / 0.25)
	
	var t = Time.get_ticks_msec() / 1000.0 * hint_halo_pulse_speed
	var pulse = 0.5 + 0.5 * sin(t * TAU)
	_hint_halo.modulate = Color(
		hint_halo_color,
		hint_halo_color.a * _halo_weight * lerpf(0.7, 1.0, pulse)
	)
	_hint_halo.scale = Vector2.ONE * (1.0 + hint_halo_pulse_amount * pulse * _halo_weight)

func _update_special() -> void:
	if _talking or not is_instance_valid(target):
		return
	var id = dialogue.find_special(
		_current_stage_name(), target.global_position, _special_id, special_exit_margin
	)
	if id == _special_id:
		return
	_special_id = id
	_apply_special_hint(id != &"")
	_sync_vignette()

func _focus_camera() -> void:
	var cam = get_viewport().get_camera_3d()
	if cam == null:
		return

	if _dlg_cam == null:
		_cam_orig = cam
		_dlg_cam = Camera3D.new()
		_dlg_cam.top_level = true
		add_child(_dlg_cam)
		_dlg_cam.global_transform = cam.global_transform
		_dlg_cam.projection = cam.projection
		_dlg_cam.fov = cam.fov
		_dlg_cam.near = cam.near
		_dlg_cam.far = cam.far
		_dlg_cam.cull_mask = cam.cull_mask
		_dlg_cam.environment = cam.environment
		_dlg_cam.attributes = cam.attributes
		_dlg_cam.keep_aspect = cam.keep_aspect
		_dlg_cam.h_offset = cam.h_offset
		_dlg_cam.v_offset = cam.v_offset
		_dlg_cam.make_current()

	var dummy_pos = _dialogue_goal
	var away = target.global_position - dummy_pos
	away.y = 0.0
	away = away.normalized()

	var side = away.cross(Vector3.UP).normalized()
	var side_sign = 1.0 if (cam.global_position - target.global_position).dot(side) >= 0.0 else -1.0

	var cam_pos = (target.global_position
		+ away * cam_back_distance
		+ side * side_sign * cam_side_offset
		+ Vector3.UP * cam_height)
	var look_at_pos = dummy_pos + Vector3.UP * head_height * 0.8
	var goal = Transform3D(Basis.IDENTITY, cam_pos).looking_at(look_at_pos, Vector3.UP)

	_cam_goal = goal
	_wobble_on = false
	_wobble_weight = 0.0
	_wobble_t = 0.0

	var from = _dlg_cam.global_transform
	if _cam_tween:
		_cam_tween.kill()
	_cam_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_cam_tween.tween_method(
		func(t: float): _dlg_cam.global_transform = from.interpolate_with(goal, t),
		0.0, 1.0, cam_tween_time
	)
	_cam_tween.tween_callback(func(): _wobble_on = true)

func _restore_camera(instant := false) -> void:
	var plr = target
	_wobble_on = false
	if _cam_tween:
		_cam_tween.kill()

	if _dlg_cam == null:
		_unlock_player(plr)
		return

	if instant or not is_instance_valid(_cam_orig):
		_end_dialogue_camera()
		_unlock_player(plr)
		return

	var from = _dlg_cam.global_transform
	_cam_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_cam_tween.tween_method(
		func(t: float):
			if is_instance_valid(_dlg_cam) and is_instance_valid(_cam_orig):
				_dlg_cam.global_transform = from.interpolate_with(_cam_orig.global_transform, t),
		0.0, 1.0, cam_tween_time
	)
	_cam_tween.tween_callback(func():
		_end_dialogue_camera()
		_unlock_player(plr))

func _end_dialogue_camera() -> void:
	_wobble_on = false
	if is_instance_valid(_cam_orig):
		_cam_orig.make_current()
	if is_instance_valid(_dlg_cam):
		_dlg_cam.queue_free()
	_dlg_cam = null
	_cam_orig = null

func _take_step() -> void:
	footsteps.take_step()

func _exit_tree() -> void:
	_end_choosing()
	footsteps.teardown()
	
	if _talking:
		_release_player(true)
	elif _special_id != &"":
		_special_id = &""
		_sync_vignette()
	if is_instance_valid(target):
		target.remove_collision_exception_with(self)
			
func _teleport_to_player() -> void:
	var facing: Node3D = target.chara
	global_position = target.global_position + facing.global_basis.z.normalized() * follow_distance
	reset_physics_interpolation() 
	velocity = Vector3.ZERO
	_vel_len = 0.0
	_leash_returning = false
	_leash_time = 0.0
	_state = Constants.STATES.FOLLOW
	_idle_time = 0.0
	_wants_sit = false
	_wander_moving = false
	_hopping = false
	_idle_gaze_active = false
	tailwag_marker.position.y = _tail_marker_default_y
	playback.travel("idle_walk_run")

func _update_blocked(delta: float, desired_speed: float, actual_speed: float) -> bool:
	var exempt = _talking \
		or _state == Constants.STATES.SIT \
		or _state == Constants.STATES.TALK
	var wants_move = desired_speed > 0.5
	var is_blocked = wants_move and actual_speed < desired_speed * blocked_min_speed_ratio

	if not blocked_check_enabled or exempt or not is_blocked:
		_blocked_time = 0.0
		_blocked_aborted = false
		return false

	_blocked_time += delta
	if _blocked_time >= blocked_abort_time and not _blocked_aborted:
		_blocked_aborted = true
		_abort_autonomous_goal()
	if _blocked_time >= blocked_teleport_time:
		_blocked_time = 0.0
		_blocked_aborted = false
		_teleport_to_player()
		return true
	return false

func _hop_ray(from: Vector3, to: Vector3) -> Dictionary:
	var query = PhysicsRayQueryParameters3D.create(from, to)
	query.exclude = [get_rid(), target.get_rid()]
	return get_world_3d().direct_space_state.intersect_ray(query)

func _try_hop(delta: float, move_dir: Vector3) -> void:
	_hop_cd = maxf(_hop_cd - delta, 0.0)
	if not hop_enabled or _hop_cd > 0.0 or not is_on_floor():
		return
	move_dir.y = 0.0
	if move_dir.length() < 0.1:
		return
	var dir = move_dir.normalized()
	var reach = dir * hop_probe_distance
	var base = global_position

	#T here i will enum what kind of situations can happen
	# 1) Low obstacle ahead (and steep: slopes are already handled by floor_max_angle)
	var low = _hop_ray(base + Vector3.UP * 0.2, base + Vector3.UP * 0.2 + reach)
	if low.is_empty() or absf((low["normal"] as Vector3).y) > 0.5:
		return

	# 2) Not too tall
	var top_y = hop_max_height + 0.15
	if not _hop_ray(base + Vector3.UP * top_y, base + Vector3.UP * top_y + reach).is_empty():
		return

	# 3) There is ground to land on, and not higher than the companion can reach
	var beyond = base + dir * (hop_probe_distance + 0.4) + Vector3.UP * (top_y + 0.3)
	var ground = _hop_ray(beyond, beyond + Vector3.DOWN * (top_y + 1.8))
	if ground.is_empty():
		return
	if (ground["position"] as Vector3).y - base.y > hop_max_height:
		return

	velocity.y = sqrt(2.0 * Constants.GRAVITY * (hop_max_height + 0.1))
	_hop_cd = hop_cooldown
	_hopping = true
	_hop_air = 0.0
	playback.travel("jump")
	
func _update_hop_anim(delta: float) -> void:
	if not _hopping:
		return
	_hop_air += delta
	if _hop_air > 0.15 and is_on_floor(): # Error margin
		_hopping = false
		playback.travel("idle_walk_run")
	
func _abort_autonomous_goal() -> void:
	match _state:
		Constants.STATES.WANDER:
			_wander_moving = false
			_wander_timer = randf_range(wander_pause.x, wander_pause.y)
		Constants.STATES.APPROACH, Constants.STATES.LOOK:
			_end_visit()
		Constants.STATES.CREEP_APPROACH, Constants.STATES.CREEP_LOOK, Constants.STATES.CREEP_ESCAPE:
			_end_creepy()
		Constants.STATES.CALLED:
			_end_call()

func _target_speed() -> float:
	return Vector2(target.velocity.x, target.velocity.z).length()

func _target_is_idle() -> bool:
	return _target_speed() < 0.1

func _try_creepy_behavior() -> bool:
	if _creep_done_this_idle:
		return false
	if _creep_cooldown > 0.0:
		return false
	if _idle_time < creepy_after_idle:
		return false

	_creep_done_this_idle = true
	if randf() > creepy_chance:
		return false

	# Choose one fixed position
	_creep_goal = _get_creepy_spot()
	_creep_look_time = randf_range(
		creepy_look_time.x,
		creepy_look_time.y
	)

	_wander_moving = false
	_state = Constants.STATES.CREEP_APPROACH
	return true


func _get_creepy_spot() -> Vector3:
	var cam = get_viewport().get_camera_3d()
	if not cam:
		return global_position

	var forward = -cam.global_basis.z
	forward.y = 0.0
	forward = forward.normalized()

	var spot = cam.global_position + forward * creepy_distance
	spot.y = target.global_position.y
	return spot

func _begin_creepy_escape() -> void:
	var facing: Node3D = target.chara
	var side = -1.0 if randf() < 0.5 else 1.0
	var right = facing.global_basis.x.normalized()
	var backward = facing.global_basis.z.normalized()

	_creep_escape_goal = (
		target.global_position
		+ right * side * creepy_escape_distance
		+ backward * 0.8
	)

	_creep_escape_goal.y = target.global_position.y
	_state = Constants.STATES.CREEP_ESCAPE

func _update_camera_wobble(delta: float) -> void:
	if not _wobble_on or not is_instance_valid(_dlg_cam):
		return

	_wobble_t += delta * cam_wobble_speed
	_wobble_weight = move_toward(_wobble_weight, 1.0, delta / maxf(cam_wobble_ramp, 0.01))
	var w = _wobble_weight

	var ox = sin(_wobble_t * TAU) * cam_wobble_amount * w
	var oy = sin(_wobble_t * TAU * 0.7 + 1.3) * cam_wobble_amount * 0.5 * w
	var roll = deg_to_rad(sin(_wobble_t * TAU * 0.6 + 0.5) * cam_wobble_roll * w)

	var base = _cam_goal
	var rotated = base.basis * Basis(Vector3(0, 0, 1), roll)
	var origin = base.origin + base.basis * Vector3(ox, oy, 0.0)
	_dlg_cam.global_transform = Transform3D(rotated, origin)

func _update_wander(delta: float) -> void:
	if _wander_moving:
		_wander_timer -= delta
		var distance = _wander_goal - global_position
		distance.y = 0.0

		if distance.length() < 0.25 or _wander_timer <= 0.0:
			_wander_moving = false
			_wander_timer = randf_range(wander_pause.x, wander_pause.y)
	else:
		_wander_timer -= delta
		if _wander_timer <= 0.0:
			_choose_wander_goal()

func _update_idle_gaze(delta: float, player_yaw: float, cam: Camera3D) -> bool:
	_idle_gaze_timer -= delta
	if _idle_gaze_timer > 0.0:
		return _idle_gaze_active

	_idle_gaze_timer = randf_range(
		idle_gaze_min_time,
		idle_gaze_max_time
	)

	var total_chance = gaze_player_chance + gaze_away_chance + gaze_camera_chance
	var roll = randf() * total_chance
	
	if total_chance <= 0.0 or roll < gaze_player_chance:
		_idle_gaze_yaw = player_yaw
	elif roll < gaze_player_chance + gaze_away_chance:
		
		# Make your companion Look in a random direction see below.
		var angle = deg_to_rad(randf_range(65.0, 150.0))
		var side = -1.0 if randf() < 0.5 else 1.0
		_idle_gaze_yaw = player_yaw + angle * side
	else:
		# Occasionally look directly at camera
		if cam:
			var direction = cam.global_position - global_position
			direction.y = 0.0
			if direction.length() > 0.05:
				_idle_gaze_yaw = atan2(-direction.x, -direction.z)
			else:
				_idle_gaze_yaw = player_yaw
		else:
			_idle_gaze_yaw = player_yaw

	_idle_gaze_active = true
	return true


func _end_creepy() -> void:
	_state = Constants.STATES.FOLLOW
	_creep_cooldown = creepy_cooldown
	_wander_moving = false
	_wander_timer = randf_range(wander_pause.x, wander_pause.y)

func _choose_wander_goal() -> void:
	var angle = randf_range(0.0, TAU)
	var radius = randf_range(wander_min_radius, wander_radius)
	var offset = Vector3(cos(angle) * radius, 0.0, sin(angle) * radius)

	var goal: Vector3 = target.global_position + offset
	goal.y = global_position.y
	goal = _clip_to_obstacle(global_position, goal)

	# If the companion is too close to an obstacle will skip this wander and wait again
	if Vector2(goal.x - global_position.x, goal.z - global_position.z).length() < wander_min_radius * 0.5:
		_wander_moving = false
		_wander_timer = randf_range(wander_pause.x, wander_pause.y)
		return

	_wander_goal = goal
	_wander_moving = true
	_wander_timer = randf_range(wander_travel_time.x, wander_travel_time.y)

func _clip_to_obstacle(from: Vector3, to: Vector3) -> Vector3:
	var lift = Vector3.UP * 0.6
	var query = PhysicsRayQueryParameters3D.create(from + lift, to + lift)
	query.exclude = [get_rid(), target.get_rid()]
	var hit = get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return to
	var point: Vector3 = hit["position"]
	var back: Vector3 = (from + lift) - point
	back.y = 0.0
	point += back.normalized() * 0.5
	point.y = to.y
	return point

func _visit_spot() -> Vector3:
	return (target.global_position - target.chara.global_basis.z.normalized() * visit_distance)

func _update_state(delta: float, idle: bool) -> void:
	if _is_state_locked:
		return
	_cooldown = maxf(_cooldown - delta, 0.0)
	_idle_time = _idle_time + delta if idle else 0.0
	_creep_cooldown = maxf(_creep_cooldown - delta, 0.0)

	if idle and not _was_idle:
		_wants_sit = randf() < sit_chance
		_wander_moving = false
		_wander_timer = 0.0
	elif not idle and _was_idle:
		_wander_moving = false
		_wander_timer = 0.0
		_creep_done_this_idle = false
		
	_was_idle = idle

	match _state:
		Constants.STATES.FOLLOW:
			if not idle:
				return
			if _try_creepy_behavior():
				return
			if _wants_sit and _idle_time >= sit_after_idle:
				_sit_down()
			
			elif _idle_time >= visit_after_idle and _cooldown <= 0.0:
				_state = Constants.STATES.APPROACH
				_visit_move_speed = (
					run_speed if randf() < run_chance
					else walk_speed
				)
			elif _idle_time >= wander_after_idle:
				_state = Constants.STATES.WANDER
				_wander_timer = 0.0
		Constants.STATES.WANDER:
			if not idle:
				_state = Constants.STATES.FOLLOW
				return
			if _wants_sit and _idle_time >= sit_after_idle:
				_sit_down()
				return
			if _idle_time >= visit_after_idle and _cooldown <= 0.0:
				_state = Constants.STATES.APPROACH
				_visit_move_speed = (
					run_speed if randf() < run_chance
					else walk_speed
				)
				_wander_moving = false
				return
			if _try_creepy_behavior():
				return
			_update_wander(delta)
		Constants.STATES.APPROACH:
			var off = global_position - _visit_spot()
			off.y = 0.0
			
			if not idle:
				_end_visit()
			elif off.length() < 0.25:
				_state = Constants.STATES.LOOK
				_look_left = randf_range(
					look_time_range.x,
					look_time_range.y
				)
		Constants.STATES.LOOK:
			_look_left -= delta
			if not idle or _look_left <= 0.0:
				_end_visit()
		Constants.STATES.SIT:
			_sit_time += delta
			if _stand_left < 0.0:

				if not idle and _sit_time >= sit_min_time:
					var running = _target_speed() > run_wake_speed
					_stand_left = stand_delay * (0.5 if running else 1.0)
			else:
				_stand_left -= delta
				if _stand_left <= 0.0:
					tailwag_marker.position.y = _tail_marker_default_y
					playback.travel("idle_walk_run")
					_state = Constants.STATES.FOLLOW
					_idle_time = 0.0
					_wants_sit = false
		Constants.STATES.CREEP_APPROACH:
			if not idle:
				_begin_creepy_escape()
				return
			var off = _creep_goal - global_position
			off.y = 0.0

			if off.length() < 0.20:
				_state = Constants.STATES.CREEP_LOOK
		Constants.STATES.CREEP_LOOK:
			if not idle:
				_begin_creepy_escape()
				return
			_creep_look_time -= delta
			if _creep_look_time <= 0.0:
				_end_creepy()
		Constants.STATES.CREEP_ESCAPE:
			var off = _creep_escape_goal - global_position
			off.y = 0.0
			if off.length() < 0.35:
				_end_creepy()

func _sit_down() -> void:
	_state = Constants.STATES.SIT
	_stand_left = -1.0
	_sit_time = 0.0
	_wander_moving = false
	tailwag_marker.position.y = -0.2
	playback.travel("sit")

func _end_visit() -> void:
	_state = Constants.STATES.FOLLOW
	_cooldown = visit_cooldown

func _current_stage_name() -> StringName:
	if game.active_stage:
		return StringName(game.active_stage.scene_file_path.get_file().get_basename())
	return &""

func _can_ambient_talk(on_screen: bool) -> bool:
	if not on_screen or not is_instance_valid(target):
		return false
	if _leash_returning:
		return false
	if _state not in [
		Constants.STATES.FOLLOW,
		Constants.STATES.WANDER,
		Constants.STATES.CREEP_LOOK
	]:
		return false
	if target.is_paused or target.is_freecam:
		return false
	if not _target_is_idle():
		return false

	var flat = global_position - target.global_position
	flat.y = 0.0
	return flat.length() <= ambient_max_distance

func _update_ambient(delta: float, on_screen: bool) -> void:
	if _talking or _ambient_showing or not _script_pending.is_empty():
		return
	if not _can_ambient_talk(on_screen):
		return
	_ambient_timer -= delta
	if _ambient_timer > 0.0:
		return
	
	var stage_id = _current_stage_name()
	var text: String = dialogue.pick_weird_ambient(stage_id) if _is_hostile else dialogue.pick_ambient(stage_id)
	if text == "":
		_ambient_timer = randf_range(ambient_cooldown.x, ambient_cooldown.y)
		return
	_show_ambient(text)

func _show_ambient(text: String) -> void:
	_ambient_showing = true
	_ambient_label.parse_bbcode("[center]%s[/center]" %text)
	_ambient_label.modulate.a = 0.0
	_ambient_label.visible = true
	_ambient_float = 0.0

	if _ambient_tween:
		_ambient_tween.kill()
	_ambient_tween = create_tween()
	_ambient_tween.tween_property(_ambient_label, "modulate:a", 1.0, 0.25)
	_ambient_tween.tween_interval(ambient_hold_time)
	_ambient_tween.tween_property(_ambient_label, "modulate:a", 0.0, ambient_fade_time)
	_ambient_tween.parallel().tween_property(self, "_ambient_float", ambient_float_distance, ambient_fade_time)
	_ambient_tween.tween_callback(_on_ambient_done)
	
	if _is_hostile:
		audio.play_snd(game.loadres(hostile_voice_sound), randf_range(hostile_voice_pitch.x, hostile_voice_pitch.y), hostile_voice_volume * 0.5)
	else:
		audio.play_snd(game.loadres(voice_sound), randf_range(voice_pitch.x, voice_pitch.y), voice_volume * 0.5)

func _end_ambient() -> void:
	_ambient_showing = false
	_ambient_label.visible = false
	_ambient_timer = randf_range(ambient_cooldown.x, ambient_cooldown.y)

func _cancel_ambient() -> void:
	if _ambient_tween:
		_ambient_tween.kill()
	_end_ambient()

func _configure_companion_menu() -> void:
	var pause_menu = game.nia.find_child("pause_menu", false, true)
	if pause_menu == null:
		return

	var menu = pause_menu.get_node_or_null("%menu")
	if menu == null:
		return
	if menu.has_node("companion_info"):
		_bind_toggles(menu.get_node("companion_info"))
		return

	var list = menu.get_node_or_null(OPTIONS_LIST)
	if list == null:
		return

	var temp = CompanionMenu.instantiate()
	var info = _extract_node(temp, "menu/companion_info")
	var option = _extract_node(temp, "options/option_companion") as Button
	temp.free()

	if info == null or option == null:
		if info:
			info.free()
		if option:
			option.free()
		return

	info.hide() 
	for path in [SIT_BUTTON_PATH, STAND_BUTTON_PATH, STARE_BUTTON_PATH]:
		var button = info.get_node_or_null(path)
		if button:
			button.set("_is_option", false)
			button.set("_is_slider", false)
			button.set("_config_option", "")
			button.set("_screen", null)
	menu.add_child(info)
	_bind_toggles(info)
	
	option.text = "Companion"
	option.icon = MainIcon
	option.set("_screen", info)
	list.add_child(option)

	var preview = option.get_node_or_null("option_box/preview_tex") as TextureRect
	if preview:
		preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		preview.custom_minimum_size = Vector2(26, 26)
		preview.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		preview.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		preview.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	var option_box = option.get_node_or_null("option_box") as Control
	if option_box:
		option_box.tooltip_text = "Companion"
	## Moving it directly under info to keep important info in max prior 
	var before = list.get_node_or_null("option_info")
	if before: 
		list.move_child(option, before.get_index() + 1)


func _bind_title(info: Node) -> void:
	var title = info.get_parent().get_parent().get_node_or_null("menu_title") as Label
	if title == null:
		push_warning("companion: menu_title not found")
		return
	info.visibility_changed.connect(_on_info_visibility_changed.bind(info, title))

func _bind_toggles(info: Node) -> void:
	_bind_title(info)
	_sit_check = _bind_toggle(info, SIT_BUTTON_PATH, _on_sit_pressed)
	_stand_check = _bind_toggle(info, STAND_BUTTON_PATH, _on_stand_pressed)
	_stare_check = _bind_toggle(info, STARE_BUTTON_PATH, _on_stare_pressed)
	_sub_label = info.get_node_or_null(SUB_LABEL_PATH) as RichTextLabel
	_sync_checks()
	_reset_say()

func _bind_toggle(info: Node, path: String, on_pressed: Callable) -> BaseButton:
	var button = info.get_node_or_null(path) as Button
	if button == null:
		push_warning("companion: %s not found" % path)
		return null
	var check = button.get_node_or_null("option_box/check_box") as BaseButton
	if check:
		check.visible = true
		check.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.pressed.connect(on_pressed)
	return check

func _on_sit_pressed() -> void:
	_set_override(not _force_sit, false)
	_say("...okay, sitting." if _force_sit else "up again!")

func _on_stand_pressed() -> void:
	_set_override(false, not _force_stand)
	_say("i won't move." if _force_stand else "...")

func _on_stare_pressed() -> void:
	_force_stare = not _force_stare and not _is_hostile
	_sync_checks()
	_say("i see you." if _force_stare else "meow")

func _say(text: String) -> void:
	if not is_instance_valid(_sub_label):
		return
	_say_id += 1
	if _is_hostile:
		_play_text("[shake rate=20 level=8]...[/shake]")
	else:
		_play_text("[wave amp=30 freq=6]%s[/wave]" % text)
		get_tree().create_timer(_say_reset_time).timeout.connect(_reset_say.bind(_say_id))

func _reset_say(id: int = _say_id) -> void:
	if id != _say_id or not is_instance_valid(_sub_label):
		return
	if not (_force_sit or _force_stand or _force_stare):
		_play_text(SUB_DEFAULT_TEXT)

func _play_text(bbcode: String) -> void:
	if _sub_tween:
		_sub_tween.kill()
	_sub_label.text = bbcode
	_sub_label.visible_ratio = 0.0
	var duration = maxf(_sub_label.get_parsed_text().length() * SAY_TYPE_SPEED, 0.1)
	_sub_tween = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_sub_tween.tween_property(_sub_label, "visible_ratio", 1.0, duration)
	
func _set_override(sit: bool, stand: bool) -> void:
	if _is_hostile:
		sit = false
		stand = false
	var was_forced_sit = _force_sit
	_force_sit = sit
	_force_stand = stand
	if _state == Constants.STATES.SIT and not sit and (was_forced_sit or stand):
		_stand_up()
		_state = Constants.STATES.FOLLOW
	_sync_checks()

func _sync_checks() -> void:
	if is_instance_valid(_sit_check):
		_sit_check.button_pressed = _force_sit
	if is_instance_valid(_stand_check):
		_stand_check.button_pressed = _force_stand
	if is_instance_valid(_stare_check):
		_stare_check.button_pressed = _force_stare
		
func _break_states() -> void:
	_force_stare = false
	_set_override(false, false)
	_reset_say()
	if _state == Constants.STATES.TALK:
		return 
	if _state == Constants.STATES.SIT:
		_stand_up()
	_state = Constants.STATES.FOLLOW
	_wander_moving = false
	_wants_sit = false
	_idle_time = 0.0

func _on_info_visibility_changed(info: Control, title: Label) -> void:
	if info.is_visible_in_tree():
		title.set_deferred("text", "Companion")
	
func _stand_up() -> void:
	tailwag_marker.position.y = _tail_marker_default_y
	playback.travel("idle_walk_run")
	_stand_left = -1.0
	_idle_time = 0.0
	_wants_sit = false

func _extract_node(from: Node, path: String) -> Node:
	var node = from.get_node_or_null(path)
	if node:
		node.get_parent().remove_child(node)
		node.owner = null
	return node

func _build_ui() -> void:
	_ui = CanvasLayer.new()
	_ui.layer = 5
	add_child(_ui)

	_bubble = RichTextLabel.new()
	_bubble.bbcode_enabled = true
	_bubble.fit_content = true
	_bubble.scroll_active = false
	_bubble.clip_contents = false
	_bubble.add_theme_stylebox_override("normal", _box_style(box_bg_alpha, box_border_color))
	_bubble.text_direction = Control.TEXT_DIRECTION_AUTO
	_bubble.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_bubble.custom_minimum_size.x = bubble_width
	_bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bubble.add_theme_constant_override("outline_size", box_outline_size)
	_bubble.add_theme_color_override("font_outline_color", Color.BLACK)
	_bubble.visible = false
	_ui.add_child(_bubble)
	
	# This is for the chat-dialog
	_ambient_label = RichTextLabel.new()
	_ambient_label.bbcode_enabled = true
	_ambient_label.fit_content = true
	_ambient_label.scroll_active = false
	_ambient_label.clip_contents = false
	_ambient_label.add_theme_stylebox_override("normal", _padding_style())
	_ambient_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_ambient_label.custom_minimum_size.x = bubble_width
	_ambient_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ambient_label.add_theme_constant_override("outline_size", 8)
	_ambient_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_ambient_label.modulate.a = 0.0
	_ambient_label.visible = false
	_ui.add_child(_ambient_label)
	
	# Dialog choices
	_choices_box = VBoxContainer.new()
	_choices_box.custom_minimum_size.x = choice_width
	_choices_box.add_theme_constant_override("separation", int(choice_gap))
	_choices_box.visible = false
	_ui.add_child(_choices_box)


func _box_style(bg_alpha: float, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	
	style.bg_color = Color("080814ff", bg_alpha)
	style.border_blend = true
	style.border_color = border
	style.set_border_width_all(box_border_width)
	style.set_corner_radius_all(3)
	style.content_margin_left = box_padding.x
	style.content_margin_right = box_padding.x
	style.content_margin_top = box_padding.y
	style.content_margin_bottom = box_padding.y
	return style

func _padding_style() -> StyleBoxEmpty:
	var style := StyleBoxEmpty.new()
	style.content_margin_left = box_padding.x
	style.content_margin_right = box_padding.x
	style.content_margin_top = box_padding.y
	style.content_margin_bottom = box_padding.y
	return style

func _glow_choice(style: StyleBoxFlat, on: bool) -> void:
	var glow = special_hint_color
	var tw = create_tween().set_parallel()
	tw.tween_property(style, "border_color", glow if on else box_border_color, 0.12)
	tw.tween_property(style, "shadow_color", Color(glow, 0.65 if on else 0.0), 0.12)
	tw.tween_property(style, "shadow_size", choice_glow_size if on else 0, 0.12)
	tw.tween_property(style, "bg_color",
		Color("000000ff", minf(box_bg_alpha + 0.2, 0.95)) if on else Color("080814ff", box_bg_alpha), 0.12)
	
func _process(delta: float) -> void:
	_talk_cd = maxf(_talk_cd - delta, 0.0)
	
	_poll_howl()
	_update_camera_wobble(delta)
	
	var cam = get_viewport().get_camera_3d()
	var anchor = global_position + Vector3.UP * head_height
	var on_screen = cam != null and not cam.is_position_behind(anchor)
	var screen_pos = cam.unproject_position(anchor) if on_screen else Vector2.ZERO

	_update_ambient(delta, on_screen)
	_update_scripts(delta, on_screen)
	_update_special()
	_update_triggers()
	_update_offer()
	_update_howl_call()
	
	control_hint.visible = on_screen and _can_interact_now()
	if control_hint.visible:
		control_hint.global_position = screen_pos - Vector2(control_hint.size.x * 0.5, control_hint.size.y + 10.0)

	_bubble.visible = _talking and on_screen and _bubble.text != ""
	if _bubble.visible:
		_bubble.position = screen_pos - Vector2(_bubble.size.x * 0.5, _bubble.size.y + 12.0)

	_ambient_label.visible = _ambient_showing and on_screen
	
	if _ambient_label.visible:
		var lift = 12.0 + _ambient_float
		if control_hint.visible:
			lift += control_hint.size.y + 6.0
		_ambient_label.position = screen_pos - Vector2(_ambient_label.size.x * 0.5, _ambient_label.size.y + lift)

	_update_hint_halo(delta)

	if _special_id != &"" and control_hint.visible:
		var t = Time.get_ticks_msec() / 1000.0 * special_hint_speed
		control_hint.global_position.y += sin(t * TAU) * special_hint_bob
	
	if _choosing:
		if Input.mouse_mode != Input.MOUSE_MODE_VISIBLE:
			game.capture_mice(false) 
		_place_choices()

func _has_meta_tag(id: String) -> bool:
	return has_meta(id) and bool(get_meta(id)) == true

func _can_interact_now() -> bool:
	if _has_meta_tag(&"_prompt_locked"):
		return false
	if _talking or _talk_cd > 0.0 or _leash_returning:
		return false
	if _state in [
		Constants.STATES.CREEP_APPROACH,
		Constants.STATES.CREEP_LOOK, 
		Constants.STATES.CREEP_ESCAPE, 
		Constants.STATES.TALK, 
		Constants.STATES.HOLD_HANDS
	]:
		return false
	if not is_instance_valid(target):
		return false
	if target.is_paused or target.can_interact or target.is_freecam:
		return false
	var cam = get_viewport().get_camera_3d()
	if cam == null:
		return false
	var flat = global_position - target.global_position
	flat.y = 0.0
	if flat.length() > interact_distance:
		return false
	var to_head = (global_position + Vector3.UP * head_height - cam.global_position).normalized()

	return (-cam.global_basis.z).dot(to_head) > 0.45  

func _unhandled_input(event: InputEvent) -> void:
	if _choosing:
		if not (event is InputEventMouseButton) and event.is_action_pressed(&"interact") and not event.is_echo():
			var focused = get_viewport().gui_get_focus_owner()
			if focused is Button:
				get_viewport().set_input_as_handled()
				(focused as Button).pressed.emit()
		return
	
	if _talking and event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			get_viewport().set_input_as_handled()
			_advance_talk()
			return

	if event.is_action_pressed(&"interact") and not event.is_echo():
		if _talking:
			get_viewport().set_input_as_handled()
			_advance_talk()
		elif _can_interact_now():
			get_viewport().set_input_as_handled()
			_start_talk()


func _start_talk() -> void:
	_talk_count = Memory.increment(&"talk_count")
	_talk_special_id = _special_id
	_talk_special_step = &""
	_offer = {}

	var nodes: Array = []
	if _special_id != &"":
		var begun = dialogue.begin_special(_current_stage_name(), _special_id)
		nodes = begun.get("nodes", [])
		_talk_special_step = begun.get("step_id", &"")
	if nodes.is_empty():
		_talk_special_id = &""
		nodes = dialogue.pick_interact(_talk_count, _current_stage_name())
	_runner = Runner.new(nodes, _make_ctx())

	_begin_talk_session()
	_show_page()

func _nodes_have_choices(nodes: Array) -> bool:
	for node in nodes:
		if node is Dictionary and node.has("choices"):
			return true
	return false

func _start_scripted_talk(nodes: Array) -> void:
	_talk_special_id = &""
	_talk_special_step = &""
	_offer = {}
	_runner = Runner.new(nodes, _make_ctx())
	_begin_talk_session()
	_show_page()

func _show_page() -> void:
	var line = _runner.next_line() if _runner != null else null
	if line == null:
		_end_talk()
		return

	if line is Dictionary:
		_show_choices(line["choices"])
		return

	_bubble.text = "[center]%s[/center]" % _resolve_vars(String(line))
	_bubble.visible_ratio = 0.0
	_last_chars = 0
	_typing = true

	if _type_tween:
		_type_tween.kill()
	_type_tween = create_tween()
	var duration = maxf(_bubble.get_parsed_text().length() * type_speed, 0.2)
	_type_tween.tween_method(_type_step, 0.0, 1.0, duration)
	_type_tween.tween_callback(func(): _typing = false)

func _resolve_vars(text: String) -> String:
	if not text.contains("{"):
		return text
	return text.replace("{place}", _place_name())

func _show_choices(options: Array) -> void:
	_clear_choice_buttons()
	for i in options.size():
		var button := Button.new()
		button.text = String(options[i].get("label", "..."))
		button.custom_minimum_size = Vector2(choice_width, 40.0)
		button.focus_mode = Control.FOCUS_ALL
		_style_choice_button(button)
		button.pressed.connect(_on_choice_picked.bind(i))
		_choices_box.add_child(button)

	_choosing = true
	_typing = false
	_mouse_restore = Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
	game.capture_mice(false) 
	_choices_box.visible = true
	_place_choices()
	(_choices_box.get_child(0) as Button).grab_focus()

func _on_choice_picked(index: int) -> void:
	if not _choosing:
		return
	_end_choosing()
	if _runner != null:
		_runner.choose(index)
	_show_page()

func _end_choosing() -> void:
	if not _choosing:
		return
	_choosing = false
	_choices_box.visible = false
	_clear_choice_buttons()
	if _mouse_restore:
		game.capture_mice(true)
	_mouse_restore = false

func _clear_choice_buttons() -> void:
	for child in _choices_box.get_children():
		_choices_box.remove_child(child)
		child.queue_free()

func _place_choices() -> void:
	var cam = get_viewport().get_camera_3d()
	if cam == null or not _choices_box.visible:
		return
	var anchor = global_position + Vector3.UP * head_height * 0.6
	if cam.is_position_behind(anchor):
		return
	var pos = cam.unproject_position(anchor) + choice_offset
	var view = get_viewport().get_visible_rect().size
	pos.x = clampf(pos.x, 8.0, maxf(8.0, view.x - _choices_box.size.x - 8.0))
	pos.y = clampf(pos.y - _choices_box.size.y * 0.5, 8.0, maxf(8.0, view.y - _choices_box.size.y - 8.0))
	_choices_box.position = pos

func _style_choice_button(button: Button) -> void:
	var style := _box_style(box_bg_alpha, box_border_color)
	style.content_margin_top = 12.0 
	style.content_margin_bottom = 12.0
	style.shadow_color = Color(special_hint_color, 0.0)  
	style.shadow_size = 0
	style.shadow_offset = Vector2.ZERO
	for slot in ["normal", "hover", "pressed", "hover_pressed", "focus", "disabled"]:
		button.add_theme_stylebox_override(slot, style)
	button.mouse_entered.connect(button.grab_focus)
	button.focus_entered.connect(_glow_choice.bind(style, true))
	button.focus_exited.connect(_glow_choice.bind(style, false))

func _place_name() -> String:
	var st = game.active_stage
	if st and st.stage_name != "":
		return tr(st.stage_name)
	return String(_current_stage_name())

func _check_arrival() -> void:
	var stage_id = _current_stage_name()
	var found: Dictionary = dialogue.find_arrival(stage_id)
	if found.is_empty():
		return
	var id: StringName = found["id"]
	var entry: Dictionary = found["entry"]
	_queue_script(
		"arrival:%s:%s" % [stage_id, id],
		entry.get("dialog", []),
		float(entry.get("delay", 1.0)),
		entry.get("wait_visible", true),
		func(): dialogue.finish_arrival(stage_id, id)
	)

func _update_triggers() -> void:
	if not is_instance_valid(target):
		return
	var stage_id = _current_stage_name()
	var id: StringName = dialogue.find_trigger(stage_id, target.global_position, _trigger_inside, special_exit_margin)
	if id == _trigger_inside:
		return
	_trigger_inside = id
	if id == &"":
		return 
	var zone: Dictionary = dialogue.get_trigger(stage_id, id)
	_queue_script(
		"trigger:%s:%s" % [stage_id, id],
		zone.get("dialog", []),
		float(zone.get("delay", 0.0)),
		zone.get("wait_visible", true),
		func(): dialogue.finish_trigger(stage_id, id)
	)
func _queue_script(key: String, nodes: Array, delay: float, wait_visible: bool, on_start: Callable) -> void:
	for item in _script_pending:
		if item["key"] == key:
			return
	_script_pending.append({
		"key": key, "nodes": nodes, "wait": delay,
		"wait_visible": wait_visible, "on_start": on_start,
	})

func _update_scripts(delta: float, on_screen: bool) -> void:
	if _script_pending.is_empty() or _script_runner != null:
		return
	if _talking or _ambient_showing or not is_instance_valid(target):
		return
	if target.is_paused or target.is_freecam or game.transing:
		return
	var item: Dictionary = _script_pending[0]
	if item["wait_visible"] and not on_screen:
		return
	item["wait"] -= delta
	if item["wait"] > 0.0:
		return
	_script_pending.pop_front()
	item["on_start"].call()
	if _nodes_have_choices(item["nodes"]):
		_start_scripted_talk(item["nodes"])
		return
	_script_runner = Runner.new(item["nodes"], _make_ctx())
	_show_next_script_line()

func _begin_talk_session() -> void:
	_script_runner = null
	_cancel_ambient()
	_talking = true
	_prev_state = _state
	_state = Constants.STATES.TALK

	_wander_moving = false
	_idle_gaze_active = false
	_idle_gaze_timer = 0.0
	_leash_returning = false

	velocity.x = 0.0
	velocity.z = 0.0
	var facing: Node3D = target.chara

	_dialogue_goal = (
		target.global_position
		- facing.global_basis.z.normalized() * dialogue_distance
	)
	_dialogue_goal.y = global_position.y
	if _force_sit or _force_stand:
		_dialogue_goal = global_position
	playback.travel("idle_walk_run")
	_halt_player() 
	target.is_paused = true
	_focus_camera()

	var pause_menu = game.find("pause_menu")
	if pause_menu:
		pause_menu.process_mode = Node.PROCESS_MODE_DISABLED
	target.vignette(true)

func _show_next_script_line() -> void:
	if _script_runner == null:
		return
	var line = _script_runner.next_line()
	if line == null:
		_script_runner.flush_close() 
		_script_runner = null
		return
	if line is Dictionary:
		_script_runner = null
		return
	_show_ambient(_resolve_vars(String(line)))

func _on_ambient_done() -> void:
	_end_ambient()
	_show_next_script_line()

func _type_step(value: float) -> void:
	_bubble.visible_ratio = value
	var chars = _bubble.visible_characters
	if chars != _last_chars and chars % 2 == 0:
		audio.play_snd(game.loadres(voice_sound), randf_range(voice_pitch.x, voice_pitch.y), voice_volume)
	_last_chars = chars

func _advance_talk() -> void:
	if _typing:
		_type_tween.kill()
		_bubble.visible_ratio = 1.0
		_typing = false
		return
	_show_page()

func _end_talk() -> void:
	if not _talking:
		return
	_end_choosing()

	_talking = false
	_typing = false

	if _type_tween:
		_type_tween.kill()

	_bubble.hide()
	_bubble.text = ""
	_state = Constants.STATES.SIT
	if _prev_state == Constants.STATES.SIT:
		_state = Constants.STATES.SIT
		_stand_left = -1.0
		playback.travel("sit")
	else:
		_state = Constants.STATES.WANDER 

	_idle_time = 0.0
	_cooldown = maxf(_cooldown, 6.0)
	_talk_cd = talk_cooldown

	var spot_id = _talk_special_id
	if spot_id != &"":
		dialogue.finish_special(_current_stage_name(), spot_id, _talk_special_step)
	_talk_special_id = &""
	_talk_special_step = &""
	_release_player()
	_begin_close_actions(spot_id)

func _make_ctx() -> Dictionary:
	return {"dummy": self, "player": target, "stage": _current_stage_name()}

func _begin_close_actions(spot_id: StringName) -> void:
	if _runner == null:
		return
	var offer: Dictionary = _runner.flush_close()
	_runner = null
	if offer.is_empty():
		return
	if spot_id == &"":
		push_warning("offer' does not work with an special trigger")
		return
	_offer = offer
	_offer_spot = spot_id
	_offer_stage = _current_stage_name()

func _update_offer() -> void:
	if _offer.is_empty() or not is_instance_valid(target):
		return

	if not dialogue.in_spot_range(_offer_stage, _offer_spot, target.global_position, special_exit_margin):
		_offer = {}
		return

	if _howl_started and _offer["offer"] == &"howl":
		var accept: Dictionary = _offer.get("accept", {})
		_offer = {}
		_howl_started = false  
		Events.run(accept.get("event", &""), _make_ctx(), accept.get("args", []))

func _release_player(instant := false) -> void:
	if is_instance_valid(target):
		_sync_vignette()
		_restore_camera(instant)   
	var pause_menu = game.find("pause_menu")
	if pause_menu:
		pause_menu.process_mode = Node.PROCESS_MODE_INHERIT

func _ignore_mouse(node: Node) -> void:
	if node is Control:
		node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child in node.get_children(true):
		_ignore_mouse(child)

func _cache_hint() -> void:
	_hint_modulate_default = control_hint.modulate
	_hint_text_node = control_hint.get_node_or_null("hint_key_info")
	if _hint_text_node == null:
		push_warning("hint_key_info not found!")
		return

	_hint_text_default = _hint_text_node.text

func _build_hint_halo() -> void:
	var grad = Gradient.new()
	grad.set_color(0, Color.WHITE)
	grad.set_color(1, Color("ffffff00"))

	var tex = GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 128
	tex.height = 128

	_hint_halo = TextureRect.new()
	_hint_halo.texture = tex
	_hint_halo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_hint_halo.stretch_mode = TextureRect.STRETCH_SCALE
	_hint_halo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint_halo.modulate = Color(hint_halo_color, 0.0)

	var halo_size = control_hint.size * hint_halo_scale
	_hint_halo.size = halo_size
	_hint_halo.position = (control_hint.size - halo_size) * 0.5
	_hint_halo.pivot_offset = halo_size * 0.5

	control_hint.add_child(_hint_halo)
	control_hint.move_child(_hint_halo, 0) 

func _apply_special_hint(on: bool) -> void:
	if not is_instance_valid(control_hint):
		return
	if not on:
		control_hint.modulate = _hint_modulate_default
	if not is_instance_valid(_hint_text_node):
		return
	if not special_hint_wave:
		return

	var label = _hint_text_node as RichTextLabel
	var base_text = tr("nebel_advance_text")
	if on:
		label.parse_bbcode("[wave amp=20 freq=5]%s[/wave]" % base_text)
	else:
		label.parse_bbcode(base_text)

func _register_input() -> void:
	if InputMap.has_action(HOLD_ACTION):
		InputMap.action_erase_events(HOLD_ACTION)
	else:
		InputMap.add_action(HOLD_ACTION)

	# Desktop:
	var key_ev := InputEventKey.new()
	key_ev.physical_keycode = Constants.HOLD_HANDS_KEY_TRIGGER
	InputMap.action_add_event(HOLD_ACTION, key_ev)

	# Consoles:
	var joy_axis := InputEventJoypadMotion.new()
	joy_axis.axis = Constants.HOLD_HANDS_KEY_CONSOLE_TRIGGER
	joy_axis.axis_value = 1.0 
	InputMap.action_add_event(HOLD_ACTION, joy_axis)

func _hold_blocked() -> bool:
	if _talking or _leash_returning or not is_instance_valid(target):
		return true
	if target.is_paused or target.is_freecam:
		return true
	return Input.mouse_mode != Input.MOUSE_MODE_CAPTURED

func _can_start_hold() -> bool:
	if _is_hostile or _force_stand:
		return false
		
	if _state in [ 
		Constants.STATES.CREEP_APPROACH,  
		Constants.STATES.CREEP_LOOK,  
		Constants.STATES.CREEP_ESCAPE,  
		Constants.STATES.TALK
	]:
		return false
	var flat = global_position - target.global_position
	flat.y = 0.0
	return flat.length() <= hold_start_distance

func _update_hold() -> void:
	var pressed = Input.is_action_pressed(HOLD_ACTION) and not _hold_blocked()
	if _state == Constants.STATES.HOLD_HANDS:
		if not pressed:
			_end_hold()
	elif pressed and _can_start_hold():
		_begin_hold()

func _begin_hold() -> void:
	if _script_runner == null:
		_cancel_ambient()
	_state = Constants.STATES.HOLD_HANDS
	_wander_moving = false
	_idle_gaze_active = false
	_idle_gaze_timer = 0.0
	_wants_sit = false
	playback.travel("idle_walk_run")

func _end_hold() -> void:
	_state = Constants.STATES.FOLLOW
	_idle_time = 0.0
	_cooldown = maxf(_cooldown, 3.0)

func _hold_side() -> float:
	return -1.0 if hold_player_hand.ends_with("_L") else 1.0

func _hold_goal(facing: Node3D) -> Vector3:
	var right = facing.global_basis.x
	right.y = 0.0
	right = right.normalized()
	var goal = target.global_position + right * _hold_side() * hold_distance
	goal.y = global_position.y
	return goal

func _poll_howl() -> void:
	var howling = false
	if is_instance_valid(target):
		howling = bool(target._howling)
	_howl_started = howling and not _howl_prev
	_howl_prev = howling

func _update_howl_call() -> void:
	if _howl_started and _can_be_called():
		_begin_call()

func _can_be_called() -> bool:
	if _is_hostile or _force_stand:
		return false
	if not call_enabled or _talking or not is_instance_valid(target):
		return false
	if _state == Constants.STATES.HOLD_HANDS or _state == Constants.STATES.TALK:
		return false
	return not (target.is_paused or target.is_freecam)

func _begin_call() -> void:
	_state = Constants.STATES.CALLED
	_call_left = -1.0
	_call_elapsed = 0.0
	_wander_moving = false
	_idle_gaze_active = false
	_idle_gaze_timer = 0.0
	_wants_sit = false
	playback.travel("idle_walk_run") 

func _end_call() -> void:
	_state = Constants.STATES.FOLLOW
	_call_left = -1.0
	_idle_time = 0.0
	_cooldown = maxf(_cooldown, 3.0)

func _call_spot() -> Vector3:
	var forward = -target.chara.global_basis.z
	forward.y = 0.0
	var spot = target.global_position + forward.normalized() * call_distance
	spot.y = global_position.y
	return spot

func _update_call_state(delta: float) -> void:
	if _state != Constants.STATES.CALLED:
		return
	var off = _call_spot() - global_position
	off.y = 0.0
	if _call_left < 0.0:
		_call_elapsed += delta
		if off.length() <= 0.3:
			_call_left = call_hold_time
		elif _call_elapsed >= call_timeout:
			_end_call()
	else:
		_call_left -= delta
		if _call_left <= 0.0 or not _target_is_idle():
			_end_call()
