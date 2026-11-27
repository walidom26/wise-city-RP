extends RefCounted
## Shared fitted-instancing helper for user-supplied GLB scenes.
## It preserves model aspect ratio, centres its horizontal pivot, seats it on y=0,
## and disables importer-generated collision proxies so game-owned collision stays authoritative.

static func create_fitted(path: String, world_position: Vector3, target_size: Vector3,
		yaw: float = 0.0) -> Node3D:
	if not ResourceLoader.exists(path):
		push_warning("User material is missing: " + path)
		return null
	var packed := load(path) as PackedScene
	if packed == null:
		push_warning("User material could not be loaded as a PackedScene: " + path)
		return null
	var visual := packed.instantiate() as Node3D
	if visual == null:
		push_warning("User material root is not Node3D: " + path)
		return null
	var bounds := _measure_bounds(visual)
	if bounds.size.x <= 0.001 or bounds.size.y <= 0.001 or bounds.size.z <= 0.001:
		visual.free()
		push_warning("User material has empty mesh bounds: " + path)
		return null
	var fit_scale := 1000000000.0
	var has_fit_axis := false
	for axis in range(3):
		var wanted: float = target_size[axis]
		var actual: float = bounds.size[axis]
		if wanted > 0.0 and actual > 0.001:
			fit_scale = minf(fit_scale, wanted / actual)
			has_fit_axis = true
	if not has_fit_axis or fit_scale <= 0.0:
		visual.free()
		push_warning("User material has no positive fit dimensions: " + path)
		return null
	var anchor := Node3D.new()
	anchor.name = "UserMaterial_" + path.get_file().trim_suffix(".glb").replace("-", "_")
	anchor.position = world_position
	anchor.rotation.y = yaw
	anchor.scale = Vector3.ONE * fit_scale
	anchor.set_meta("user_asset_source", path)
	anchor.set_meta("source_bounds", bounds.size)
	anchor.set_meta("fitted_bounds", bounds.size * fit_scale)
	visual.position = Vector3(-bounds.get_center().x, -bounds.position.y, -bounds.get_center().z)
	anchor.add_child(visual)
	for collision_object in visual.find_children("*", "CollisionObject3D", true, false):
		(collision_object as CollisionObject3D).collision_layer = 0
		(collision_object as CollisionObject3D).collision_mask = 0
	return anchor


static func _measure_bounds(root_node: Node3D) -> AABB:
	var state := {"found": false, "bounds": AABB()}
	_measure_node(root_node, root_node, Transform3D.IDENTITY, state)
	return state["bounds"]


static func _measure_node(node: Node, root_node: Node3D, parent_transform: Transform3D,
		state: Dictionary) -> void:
	var transform := parent_transform
	if node != root_node and node is Node3D:
		transform = parent_transform * (node as Node3D).transform
	if node is MeshInstance3D:
		var mesh_instance := node as MeshInstance3D
		if mesh_instance.mesh != null:
			var mesh_bounds := mesh_instance.mesh.get_aabb()
			for x in range(2):
				for y in range(2):
					for z in range(2):
						var corner := mesh_bounds.position + Vector3(mesh_bounds.size.x * x,
							mesh_bounds.size.y * y, mesh_bounds.size.z * z)
						var point: Vector3 = transform * corner
						if not bool(state["found"]):
							state["bounds"] = AABB(point, Vector3.ZERO)
							state["found"] = true
						else:
							var current_bounds: AABB = state["bounds"]
							state["bounds"] = current_bounds.expand(point)
	for child in node.get_children():
		_measure_node(child, root_node, transform, state)
