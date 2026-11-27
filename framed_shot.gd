extends Node
## Framed proof screenshots from the real integrated game.
##
## Usage: -- <name> <day|night> <building|lamp|wide> [search_x] [search_z]
##
## Instead of hand-typed camera coordinates, this finds a real building (or a
## real lamp) in the live district, measures its world AABB and places the
## camera outside it at a distance that fits the whole object in frame. That
## guarantees "whole facade visible, no clipping" without guessing.

var main: Node3D


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var shot: String = args[0] if args.size() > 0 else "shot"
	var mode: String = args[1] if args.size() > 1 else "day"
	var target: String = args[2] if args.size() > 2 else "building"
	var sx := float(args[3]) if args.size() > 3 else 12.0
	var sz := float(args[4]) if args.size() > 4 else 10.0

	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	for i in range(4):
		await get_tree().process_frame

	if mode.begins_with("night"):
		main._apply_world_state({"state": {"day_seconds": 81000, "weather": "clear"}})
	else:
		main._apply_world_state({"state": {"day_seconds": 45000, "weather": "clear"}})
	print("SHOT_MODE night=", main.district_night, " target=", target)

	# Same path the verified gameshot uses: lets the game hide its own HUD
	# overlays for the capture and restore them afterwards.
	main.set_capture_mode(true)

	# Hide the player so it never blocks the proof shot.
	if main.player and main.player is Node3D:
		(main.player as Node3D).visible = false

	var cam := Camera3D.new()
	cam.fov = 60.0
	cam.far = 520.0
	cam.near = 0.1
	add_child(cam)
	cam.current = true

	if target == "lamp":
		_frame_lamp(cam, sx, sz)
	elif target == "wide":
		cam.global_position = Vector3(sx, 72.0, sz)
		cam.look_at(Vector3(0, 2, 0))
	elif target == "multi":
		_frame_multi(cam, sx, sz, 4)
	else:
		_frame_building(cam, sx, sz)

	for i in range(8):
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw

	var prims := Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
	var calls := Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	var objs := Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)
	var vmem := Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)
	print("SHOT_CAM pos=", cam.global_position, " look=", -cam.global_transform.basis.z)
	print("GAME_STATS primitives=", int(prims), " draw_calls=", int(calls),
		" objects=", int(objs), " vram_mb=", snappedf(vmem / 1048576.0, 0.1))

	var img := get_viewport().get_texture().get_image()
	var capture_dir := ProjectSettings.globalize_path("res://screenshots_generated")
	DirAccess.make_dir_recursive_absolute(capture_dir)
	var save_error: Error = img.save_png(capture_dir.path_join("%s.png" % shot))
	if save_error != OK:
		push_error("Could not save framed capture %s: %s" % [shot, error_string(save_error)])
	else:
		print("GAME_SHOT_OK ", shot, " ", img.get_width(), "x", img.get_height())
	get_tree().quit()


# ------------------------------------------------------------------ buildings

## Picks the L0 (full detail) building nearest the requested point, measures its
## world AABB and backs the camera off until the whole thing fits.
func _frame_building(cam: Camera3D, sx: float, sz: float) -> void:
	var st: Node3D = main.district.get_node_or_null("DistrictStatic")
	var want := Vector3(sx, 0, sz)
	var best: MultiMeshInstance3D = null
	var best_xf := Transform3D()
	var best_d := INF
	for n in st.find_children("*_L0_*", "MultiMeshInstance3D", true, false):
		var m := n as MultiMeshInstance3D
		for i in range(m.multimesh.instance_count):
			var xf: Transform3D = m.global_transform * m.multimesh.get_instance_transform(i)
			var d := Vector2(xf.origin.x - want.x, xf.origin.z - want.z).length()
			if d < best_d:
				best_d = d
				best = m
				best_xf = xf

	if best == null:
		push_error("no L0 building found")
		cam.global_position = Vector3(sx, 12, sz + 30)
		cam.look_at(Vector3(sx, 6, sz))
		return

	var local: AABB = best.multimesh.mesh.get_aabb()
	var world: AABB = best_xf * local
	var c := world.get_center()
	print("SHOT_BUILDING mesh=", best.name, " centre=", c,
		" size=", world.size, " base_y=", world.position.y)
	print("SHOT_BUILDING instances=", best.multimesh.instance_count)

	# Fit from the FOV: vertical 60 deg, so the horizontal half-angle is wider.
	var vp := get_viewport().get_visible_rect().size
	var aspect := vp.x / vp.y
	var hfov := atan(tan(deg_to_rad(30.0)) * aspect)
	# Three-quarter view (35 deg off the front face) shows the whole facade plus
	# one side, which is how a building is normally photographed.
	var ang := deg_to_rad(35.0)
	var right := Vector3(cos(ang), 0.0, -sin(ang))
	var fwd := Vector3(sin(ang), 0.0, cos(ang))
	# Projected half-extents as seen from that direction.
	var half_across := absf(right.x) * world.size.x * 0.5 + absf(right.z) * world.size.z * 0.5
	var half_up := world.size.y * 0.5
	var dist := maxf(half_up / tan(deg_to_rad(30.0)),
		half_across / tan(hfov))
	dist = dist * 1.55 + 2.0
	var eye := Vector3(c.x, c.y, c.z) + fwd * dist
	cam.global_position = eye
	cam.look_at(Vector3(c.x, c.y, c.z))
	print("SHOT_FRAMING dist=", snappedf(dist, 0.1), " eye=", eye, " hfov=", snappedf(rad_to_deg(hfov), 0.1))
	_report_screen_rect(cam, world)


