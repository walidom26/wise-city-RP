extends SceneTree
## VRAM audit: walks the real game scene, reports every distinct texture with
## its image size and estimated GPU cost, so the memory figure can be reduced
## against evidence rather than guesswork.

const BYTES_PER_PIXEL := 4  # Godot gl_compatibility uploads RGBA8


func _init() -> void:
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	await process_frame
	await process_frame

	var seen := {}
	for n in _collect(main):
		var gi := n as GeometryInstance3D
		var mesh: Mesh = null
		if gi is MultiMeshInstance3D:
			if gi.multimesh:
				mesh = gi.multimesh.mesh
		elif gi is MeshInstance3D:
			mesh = (gi as MeshInstance3D).mesh
		if mesh == null:
			continue
		for s in range(mesh.get_surface_count()):
			var mat: Material = mesh.surface_get_material(s)
			if mat == null and gi is MeshInstance3D:
				mat = (gi as MeshInstance3D).get_active_material(s)
			if mat == null:
				continue
			_collect_material(mat, seen)

	var total := 0
	var keys := seen.keys()
	keys.sort_custom(func(a, b): return seen[a]["bytes"] > seen[b]["bytes"])
	for k in keys:
		var e: Dictionary = seen[k]
		total += e["bytes"]
		print("TEX %-72s %4dx%-4d %6.1f MB  users=%d" % [e["path"], e["w"], e["h"],
			e["bytes"] / 1048576.0, e["users"]])
	print("VRAM_TEXTURES_TOTAL_MB ", snappedf(total / 1048576.0, 1), " count=", keys.size())
	print("VRAM_ENGINE_MB ", snappedf(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0, 1))
	quit()


func _collect(node: Node) -> Array:
	var out: Array = []
	for c in node.find_children("*", "GeometryInstance3D", true, false):
		out.append(c)
	return out


func _collect_material(mat: Material, seen: Dictionary) -> void:
	if mat is BaseMaterial3D:
		for path in [(mat as BaseMaterial3D).albedo_texture,
				(mat as BaseMaterial3D).normal_texture,
				(mat as BaseMaterial3D).roughness_texture,
				(mat as BaseMaterial3D).metallic_texture]:
			if path is Texture2D:
				var t := path as Texture2D
				var key := t.resource_path if t.resource_path != "" else str(t.get_instance_id())
				var w := t.get_width()
				var h := t.get_height()
				if not seen.has(key):
					seen[key] = {"path": t.resource_path if t.resource_path != "" else "<generated>",
						"w": w, "h": h, "bytes": w * h * BYTES_PER_PIXEL, "users": 0}
				seen[key]["users"] += 1
