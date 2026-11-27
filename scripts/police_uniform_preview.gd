extends Node3D

const CHARACTER_VISUAL_SCRIPT = preload("res://scripts/character_visual.gd")
const UNIFORM_REGISTRY = preload("res://scripts/systems/police_uniform_registry.gd")
var rank := 0
var preview_unit := ""
var preview_irc := ""
var visual: Node3D
var info_label: Label
var rotation_y := 0.0
@export var showcase_generated_patrol_model := false

func _ready() -> void:
	_build_stage()
	_build_character()
	_build_overlay()
	_show_rank()

func _build_stage() -> void:
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("#101923")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("#8c9bac")
	environment.ambient_light_energy = 0.62
	world.environment = environment
	add_child(world)
	var floor := MeshInstance3D.new()
	floor.name = "PreviewFloor"
	var floor_mesh := CylinderMesh.new()
	floor_mesh.top_radius = 2.5
	floor_mesh.bottom_radius = 2.5
	floor_mesh.height = 0.12
	floor.mesh = floor_mesh
	floor.position.y = -0.07
	var floor_material := StandardMaterial3D.new()
	floor_material.albedo_color = Color("#24313b")
	floor_material.roughness = 0.58
	floor.material_override = floor_material
	add_child(floor)
	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-34, -30, 0)
	key_light.light_color = Color("#fff0d6")
	key_light.light_energy = 1.45
	key_light.shadow_enabled = true
	add_child(key_light)
	var fill_light := OmniLight3D.new()
	fill_light.position = Vector3(-2.4, 1.8, 1.5)
	fill_light.light_color = Color("#8abce8")
	fill_light.light_energy = 1.0
	fill_light.omni_range = 7.0
	fill_light.shadow_enabled = false
	add_child(fill_light)
	var camera := Camera3D.new()
	camera.name = "PreviewCamera"
	camera.position = Vector3(3.0, 1.15, 0)
	camera.current = true
	camera.fov = 43.0
	add_child(camera)
	camera.look_at(Vector3(0, 0.88, 0), Vector3.UP)

func _build_character() -> void:
	var actor := Node3D.new()
	actor.name = "PoliceRankPreviewCharacter"
	add_child(actor)
	visual = Node3D.new()
	visual.name = "CharacterVisual"
	visual.set_script(CHARACTER_VISUAL_SCRIPT)
	actor.add_child(visual)

func _build_overlay() -> void:
	var layer := CanvasLayer.new()
	layer.name = "PreviewOverlay"
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(20, 18)
	panel.custom_minimum_size = Vector2(340, 116)
	layer.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 6)
	column.custom_minimum_size = Vector2(350, 0)
	panel.add_child(column)
	var title := Label.new()
	title.text = "WISE CITY POLICE | معاينة الأزياء"
	title.add_theme_font_size_override("font_size", 21)
	column.add_child(title)
	info_label = Label.new()
	info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_label.custom_minimum_size = Vector2(350, 70)
	column.add_child(info_label)
	var controls := Label.new()
	controls.text = "← → الرتبة 0–13 | A/D تدوير | I شارة IRC | 1/2/3 شارات القيادة"
	controls.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	controls.custom_minimum_size = Vector2(350, 40)
	column.add_child(controls)

func _show_rank() -> void:
	var use_generated_model := showcase_generated_patrol_model and rank >= 1 and rank <= 3
	if visual and visual.has_method("use_police_generated_model"):
		visual.call("use_police_generated_model", use_generated_model)
	var role := ""
	if rank == 13: role = "chief"
	elif rank == 12: role = "first_deputy"
	elif rank == 11: role = "second_deputy"
	var data: Dictionary = UNIFORM_REGISTRY.get_uniform(rank, preview_unit, true, role, preview_irc)
	visual.call("apply_police_uniform", rank, preview_unit, true, role, preview_irc)
	var model_note := "نموذج دورية جديد بخامات PBR" if use_generated_model else "النموذج الأساسي وملحقات الزي"
	info_label.text = "الرتبة %02d — %s\nالفريق: %s | الألوان: %s / %s | شارات القيادة: %d\nالمعاينة: %s." % [rank, UNIFORM_REGISTRY.rank_title(rank), data.english, data.shirt.to_html(false), data.accent.to_html(false), int(data.leadership_stars), model_note]

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_LEFT:
			rank = posmod(rank - 1, 14)
			_show_rank()
			get_viewport().set_input_as_handled()
		KEY_RIGHT:
			rank = posmod(rank + 1, 14)
			_show_rank()
			get_viewport().set_input_as_handled()
		KEY_A:
			rotation_y -= 0.35
			visual.rotation.y = rotation_y
		KEY_D:
			rotation_y += 0.35
			visual.rotation.y = rotation_y
		KEY_I:
			preview_irc = "lime" if preview_irc == "" else ("gold" if preview_irc == "lime" else "")
			_show_rank()
		KEY_1:
			rank = 13
			_show_rank()
		KEY_2:
			rank = 12
			_show_rank()
		KEY_3:
			rank = 11
			_show_rank()
		KEY_F:
			preview_unit = "fto" if preview_unit == "" else ""
			rank = 4 if preview_unit == "fto" else 0
			_show_rank()