## Projects the 8 AABB corners to screen space and prints the margins, so the
## "whole facade is in frame" claim is measured rather than eyeballed.
func _report_screen_rect(cam: Camera3D, box: AABB) -> void:
	var vp := get_viewport().get_visible_rect().size
	var x0 := INF
	var x1 := -INF
	var y0 := INF
	var y1 := -INF
	var behind := 0
	for i in range(8):
		var p := box.position + Vector3(
			box.size.x * float(i & 1),
			box.size.y * float((i >> 1) & 1),
			box.size.z * float((i >> 2) & 1))
		if cam.is_position_behind(p):
			behind += 1
			continue
		var s := cam.unproject_position(p)
		x0 = minf(x0, s.x)
		x1 = maxf(x1, s.x)
		y0 = minf(y0, s.y)
		y1 = maxf(y1, s.y)
	print("SHOT_RECT viewport=", vp, " behind_corners=", behind)
	print("SHOT_RECT x %.0f..%.0f  y %.0f..%.0f  -> margins L=%.0f R=%.0f T=%.0f B=%.0f"
		% [x0, x1, y0, y1, x0, vp.x - x1, y0, vp.y - y1])
	print("SHOT_RECT coverage w=%.0f%% h=%.0f%%"
		% [100.0 * (x1 - x0) / vp.x, 100.0 * (y1 - y0) / vp.y])
	print("SHOT_RECT fully_inside=", x0 > 0 and y0 > 0 and x1 < vp.x and y1 < vp.y and behind == 0)


# ------------------------------------------------------------------- multiple

