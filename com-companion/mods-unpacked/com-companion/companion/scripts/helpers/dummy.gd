extends RefCounted

const MaterialOverride = preload("res://mods-unpacked/com-companion/companion/scripts/helpers/material_override.gd")
const Constants = preload("res://mods-unpacked/com-companion/companion/constants.gd")

var _dummy: CharacterBody3D
var _dummy_chara: Node3D
var _dummy_armature: Node3D
var _dummy_skeleton3D: Skeleton3D
var _dummy_current_body: MeshInstance3D

func get_dummy() -> CharacterBody3D:
	if game.active_stage == null:
		return null

	var tree = game.active_stage.get_tree()
	if tree == null or tree.current_scene == null:
		return null

	_dummy = tree.current_scene.find_child("dummy", true, false) as CharacterBody3D
	_ref_components()
	return _dummy

func change_state_machine(enum_state: Constants.STATES, lock_state: bool = false) -> void:
	var dummy := get_dummy()
	dummy._is_state_locked = lock_state
	dummy._state = enum_state

func lock_prompt(enabled: bool) -> void:
	var dummy := get_dummy()
	if dummy == null or not is_instance_valid(dummy):
		return

	if enabled:
		dummy.set_meta(Constants.PROMPT_LOCK_META, true)
	elif dummy.has_meta(Constants.PROMPT_LOCK_META):
		dummy.remove_meta(Constants.PROMPT_LOCK_META)

func toggle_evil(enabled: bool) -> void:
	var dummy := get_dummy() 
	if dummy == null:
		return
	if _dummy_current_body == null:
		return

	var target_color := Color.RED if enabled else Color("#000734")	
	MaterialOverride._set_surface_albedo(_dummy_current_body, 1, target_color, false)
	MaterialOverride._set_current_mat_emission(_dummy_current_body, 1, Color.RED, 15, true)
	
func toggle_hostile(enabled: bool) -> void:
	var dummy := get_dummy() 
	if dummy == null:
		return
	dummy.set_meta(Constants.HOSTILE_BEHAVIOR_META, enabled)
	
func _ref_components() -> void:
	_dummy_chara = null
	_dummy_armature = null
	_dummy_skeleton3D = null
	_dummy_current_body = null

	if not is_instance_valid(_dummy):
		return

	_dummy_chara = _dummy.find_child("chara", false, false) as Node3D
	if _dummy_chara == null:
		return
	_dummy_armature = _dummy_chara.find_child("Armature", false, false) as Node3D
	if _dummy_armature == null:
		return
	_dummy_skeleton3D = _dummy_armature.find_child("Skeleton3D", false, false) as Skeleton3D
	if _dummy_skeleton3D == null:
		return
	_dummy_current_body = _dummy_skeleton3D.find_child("nebel_body", true, false) as MeshInstance3D
