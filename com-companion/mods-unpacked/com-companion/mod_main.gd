extends Node
const INIT_PATH: String = "/companion/init.gd" 

func _init() -> void:
	print("Init")
	var init_mod = get_script().resource_path.get_base_dir() + INIT_PATH
	var mod = load(init_mod).new()
	add_child(mod)


func _ready() -> void:
	print("Ready")
