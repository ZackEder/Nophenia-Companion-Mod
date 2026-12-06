extends RefCounted

const Memory = preload("res://mods-unpacked/com-companion/companion/scripts/dialogue_memory.gd")
const DialogData = preload("res://mods-unpacked/com-companion/companion/scripts/dialogue_data.gd")

var _bags := {}
var _last = null

func _pick_text(pool: Array, key: StringName) -> String:
	if pool.is_empty():
		return ""
	var lines: Array = pick_from(pool, key)
	if lines.is_empty():
		return ""
	return String(lines[0])

func pick_from(pool: Array, key: StringName) -> Array:
	var bag: Array = _bags.get(key, [])
	if pool.is_empty():
		push_warning("Dialogue pool is empty: " + String(key))
		return []
	
	if bag.is_empty():
		bag = pool.duplicate()
		bag.shuffle()
		if bag.size() > 1 and bag.back() == _last:
			var first = bag[0]
			bag[0] = bag.back()
			bag[bag.size() - 1] = first
		_bags[key] = bag
	_last = bag.pop_back()
	return _last

func pick(category: StringName) -> Array:
	return pick_from(DialogData.LINES[category], category)

func pick_interact(times_talked: int, stage_name: StringName = &"") -> Array:
	if times_talked >= 4 and randf() < 0.4:
		return pick(&"familiar")
	if DialogData.STAGE_LINES.has(stage_name) and randf() < 0.5:
		return pick_from(DialogData.STAGE_LINES[stage_name], stage_name)
	return pick(&"interact")

func pick_ambient(stage_name: StringName = &"") -> String:
	var pool: Array = DialogData.AMBIENT_GENERIC + DialogData.AMBIENT_STAGE.get(stage_name, [])
	return _pick_text(pool, StringName("ambient_" + String(stage_name)))

func pick_weird_ambient(stage_name: StringName = &"") -> String:
	var pool: Array = DialogData.WEIRD_AMBIENT_STAGE.get(stage_name, [])
	return _pick_text(pool, StringName("weird_ambient_" + String(stage_name)))
	
func find_special(stage_name: StringName, from: Vector3, current: StringName = &"", exit_margin := 0.0) -> StringName:
	var spots: Dictionary = DialogData.SPECIAL.get(stage_name, {})
	if spots.is_empty():
		return &""

	if current != &"" and spots.has(current):
		var active: Dictionary = spots[current]
		if _spot_available(stage_name, current, active) \
				and from.distance_to(active["pos"]) <= float(active["radius"]) + exit_margin:
			return current

	var best: StringName = &""
	var best_dist := INF
	for id in spots:
		var spot: Dictionary = spots[id]
		if not _spot_available(stage_name, id, spot):
			continue
		var dist := from.distance_to(spot["pos"])
		if dist <= float(spot["radius"]) and dist < best_dist:
			best = id
			best_dist = dist
	return best

func find_arrival(stage_name: StringName) -> Dictionary:
	var entries: Dictionary = DialogData.ARRIVAL.get(stage_name, {})
	for id in entries:
		var entry: Dictionary = entries[id]
		if entry.get("once", true) and Memory.has_flag(_arrival_flag(stage_name, id)):
			continue
		if _flags_ok(entry):
			return {"id": id, "entry": entry}
	return {}

func finish_arrival(stage_name: StringName, id: StringName) -> void:
	var entry: Dictionary = DialogData.ARRIVAL.get(stage_name, {}).get(id, {})
	Memory.set_flag(_arrival_flag(stage_name, id))
	for flag in entry.get("sets", []):
		Memory.set_flag(flag)

func in_spot_range(stage_name: StringName, id: StringName, from: Vector3, margin := 0.0) -> bool:
	var spot: Dictionary = DialogData.SPECIAL.get(stage_name, {}).get(id, {})
	if spot.is_empty():
		return false
	return from.distance_to(spot["pos"]) <= float(spot["radius"]) + margin

