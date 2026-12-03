extends Node

const DUMMY_SCENE_PATH := "res://mods-unpacked/com-companion/companion/setup/dummy.tscn"
const SPAWN_DELAY := 3.0

signal nia_changed(nia: player)

var _dummy_scene: PackedScene
var _active_dummy: Node = null
var _spawn_request_id: int = 0

func _ready() -> void:
	_on_wait_root()
	_dummy_scene = load(DUMMY_SCENE_PATH) as PackedScene
	
	if _dummy_scene == null:
		push_error("could not load: " + DUMMY_SCENE_PATH)
		return
		
	nia_changed.connect(_on_nia_changed)
	get_tree().node_added.connect(_on_node_added)
	if is_instance_valid(game.nia) and game.nia.is_inside_tree():
		nia_changed.emit(game.nia)

func _on_wait_root() -> void:
	while get_node_or_null("/root/game") == null:
		await get_tree().process_frame

func _on_node_added(node: Node) -> void:
	if node is player:
		await node.ready
		if is_instance_valid(node) and node.is_inside_tree():
			nia_changed.emit(node)

## This will avoid the companion to be duplicated ncase if someone is using a teleport-mod 
func _on_nia_changed(nia: player) -> void:
	if not is_instance_valid(nia) or not nia.is_inside_tree():
		return
		
	_spawn_request_id += 1
	var request_id = _spawn_request_id
	await get_tree().create_timer(SPAWN_DELAY).timeout
	
	if request_id != _spawn_request_id:
		return
	if not is_instance_valid(nia) or not nia.is_inside_tree():
		return

	var parent = nia.get_parent()
	if parent == null or not is_instance_valid(parent):
		return
	if is_instance_valid(_active_dummy) and _active_dummy.is_inside_tree():
		return
	_spawn_dummy(nia, parent)

func _spawn_dummy(nia: player, parent: Node) -> void:
	var dummy := _dummy_scene.instantiate()
	dummy.target = nia
	parent.add_child(dummy)
	dummy.global_position = nia.global_position
	_active_dummy = dummy
