extends RefCounted

enum STATES {
	FOLLOW, WANDER, APPROACH, LOOK,
	CREEP_APPROACH, CREEP_LOOK, SIT, CREEP_ESCAPE, TALK, HOLD_HANDS, CALLED
}

const GRAVITY = 18.0
const SPAWN_DELAY := 1.0
const PROMPT_LOCK_META := &"_prompt_locked"
const HOSTILE_BEHAVIOR_META := &"_hostile_behavior"

const HOLD_HANDS_KEY_TRIGGER = KEY_SHIFT
const HOLD_HANDS_KEY_CONSOLE_TRIGGER = JOY_AXIS_TRIGGER_LEFT

const BEDROOM_STAGE := "stage_bedroom"
const BEDROOM_SPAWNS := {
	&"chair": Vector3(-1.095, 0.855, 0.512),
	&"corner": Vector3(3.335, -0.007, 0.258),
	&"bed": Vector3(-1.554, 0.863, -2.563),
}
const MOD_STAGE_PATH := "res://mods-unpacked/com-companion/companion/scripts/specials/%s.tscn"
const STAGE_SPECIALS := {
	&"stage_title_fog": "stage_title_fog",
}
const MAIN_BEDROOM_SPAWN := BEDROOM_SPAWNS.corner