func begin_special(stage_name: StringName, id: StringName) -> Dictionary:
	var spot: Dictionary = DialogData.SPECIAL.get(stage_name, {}).get(id, {})	
	if spot.is_empty():
		return {}
	if spot.has("steps"):
		var step = _current_step(stage_name, id, spot)
		if step.is_empty():
			return {}
		return {
			"nodes": step["dialog"], 
			"step_id": step.get("id", &"")
		}
		
	var key = StringName("special_%s_%s" % [stage_name, id])
	return {
		"nodes": pick_from(spot["conversations"], key), 
		"step_id": &""
	}

func finish_special(stage_name: StringName, id: StringName, step_id: StringName = &"") -> void:
	var spot: Dictionary = DialogData.SPECIAL.get(stage_name, {}).get(id, {})
	
	if spot.is_empty():
		return
	
	if spot.has("steps"):
		for step in spot["steps"]:
			if step.get("id", &"") != step_id:
				continue
			if not step.get("repeat", false):
				Memory.set_flag(_step_flag(stage_name, id, step_id))
			for flag in step.get("sets", []):
				Memory.set_flag(flag)
	else:
		Memory.set_flag(_done_flag(stage_name, id))
	for flag in spot.get("sets", []):
		Memory.set_flag(flag)

func _done_flag(stage_name: StringName, id: StringName) -> StringName:
	return StringName("special_done:%s:%s" % [stage_name, id])

func _step_flag(stage_name: StringName, id: StringName, step_id: StringName) -> StringName:
	return StringName("special_step:%s:%s:%s" % [stage_name, id, step_id])

func _flags_ok(entry: Dictionary) -> bool:
	if not Memory.has_all(entry.get("requires", [])):
		return false
	if Memory.has_any(entry.get("blocked_by", [])):
		return false
	return true

func _current_step(stage_name: StringName, id: StringName, spot: Dictionary) -> Dictionary:
	for step in spot.get("steps", []):
		var sid: StringName = step.get("id", &"")
		var done = Memory.has_flag(_step_flag(stage_name, id, sid))
		if done and not step.get("repeat", false):
			continue
		if _flags_ok(step):
			return step
	return {}
	
func _spot_available(stage_name: StringName, id: StringName, spot: Dictionary) -> bool:
	if not _flags_ok(spot):
		return false
	if spot.has("steps"):
		return not _current_step(stage_name, id, spot).is_empty()
	if spot.get("once", false) and Memory.has_flag(_done_flag(stage_name, id)):
		return false
	return true

func _arrival_flag(stage_name: StringName, id: StringName) -> StringName:
	return StringName("arrival_done:%s:%s" % [stage_name, id])

func _trigger_flag(stage_name: StringName, id: StringName) -> StringName:
	return StringName("trigger_done:%s:%s" % [stage_name, id])

func _trigger_available(stage_name: StringName, id: StringName, entry: Dictionary) -> bool:
	if entry.get("once", true) and Memory.has_flag(_trigger_flag(stage_name, id)):
		return false
	return _flags_ok(entry)

func get_trigger(stage_name: StringName, id: StringName) -> Dictionary:
	return DialogData.TRIGGER.get(stage_name, {}).get(id, {})

func find_trigger(stage_name: StringName, from: Vector3, current: StringName = &"", exit_margin := 0.0) -> StringName:
	var zones: Dictionary = DialogData.TRIGGER.get(stage_name, {})
	if zones.is_empty():
		return &""
	if current != &"" and zones.has(current):
		var active: Dictionary = zones[current]
		if _trigger_available(stage_name, current, active) \
				and from.distance_to(active["pos"]) <= float(active["radius"]) + exit_margin:
			return current
	for id in zones:
		var zone: Dictionary = zones[id]
		if _trigger_available(stage_name, id, zone) \
				and from.distance_to(zone["pos"]) <= float(zone["radius"]):
			return id
	return &""

func finish_trigger(stage_name: StringName, id: StringName) -> void:
	var entry := get_trigger(stage_name, id)
	if entry.is_empty():
		return
	Memory.set_flag(_trigger_flag(stage_name, id))
	for flag in entry.get("sets", []):
		Memory.set_flag(flag)
