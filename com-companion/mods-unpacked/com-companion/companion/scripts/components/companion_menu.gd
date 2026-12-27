extends RefCounted

const MainIcon = preload("res://mods-unpacked/com-companion/companion/assets/nebel_icon.png")
const CompanionMenu = preload("res://mods-unpacked/com-companion/companion/scripts/controller/companion_menu.tscn")

const OPTIONS_LIST = "options/margin_container/scroll_container/v_box_container"
const SIT_BUTTON_PATH = "margin_container/v_box_container/option_sit"
const STAND_BUTTON_PATH = "margin_container/v_box_container/option_stand"
const STARE_BUTTON_PATH = "margin_container/v_box_container/option_stare"
const FLOAT_BUTTON_PATH = "margin_container/v_box_container/option_float"
const SUB_LABEL_PATH = "margin_container/v_box_container/header/sub_label"
const SAY_RESET_TIME = 2.0
const SAY_TYPE_SPEED = 0.03
const SUB_DEFAULT_TEXT = "[wave amp=12 freq=3]listening...[/wave]"

var force_sit := false
var force_stand := false
var force_stare := false
var force_float := false

var _float_check: BaseButton
var _dummy: CharacterBody3D
var _sit_check: BaseButton
var _stand_check: BaseButton
var _stare_check: BaseButton
var _sub_label: RichTextLabel
var _sub_tween: Tween
var _say_id := 0
var _connections: Array = []

func setup(companion: CharacterBody3D) -> void:
	_dummy = companion

func teardown() -> void:
	for pair in _connections:
		var sig: Signal = pair[0]
		if is_instance_valid(sig.get_object()) and sig.is_connected(pair[1]):
			sig.disconnect(pair[1])
	_connections.clear()
	if _sub_tween:
		_sub_tween.kill()
	_dummy = null

func clear() -> void:
	force_stare = false
	force_float = false
	set_override(false, false)
	_reset_say()

func set_override(sit: bool, stand: bool) -> void:
	if _dummy._is_hostile:
		sit = false
		stand = false
	var was_forced_sit = force_sit
	force_sit = sit
	force_stand = stand
	_dummy._on_override_changed(was_forced_sit)
	_sync_checks()

func build() -> void:
	if not is_instance_valid(_dummy):
		return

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
	
	for path in [SIT_BUTTON_PATH, STAND_BUTTON_PATH, STARE_BUTTON_PATH, FLOAT_BUTTON_PATH]:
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
	_connect(info.visibility_changed, _on_info_visibility_changed.bind(info, title))

func _bind_toggles(info: Node) -> void:
	_bind_title(info)
	_sit_check = _bind_toggle(info, SIT_BUTTON_PATH, _on_sit_pressed)
	_stand_check = _bind_toggle(info, STAND_BUTTON_PATH, _on_stand_pressed)
	_stare_check = _bind_toggle(info, STARE_BUTTON_PATH, _on_stare_pressed)
	_float_check = _bind_toggle(info, FLOAT_BUTTON_PATH, _on_float_pressed)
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
	_connect(button.pressed, on_pressed)
	return check

func _on_float_pressed() -> void:
	force_float = not force_float and not _dummy._is_hostile
	if force_float:
		set_override(false, force_stand)
	else:
		_sync_checks()
	_say("i can fly." if force_float else "...")

func _on_sit_pressed() -> void:
	if !force_sit:
		force_float = false
	set_override(not force_sit, false)
	_say("...okay, sitting." if force_sit else "up again!")

func _on_stand_pressed() -> void:
	set_override(false, not force_stand)
	_say("i won't move." if force_stand else "...")

func _on_stare_pressed() -> void:
	force_stare = not force_stare and not _dummy._is_hostile
	_sync_checks()
	_say("i see you." if force_stare else "meow")

func _on_info_visibility_changed(info: Control, title: Label) -> void:
	if info.is_visible_in_tree():
		title.set_deferred("text", "Companion")

func _say(text: String) -> void:
	if not is_instance_valid(_sub_label):
		return
	_say_id += 1
	if _dummy._is_hostile:
		_play_text("[shake rate=20 level=8]...[/shake]")
	else:
		_play_text("[wave amp=30 freq=6]%s[/wave]" % text)
		_dummy.get_tree().create_timer(SAY_RESET_TIME).timeout.connect(_reset_say.bind(_say_id))

func _reset_say(id: int = _say_id) -> void:
	if id != _say_id or not is_instance_valid(_sub_label):
		return
	if not (force_sit or force_stand or force_stare or force_float):
		_play_text(SUB_DEFAULT_TEXT)

func _play_text(bbcode: String) -> void:
	if _sub_tween:
		_sub_tween.kill()
	_sub_label.text = bbcode
	_sub_label.visible_ratio = 0.0
	var duration = maxf(_sub_label.get_parsed_text().length() * SAY_TYPE_SPEED, 0.1)
	_sub_tween = _dummy.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_sub_tween.tween_property(_sub_label, "visible_ratio", 1.0, duration)

func _sync_checks() -> void:
	if is_instance_valid(_sit_check):
		_sit_check.button_pressed = force_sit
	if is_instance_valid(_stand_check):
		_stand_check.button_pressed = force_stand
	if is_instance_valid(_stare_check):
		_stare_check.button_pressed = force_stare
	if is_instance_valid(_float_check):
		_float_check.button_pressed = force_float
		
func _extract_node(from: Node, path: String) -> Node:
	var node = from.get_node_or_null(path)
	if node:
		node.get_parent().remove_child(node)
		node.owner = null
	return node

func _connect(sig: Signal, callable: Callable) -> void:
	sig.connect(callable)
	_connections.append([sig, callable])

func apply_command(command: StringName, enabled: bool) -> void:
	var allowed: bool = enabled and not _dummy._is_hostile
	match command:
		&"sit":
			if allowed:
				force_float = false
			set_override(allowed, force_stand and not allowed)
		&"stand":
			set_override(force_sit and not allowed, allowed)
		&"float":
			force_float = allowed
			if allowed:
				set_override(false, force_stand)
		&"stare":
			force_stare = allowed
		&"release":
			clear()
		_:
			push_warning("companion: unknown command " + command)
	_sync_checks()
	_reset_say()
