extends Node
## Captures verification screenshots from the REAL integrated game scene.
## Passes --capture so the game hides its own UI overlays for the shot only.

var main: Node3D
var cam: Camera3D


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var shot: String = args[0] if args.size() > 0 else "game"
	var mode: String = args[1] if args.size() > 1 else "day"
	var cpos := Vector3(0, 3, 14)
	var ctgt := Vector3(0, 3, -20)
	if args.size() > 4:
		cpos = Vector3(float(args[2]), float(args[3]), float(args[4]))
	if args.size() > 7:
		ctgt = Vector3(float(args[5]), float(args[6]), float(args[7]))
	var free_view := mode.ends_with("_free")

	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	for i in range(4):
		await get_tree().process_frame

	print("GAME_PLAYER ", main.player.global_position)
	print("GAME_DISTRICT ", "yes" if main.district else "no",
		" children=", main.district.get_child_count() if main.district else 0,
		" buildings=", main.district.get_node_or_null("DistrictStatic").get_child_count() if main.district else 0)

	# Night comes from the game's own world clock, exactly like live play.
	if mode.begins_with("night"):
		main._apply_world_state({"state": {"day_seconds": 81000, "weather": "clear"}})
		print("GAME_NIGHT district_night=", main.district_night)
	else:
		main._apply_world_state({"state": {"day_seconds": 45000, "weather": "clear"}})
		print("GAME_DAY district_night=", main.district_night)

	if main.player:
		main.player.global_position = Vector3(cpos.x, 0.25, cpos.z)

	if free_view:
		var fc := Camera3D.new()
		fc.fov = 58.0
		fc.far = 520.0
		add_child(fc)
		fc.global_position = cpos
		fc.look_at(ctgt)
		fc.current = true
		cam = fc
	else:
		# Drive the player's own follow camera: this is the real gameplay view.
		cam = main.camera
		var pivot: Node3D = main.camera_pivot
		if pivot:
			var dx := ctgt.x - cpos.x
			var dz := ctgt.z - cpos.z
			pivot.rotation.y = atan2(-dx, -dz)
			pivot.rotation.x = 0.0
			# Keep V26.2's own third-person offset so the shot is the real
			# gameplay view (player visible, camera behind and above).
			cam.position = Vector3(0, 2.2, 7.5)
			cam.rotation_degrees = Vector3(-14, 0, 0)
			cam.fov = 72.0
			cam.current = true

		# Let focus-driven sector streaming settle before capturing a requested location.
		await get_tree().create_timer(0.75).timeout
		for i in range(6):
			await get_tree().process_frame
	await RenderingServer.frame_post_draw

	var prims := Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
	var calls := Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	var objects := Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)
	var vmem := Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)
	print("GAME_CAM pos=", cam.global_position, " rot=", cam.global_rotation_degrees)
	print("GAME_STATS primitives=", int(prims), " draw_calls=", int(calls),
		" objects=", int(objects), " vram_mb=", snappedf(vmem / 1048576.0, 0.1))

	var img := get_viewport().get_texture().get_image()
	var capture_dir := ProjectSettings.globalize_path("res://screenshots_generated")
	DirAccess.make_dir_recursive_absolute(capture_dir)
	var save_error: Error = img.save_png(capture_dir.path_join("%s.png" % shot))
	if save_error != OK:
		push_error("Could not save game capture %s: %s" % [shot, error_string(save_error)])
	else:
		print("GAME_SHOT_OK ", shot, " ", img.get_width(), "x", img.get_height())

	# Prove the UI is restored after capture - normal play behaviour intact.
	main.set_capture_mode(false)
	var vis := 0
	for node in main.get_children():
		if node is CanvasLayer and node.visible:
			vis += 1
	print("GAME_UI_RESTORED visible_layers=", vis)
	get_tree().quit()
