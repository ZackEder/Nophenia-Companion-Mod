extends RefCounted

static var _flags: Dictionary = {}
static var _values: Dictionary = {}

static func set_flag(flag: StringName, value: bool = true) -> void:
	_flags[StringName(flag)] = value

static func has_flag(flag: StringName) -> bool:
	return _flags.get(StringName(flag), false) == true

static func clear_flag(flag: StringName) -> void:
	_flags.erase(StringName(flag))

static func has_all(flags: Array) -> bool:
	for flag in flags:
		if not has_flag(flag):
			return false
	return true

static func has_any(flags: Array) -> bool:
	for flag in flags:
		if has_flag(flag):
			return true
	return false

static func set_value(key: StringName, value: Variant) -> void:
	_values[StringName(key)] = value

static func get_value(key: StringName, default: Variant = null) -> Variant:
	return _values.get(StringName(key), default)

static func increment(key: StringName, amount: int = 1) -> int:
	var key_str := StringName(key)
	var n: int = int(_values.get(key_str, 0)) + amount
	_values[key_str] = n
	return n

static func wipe() -> void:
	_flags.clear()
	_values.clear()