## Frames the nearest `n` full-detail buildings together, each of a different
## footprint, so one shot proves several building shapes at once.
func _frame_multi(cam: Camera3D, sx: float, sz: float, n: int) -> void:
	var st: Node3D = main.district.get_node_or_null("DistrictStatic")
	var entries := []
	for node in st.find_children("*_L0_*", "MultiMeshInstance3D", true, false):
		var m := node as MultiMeshInstance3D
		for i in range(m.multimesh.instance_count):
			var xf: Transform3D = m.global_transform * m.multimesh.get_instance_transform(i)
			entries.append({"xf": xf, "mesh": m, "name": String(m.name)})
	entries.sort_custom(func(a, b):
		var da := Vector2(a["xf"].origin.x - sx, a["xf"].origin.z - sz).length()
		var db := Vector2(b["xf"].origin.x - sx, b["xf"].origin.z - sz).length()
		return da < db)

	# Keep the group tight: start from the nearest building and only accept
	# others within 45 m, so several buildings share the frame instead of
	# being scattered across the district.
	var anchor: Vector3 = entries[0]["xf"].origin if not entries.is_empty() else Vector3.ZERO
	var chosen := []
	var used_shapes := {}
	for radius in [30.0, 45.0, 70.0]:
		for e in entries:
			var key := String(e["name"]).split("_")[1]
			if used_shapes.has(key):
				continue
			if Vector2(e["xf"].origin.x - anchor.x, e["xf"].origin.z - anchor.z).length() > radius:
				continue
			used_shapes[key] = true
			chosen.append(e)
			if chosen.size() >= n:
				break
		if chosen.size() >= n:
			break

	var box := AABB()
	var first := true
	var labels := []
	for e in chosen:
		var w: AABB = (e["xf"] as Transform3D) * (e["mesh"] as MultiMeshInstance3D).multimesh.mesh.get_aabb()
		box = w if first else box.merge(w)
		first = false
		var m := e["mesh"] as MultiMeshInstance3D
		labels.append("%s size=%s at %s" % [e["name"], w.size, w.get_center()])
	for l in labels:
		print("SHOT_MULTI ", l)
	print("SHOT_MULTI union=", box, " count=", chosen.size())

	var c := box.get_center()
	var vp := get_viewport().get_visible_rect().size
	var hfov := atan(tan(deg_to_rad(30.0)) * vp.x / vp.y)
	# Use the union's true extent seen from a 35 deg three-quarter direction.
	var ang := deg_to_rad(35.0)
	var right := Vector3(cos(ang), 0.0, -sin(ang))
	var fwd := Vector3(sin(ang), 0.0, cos(ang))
	var half_across := 0.0
	var half_depth := 0.0
	for i in range(8):
		var p := box.position + Vector3(
			box.size.x * float(i & 1), box.size.y * float((i >> 1) & 1),
			box.size.z * float((i >> 2) & 1)) - c
		half_across = maxf(half_across, absf(p.dot(right)))
		half_depth = maxf(half_depth, absf(p.dot(fwd)))
	var half_up := box.size.y * 0.5
	var dist := maxf(maxf(half_up / tan(deg_to_rad(30.0)), half_across / tan(hfov)) + half_depth,
		half_depth + 8.0)
	dist = dist * 1.18 + 3.0
	var eye := c + fwd * dist
	eye.y = c.y + box.size.y * 0.06
	cam.global_position = eye
	cam.look_at(Vector3(c.x, c.y, c.z))
	print("SHOT_FRAMING multi dist=", snappedf(dist, 0.1), " eye=", eye)
	_report_screen_rect(cam, box)


# ---------------------------------------------------------------------- lamps

## Picks the lamppost nearest the requested point whose head is within the lit
## radius, then looks at the post from road level so the whole post, its head
## and the illuminated road are all in frame.
func _frame_lamp(cam: Camera3D, sx: float, sz: float) -> void:
	var posts: MultiMeshInstance3D = null
	var heads: MultiMeshInstance3D = null
	for n in main.district.find_children("*", "MultiMeshInstance3D", true, false):
		if String(n.name) == "StreetLamps":
			posts = n
		if String(n.name) == "LampHeads":
			heads = n
	if posts == null or heads == null:
		push_error("lamp meshes missing")
		return

	var want := Vector3(sx, 0, sz)
	var best := 0
	var best_d := INF
	for i in range(posts.multimesh.instance_count):
		var p: Vector3 = (posts.global_transform * posts.multimesh.get_instance_transform(i)).origin
		var d := Vector2(p.x - want.x, p.z - want.z).length()
		if d < best_d:
			best_d = d
			best = i

	var base: Vector3 = (posts.global_transform * posts.multimesh.get_instance_transform(best)).origin
	var head: Vector3 = (heads.global_transform * heads.multimesh.get_instance_transform(best)).origin
	var h := head.y - base.y
	print("SHOT_LAMP base=", base, " head=", head, " head_height=", snappedf(h, 0.01),
		" gap_to_model_top=", snappedf(h, 0.01))
	print("SHOT_LAMP post_mesh_top=", snappedf(posts.multimesh.mesh.get_aabb().end.y, 0.01))

	# Stand on the road, 9 m from the post, eye at 2.4 m: post + head + lit road.
	var to_road := Vector3(base.x, 0, base.z).direction_to(Vector3(0, 0, 0))
	to_road = Vector3(0, 0, 1) if to_road.length() < 0.01 else to_road
	var eye := Vector3(base.x, 2.4, base.z) + to_road * 9.0
	cam.global_position = eye
	cam.look_at(Vector3(base.x, base.y + h * 0.55, base.z))
