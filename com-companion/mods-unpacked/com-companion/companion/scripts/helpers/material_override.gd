extends RefCounted

static func _set_current_mat_emission(
	mesh_instance: MeshInstance3D,
	surface_idx: int,
	color: Color,
	energy_multiplier: int,
	on: bool
) -> void:
	if mesh_instance == null:
		return
	
	var current_mat = mesh_instance.get_active_material(surface_idx)
	if current_mat == null:
		return
	current_mat.emission = color
	current_mat.emission_enabled = on
	current_mat.emission_energy_multiplier = energy_multiplier
	

static func _set_surface_albedo(
	mesh_instance: MeshInstance3D,
	surface_idx: int,
	color: Color,
	should_tween_albedo: bool,
	duration: float = 0.35
) -> void:
	if mesh_instance == null:
		return

	var current_mat := mesh_instance.get_active_material(surface_idx)
	var mat: Material
	var start_color = Color.WHITE

	if current_mat is Material:
		start_color = current_mat.albedo_color
		mat = current_mat.duplicate() 
	else:
		mat = ORMMaterial3D.new()

	mat.albedo_color = start_color
	mesh_instance.set_surface_override_material(surface_idx, mat)

	if should_tween_albedo:
		var tween = mesh_instance.create_tween()
		tween.set_trans(Tween.TRANS_SINE)
		tween.set_ease(Tween.EASE_OUT)
		tween.tween_property(mat, "albedo_color", color, duration)
	else:
		mat.albedo_color = color
