extends Node

const DUMMY_SCENE_PATH := "res://mods-unpacked/com-companion/companion/setup/dummy.tscn"
const SPAWN_DELAY := 3.0

signal nia_changed(nia: player)
var _dummy_scene: PackedScene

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
		if is_instance_valid(node):
			nia_changed.emit(node)

func _on_nia_changed(nia: player) -> void:
	await get_tree().create_timer(SPAWN_DELAY).timeout
	if not is_instance_valid(nia) or not nia.is_inside_tree():
		return
	_spawn_dummy(nia)

func _spawn_dummy(nia: player) -> void:
	var dummy = _dummy_scene.instantiate()
	dummy.target = nia
	nia.get_parent().add_child(dummy)
	dummy.global_position = nia.global_position
