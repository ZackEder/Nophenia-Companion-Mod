extends RefCounted

## Taking as reference from RPG_MAKER_RUBY (RGSS) 
## Since the code is a .py file i could just use it to form the dialog_runner.
const Events = preload("res://mods-unpacked/com-companion/companion/scripts/companion_events.gd")
const Memory = preload("res://mods-unpacked/com-companion/companion/scripts/dialogue_memory.gd")

const END := "ENDDIALOG"

var _stack: Array = []
var _close_nodes: Array = []
var _pending_choices: Array = []
var _ctx: Dictionary = {}

func _init(nodes: Array, ctx: Dictionary = {}) -> void:
	_ctx = ctx
	_stack.append({"nodes": nodes, "index": 0})

## Returns the next text, or null if the dialogue has ended.
## Immediate events are executed when encountered.
func next_line() -> Variant:
	while not _stack.is_empty():
		var frame: Dictionary = _stack.back()
		var nodes: Array = frame["nodes"]
		if frame["index"] >= nodes.size():
			_stack.pop_back()
			continue
		var node = nodes[frame["index"]]
		frame["index"] += 1

		if node is String:
			if node == END:
				_stack.clear()
				return null
			return node
		if node is Dictionary:
			if node.has("choices"):
				var shown := _visible_choices(node["choices"])
				if shown.is_empty():
					continue
				_pending_choices = shown
				return {"choices": shown}
			elif node.has("offer"):
				_close_nodes.append(node)
			elif node.has("event"):
				if node.get("on_close", false):
					_close_nodes.append(node)
				else:
					Events.run(node["event"], _ctx, node.get("args", []))
	return null

func choose(index: int) -> void:
	if index < 0 or index >= _pending_choices.size():
		return
	var option: Dictionary = _pending_choices[index]
	_pending_choices = []
	_stack.append({"nodes": option.get("then", []), "index": 0})

func _visible_choices(options: Array) -> Array:
	var shown: Array = []
	for option in options:
		if Memory.has_all(option.get("requires", [])) \
				and not Memory.has_any(option.get("blocked_by", [])):
			shown.append(option)
	return shown

## Executes deferred events (ExecuteOnClose). Returns the pending offer, if any.
func flush_close() -> Dictionary:
	var offer: Dictionary = {}
	for node in _close_nodes:
		if node.has("offer"):
			offer = node
		else:
			Events.run(node["event"], _ctx, node.get("args", []))
	_close_nodes.clear()
	return offer
