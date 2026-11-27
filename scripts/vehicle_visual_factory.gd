extends RefCounted
## Runtime loader for the original WISE CITY RP vehicle fleet.
## The GLB assets are generated in-project and mapped by stable catalog IDs.

const ASSET_ROOT := "res://assets/models/vehicles/"
const CATALOG_ASSET_ROOT := "res://assets/models/catalog/vehicles/"
const CATALOG_MODEL_MAP := {
	"compact_sedan": "car-park-and-road-vehicle-fleet-city-car-033e3215.glb",
	"family_sedan": "car-park-and-road-vehicle-fleet-city-car-033e3215.glb",
	"taxi_sedan": "car-park-and-road-vehicle-fleet-city-car-033e3215.glb",
	"family_suv": "car-park-and-road-vehicle-fleet-city-suv-427b6f75.glb",
	"police_suv": "car-park-and-road-vehicle-fleet-city-suv-427b6f75.glb",
	"guard_suv": "car-park-and-road-vehicle-fleet-boxy-off-roader-c568e83e.glb",
	"offroad_4x4": "car-park-and-road-vehicle-fleet-boxy-off-roader-c568e83e.glb",
	"delivery_van": "car-park-and-road-vehicle-fleet-delivery-van-f64e48f5.glb",
	"pickup": "car-park-and-road-vehicle-fleet-double-cab-pickup-5198b9ad.glb",
	"ems_van": "car-park-and-road-vehicle-fleet-ambulance-response-est-505d3afe.glb",
}
const PAINT_PARTS := ["MainBody", "CabinPaint", "Roof", "CargoBody", "BedSide", "FrontFairing", "FuelTank"]
const FALLBACK_MODEL := "compact_sedan"

static func apply_model(vehicle_root: Node3D, model_id: String, color_hex: String = "") -> bool:
	if not is_instance_valid(vehicle_root):
		return false
	var safe_id := model_id.strip_edges().to_lower()
	if safe_id.is_empty():
		safe_id = FALLBACK_MODEL
	var path := _resolve_model_path(safe_id)
	if not ResourceLoader.exists(path):
		push_warning("[VehicleVisualFactory] Missing model '%s'; keeping current visual." % safe_id)
		return false
	var packed := load(path) as PackedScene
	if packed == null:
		push_error("[VehicleVisualFactory] GLB did not import as PackedScene: " + path)
		return false

	# Remove only visual nodes; preserve the vehicle script and physics body.
	for child in vehicle_root.get_children():
		if child is MeshInstance3D or child is SpotLight3D or child.name == "VehicleVisual":
			if child.name == "VehicleVisual":
				child.name = "VehicleVisual_Expired"
			child.queue_free()
	var visual := Node3D.new()
	visual.name = "VehicleVisual"
	vehicle_root.add_child(visual)
	var instance := packed.instantiate()
	instance.name = "Model_" + safe_id
	visual.add_child(instance)

	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color.from_string(color_hex, Color(0.78, 0.12, 0.12)) if not color_hex.is_empty() else Color(1, 1, 1)
	paint.metallic = 0.46
	paint.roughness = 0.24
	paint.clearcoat_enabled = true
	paint.clearcoat = 0.82
	paint.clearcoat_roughness = 0.16
	if not color_hex.is_empty():
		for node in instance.find_children("*", "MeshInstance3D", true, false):
			var mesh_instance := node as MeshInstance3D
			if mesh_instance.mesh == null:
				continue
			for surface in range(mesh_instance.mesh.get_surface_count()):
				var active_material := mesh_instance.get_active_material(surface)
				var material_name := active_material.resource_name.to_lower() if active_material != null else ""
				var mesh_name := mesh_instance.name.to_lower()
				var is_paint := node.name in PAINT_PARTS or material_name.begins_with("paint") or mesh_name.contains("paint")
				if is_paint:
					mesh_instance.set_surface_override_material(surface, paint)

	# Keep the server-owned CharacterBody3D collision in sync with this exact model.
	var manifest := _read_manifest_record(safe_id)
	if not manifest.is_empty():
		var dims: Array = manifest.get("dimensions_m", [])
		if dims.size() == 3:
			var collider := vehicle_root.get_node_or_null("VehicleCollision") as CollisionShape3D
			if collider and collider.shape is BoxShape3D:
				var shape := collider.shape as BoxShape3D
				shape.size = Vector3(float(dims[0]) * 0.92, maxf(0.75, float(dims[1]) * 0.78), float(dims[2]) * 0.88)
				collider.position.y = shape.size.y * 0.5
			# Wheelbase and height vary, so position headlights from actual extents.
			_add_headlights(vehicle_root, float(dims[0]), float(dims[1]), float(dims[2]))
	return true

static func get_model_config(model_id: String) -> Dictionary:
	var record := _read_manifest_record(model_id)
	if record.is_empty():
		return {"max_speed": 42.0, "acceleration": 9.5}
	return {"id": model_id, "class": str(record.get("class", "family")), "max_speed": float(record.get("max_speed", 42.0)), "acceleration": 9.5, "seats": int(record.get("seats", 4))}

static func _read_manifest_record(model_id: String) -> Dictionary:
	var path := "res://assets/models/vehicles/vehicle_asset_manifest.json"
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary:
		return {}
	for record in parsed.get("vehicles", []):
		if str(record.get("id", "")) == model_id:
			return record
	return {}

static func _add_headlights(parent: Node3D, width: float, height: float, length: float) -> void:
	for side in [-1.0, 1.0]:
		var light := SpotLight3D.new()
		light.name = "VehicleHeadlight"
		light.position = Vector3(side * width * 0.29, maxf(0.45, height * 0.48), -length * 0.46)
		light.rotation_degrees.y = 180.0
		light.spot_range = 22.0
		light.spot_angle = 38.0
		light.light_energy = 1.35
		light.visible = false
		parent.add_child(light)

static func _resolve_model_path(safe_id: String) -> String:
	var catalog_name := str(CATALOG_MODEL_MAP.get(safe_id, ""))
	if not catalog_name.is_empty():
		var catalog_path := CATALOG_ASSET_ROOT + catalog_name
		if ResourceLoader.exists(catalog_path):
			return catalog_path
	# User-supplied vehicles are kept in a separate pack and exposed through stable IDs.
	var user_manifest_path := "res://assets/models/user_pack/user_vehicle_manifest.json"
	if ResourceLoader.exists(user_manifest_path):
		var f := FileAccess.open(user_manifest_path, FileAccess.READ)
		if f:
			var parsed: Variant = JSON.parse_string(f.get_as_text())
			if parsed is Dictionary:
				for record in parsed.get("vehicles", []):
					if str(record.get("id", "")) == safe_id:
						return str(record.get("path", ""))
	return ASSET_ROOT + safe_id + ".glb"
