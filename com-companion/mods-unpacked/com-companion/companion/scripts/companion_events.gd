extends RefCounted

const Memory = preload("res://mods-unpacked/com-companion/companion/scripts/dialogue_memory.gd")
const Dummy = preload("res://mods-unpacked/com-companion/companion/scripts/helpers/dummy.gd")
const Constants = preload("res://mods-unpacked/com-companion/companion/constants.gd")
const WeirdAnomaly = preload("res://mods-unpacked/com-companion/companion/scripts/specials/weird_anomaly.gd")

static func run(event_name: StringName, ctx: Dictionary, args: Array = []) -> void:
	var has_args = args.size() >= 1
	var dummy_helper := Dummy.new()
	
	match event_name:
		&"set_flag":
			for flag in args:
				Memory.set_flag(flag)
		&"clear_flag":
			for flag in args:
				Memory.clear_flag(flag)
		&"unlock_wallpaper":
			game.unlock_random_wallpaper()
		&"add_stat":
			if has_args:
				game.add_stat(String(args[0]))
		&"lock_prompt":
			if has_args:
				dummy_helper.lock_prompt(args[0])
		&"damage_her":
			dummy_helper.toggle_evil(true)
			game.damage_her()
		&"toggle_evil":
			if has_args:
				dummy_helper.toggle_evil(bool(args[0]))
		&"run_weird_event":
			WeirdAnomaly.run_it()
		&"travel":
			_travel(ctx, args)
		&"command":
			_run_commands(args)
		_:
			push_warning("Unknown event: %s" % event_name)

## I got tired of cloning events for dialogs in dialogue_data
## so this static func is the most useless complex thing ive ever done for the companion system,
## i don't want to add 1-extra line each time i want to add a new event such setflag or command in sequence so this what it does.
static func _run_commands(args: Array) -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var helper = Dummy.new()
	var stage_id = game.active_stage.get_instance_id() if game.active_stage else 0

	for entry in args:
		var parts = String(entry).split(":")
		var command_name = parts[0].strip_edges()
		var delay = float(parts[1]) if parts.size() > 1 else 0.0
		if delay > 0.0:
			await tree.create_timer(delay).timeout
		if not is_instance_valid(game.active_stage) or game.active_stage.get_instance_id() != stage_id:
			return
		var enabled = not command_name.begins_with("!")
		helper.command(StringName(command_name.trim_prefix("!")), enabled)

static func _resolve_stage(stage_name: String) -> String:
	if ResourceLoader.exists("res://stage/%s.tscn" % stage_name):
		return stage_name
	var mod_path := Constants.MOD_STAGE_PATH % stage_name
	if ResourceLoader.exists(mod_path):
		return mod_path
	return ""

static func _change_stage(_stage: String) -> void:
	var path = _resolve_stage(_stage)
	if path.is_empty():
		return
	await game.change_stage(path)

	var tree := game.get_tree()
	var frames_to_wait = 60
	# Waiting a few frames until the new stage is loaded to be able to show the title correctly
	for i in range(frames_to_wait):
		if is_instance_valid(game.active_stage):
			if game.active_stage.is_inside_tree():
				break

		await tree.process_frame
	if !is_instance_valid(game.active_stage):
		return
	game._temp_stage_name = ""
	await tree.process_frame
	game.show_location()

## Marks acceptance, waits for `delay` seconds, and changes the stage.
## The flag is set before the wait because the companion node is released when the scene changes.
## Made this due to the fact if the companion changes scene all saved_flag values will be wiped in the process.
static func _travel(_ctx: Dictionary, args: Array) -> void:
	if args.is_empty():
		push_warning("invalid travel_stage")
		return
	
	var stage_name = String(args[0])
	var delay = float(args[1]) if args.size() > 1 else 1.0
	
	Memory.set_flag(StringName("trip_accepted:" + stage_name))
	var tree := Engine.get_main_loop() as SceneTree
	await tree.create_timer(delay).timeout
	_change_stage(stage_name)
