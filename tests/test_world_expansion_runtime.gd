extends SceneTree

var _failures: Array[String] = []
var _checks := 0


func _initialize() -> void:
    call_deferred("_run")


func _run() -> void:
    var packed := load("res://scenes/main.tscn") as PackedScene
    if packed == null:
        _fail("تعذر تحميل المشهد الرئيسي")
        _finish()
        return
    var game := packed.instantiate()
    root.add_child(game)
    await process_frame
    await physics_frame
    await process_frame

    var expansion := game.get_node_or_null("WorldExpansion")
    if expansion == null:
        _fail("طبقة WorldExpansion غير موجودة في المشهد")
        _finish()
        return
    expansion.set_process(false) # Drive sector transitions deterministically in this test.
    var initial_stream: Dictionary = expansion.call("get_streaming_summary")
    var initial_loaded: Array = initial_stream.get("loaded", [])
    _check(int(initial_stream.get("available", 0)) >= 8 and "downtown" in initial_loaded,
        "تهيئة قطاع وسط المدينة مع تعريف القطاعات الخارجية (%d متاح، %d محمل)" % [int(initial_stream.get("available", 0)), initial_loaded.size()])
    expansion.call("debug_focus_at", Vector3(438, 0, -42))
    await process_frame
    await process_frame
    var airport_stream: Dictionary = expansion.call("get_streaming_summary")
    var airport_loaded: Array = airport_stream.get("loaded", [])
    _check("airport" in airport_loaded and not ("downtown" in airport_loaded),
        "الانتقال إلى المطار يحمّل قطاعه ويفرّغ القطاعات البعيدة")
    _check(get_nodes_in_group("gang_territory").size() == 3,
        "بقاء مناطق الفصائل الثلاث قابلة للاستعلام بعد تفريغ الرسوم البعيدة")
    expansion.call("debug_focus_at", Vector3.ZERO)
    await process_frame
    await process_frame
    var returned_stream: Dictionary = expansion.call("get_streaming_summary")
    _check("downtown" in returned_stream.get("loaded", []) and int(returned_stream.get("unload_count", 0)) >= 1,
        "العودة إلى وسط المدينة تعيد التحميل وتسجل تفريغ القطاع السابق")
    expansion.call("debug_load_all_sectors")
    await process_frame

    var supplied_asset_counts: Dictionary = {}
    for sector_id in ["downtown", "rich_quarter", "old_town", "port_industry", "airport"]:
        var sector_root := expansion.get_node_or_null("Sector_" + sector_id)
        if sector_root == null:
            continue
        for asset_node in sector_root.find_children("*", "Node3D", true, false):
            if asset_node.has_meta("city_asset_source"):
                var source := str(asset_node.get_meta("city_asset_source"))
                supplied_asset_counts[source] = int(supplied_asset_counts.get(source, 0)) + 1
    var expected_supplied_assets := [
        "props/city_furniture/traffic/traffic-signal.glb",
        "props/city_furniture/signs/yield-sign.glb",
        "props/city_furniture/lighting/street-light.glb",
        "props/city_furniture/commerce/vending-machine.glb",
        "props/city_furniture/parks/bike-rack.glb",
        "props/city_furniture/service/dumpster.glb",
        "props/city_furniture/service/wheelie-bin.glb",
        "props/city_furniture/traffic/concrete-barrier.glb",
        "props/city_furniture/parks/litter-bin.glb",
        "props/city_furniture/emergency/fire-hydrant.glb",
        "props/city_furniture/traffic/parking-meter.glb",
        "props/city_furniture/signs/speed-limit-sign.glb",
        "props/city_furniture/signs/stop-sign.glb",
        "props/city_furniture/traffic/street-bollard.glb",
        "props/city_furniture/signs/street-name-sign.glb",
        "props/city_furniture/transit/bus-stop.glb",
        "roads/railway-track.glb",
        "buildings/apartment_blocks/apartment-block-01.glb",
        "buildings/apartment_blocks/apartment-block-02.glb",
    ]
    var missing_supplied_assets: Array[String] = []
    for asset_path in expected_supplied_assets:
        if not supplied_asset_counts.has(asset_path):
            missing_supplied_assets.append(asset_path)
    _check(missing_supplied_assets.is_empty(),
        "استخدام جميع النماذج الـ19 المرفقة في القطاعات المناسبة (المفقود %d)" % missing_supplied_assets.size())
    _check(int(supplied_asset_counts.get("roads/railway-track.glb", 0)) >= 15
        and int(supplied_asset_counts.get("buildings/apartment_blocks/apartment-block-01.glb", 0)) >= 2
        and int(supplied_asset_counts.get("buildings/apartment_blocks/apartment-block-02.glb", 0)) >= 2,
        "تكرار السكك ومباني الشقق على امتداد الحي والميناء")

    var summary: Dictionary = expansion.call("get_world_summary")
    var routes: Array = summary.get("roads", [])
    _check(routes.size() >= 40, "وجود أجزاء طرق فعلية لشبكة المناطق (%d)" % routes.size())
    _check(int(summary.get("road_triangles", 0)) >= 80, "سطح طريق قابل للتصادم مولّد كشبكة مثلثات")
    var road_asset_summary: Dictionary = expansion.call("get_road_asset_usage_summary")
    _check(int(road_asset_summary.get("unique_model_count", 0)) >= 17,
        "استخدام نماذج الطرق الـ17 جميعها داخل المدينة والعالم المفتوح (%d نوعاً)" % int(road_asset_summary.get("unique_model_count", 0)))
    var wayfinding_signs: Array = expansion.call("get_wayfinding_signs_summary")
    _check(wayfinding_signs.size() == 6,
        "وجود اللوحات الإرشادية الست بعد تحميل قطاعات المدينة (%d)" % wayfinding_signs.size())
    var undersized_sign_labels := 0
    for sign_record in wayfinding_signs:
        if float(sign_record.get("pixel_size", 0.0)) < 0.011 or int(sign_record.get("font_size", 0)) < 26:
            undersized_sign_labels += 1
    _check(undersized_sign_labels == 0,
        "وضوح كتابة اللوحات الإرشادية الثنائية اللغة (%d نصوص صغيرة)" % undersized_sign_labels)
    var sign_placement_errors: Array[String] = []
    for sign_record in wayfinding_signs:
        var sign_position: Vector3 = sign_record["position"]
        var nearest: Dictionary = _nearest_road_metrics(sign_position, routes)
        var tangent: Vector3 = nearest.get("tangent", Vector3.ZERO)
        var sign_yaw := float(sign_record["yaw"])
        var facing := Vector3(-sin(sign_yaw), 0.0, -cos(sign_yaw))
        var side_axis: Vector3 = sign_record["side_axis"]
        var support_clearance := INF
        for offset in [-2.15, 2.15]:
            var support_position := sign_position + side_axis * float(offset)
            var support_metrics: Dictionary = _nearest_road_metrics(support_position, routes)
            support_clearance = minf(support_clearance, float(support_metrics.get("distance", INF)) - float(support_metrics.get("width", 0.0)) * 0.5)
        if float(nearest.get("distance", INF)) > 22.0 or absf(facing.dot(tangent)) < 0.55 or support_clearance < 0.25:
            sign_placement_errors.append("%s road=%.1fm support=%.1fm facing=%.2f" % [
                str(sign_record["text"]), float(nearest.get("distance", INF)), support_clearance, absf(facing.dot(tangent))])
    _check(sign_placement_errors.is_empty(),
        "ابتعاد قواعد اللوحات عن الحارات ومواجهة اتجاه الطريق (%d أخطاء)" % sign_placement_errors.size())
    if not sign_placement_errors.is_empty():
        print("[WorldTest] sign placement errors: ", sign_placement_errors)
    _check(int(summary.get("buildings", 0)) >= 50, "وجود مبانٍ ومواقع مع تصادمات مادية")
    var winter_root := expansion.get_node_or_null("Sector_winter")
    var mosque_sign := winter_root.find_child("NorthernMosqueSign", true, false) if winter_root else null
    _check(winter_root != null and mosque_sign != null,
        "وجود جامع الشمال ضمن قطاع المدينة الشتوية القابل لإعادة التحميل")

    var space: PhysicsDirectSpaceState3D = game.get_world_3d().direct_space_state
    var road_surface_hits := 0
    var obstructed_segments: Array[String] = []
    var covered_tunnel_segments := 0
    var road_blockers: Array[String] = []
    for segment in routes:
        var from_point: Vector3 = segment["from"]
        var to_point: Vector3 = segment["to"]
        var midpoint := from_point.lerp(to_point, 0.5)
        var query := PhysicsRayQueryParameters3D.create(
            Vector3(midpoint.x, maxf(midpoint.y, to_point.y) + 12.0, midpoint.z),
            Vector3(midpoint.x, minf(midpoint.y, to_point.y) - 1.0, midpoint.z))
        query.collision_mask = 1 << 19
        var road_hit: Dictionary = space.intersect_ray(query)
        if not road_hit.is_empty() and str(road_hit["collider"].name) == "ConnectedDriveableRoadNetwork":
            road_surface_hits += 1
        query.collision_mask = 0x7fffffff
        var clearance_hit: Dictionary = space.intersect_ray(query)
        if not clearance_hit.is_empty() and is_instance_valid(clearance_hit["collider"]):
            if str(clearance_hit["collider"].name) == "ConnectedDriveableRoadNetwork":
                pass
            elif str(segment["type"]) == "tunnel" and str(clearance_hit["collider"].name) == "TunnelRoof":
                covered_tunnel_segments += 1
            elif road_blockers.size() < 10:
                road_blockers.append("%s at %s: %s path=%s hit=%s" % [str(segment["name"]), str(midpoint), str(clearance_hit["collider"].name), str(game.get_path_to(clearance_hit["collider"])), str(clearance_hit["position"])])
    _check(road_surface_hits == routes.size(), "وجود سطح تصادم للطرق في جميع المقاطع (%d/%d)" % [road_surface_hits, routes.size()])
    _check(road_blockers.is_empty() and covered_tunnel_segments >= 1,
        "خلو حارات القيادة من العوائق مع بقاء سقف النفق فوق المسار (عوائق %d، عينات نفق %d)" % [road_blockers.size(), covered_tunnel_segments])
    if not road_blockers.is_empty():
        print("[WorldTest] blockers: ", road_blockers)

    var gang_zones := get_nodes_in_group("gang_territory")
    var zones := get_nodes_in_group("world_zone")
    var safe_count := 0
    var danger_count := 0
    var public_count := 0
    for node in zones:
        var zone_type := str(node.get_meta("zone_type", ""))
        if zone_type == "safe": safe_count += 1
        elif zone_type == "danger": danger_count += 1
        elif zone_type == "public": public_count += 1
    _check(gang_zones.size() == 3, "تسجيل ثلاث مناطق استيلاء مستقلة للعصابات (%d)" % gang_zones.size())
    _check(safe_count >= 2 and danger_count >= 2 and public_count >= 4,
        "تصنيف مناطق آمنة وعامة وخطرة (آمنة %d، عامة %d، خطرة %d)" % [safe_count, public_count, danger_count])
    _check(bool(expansion.call("is_slippery", Vector3(5, 0, -350))), "تحديد جزء الطريق الشمالي كطريق زلق")
    _check(not bool(expansion.call("is_slippery", Vector3(5, 0, -120))), "عدم تصنيف الطريق الحضري الجاف كجليدي")

    var car := game.get_node_or_null("TestCar")
    if car != null:
        car.global_position = Vector3(0, 0.55, -128)
        car.rotation.y = 0.0
        car.set("drive_enabled", true)
        car.set("drive_input", Vector2(0, -1))
        var start_z: float = car.global_position.z
        for frame in range(240):
            await physics_frame
        var travelled := start_z - float(car.global_position.z)
        var car_collision := "none"
        if car.get_slide_collision_count() > 0:
            car_collision = str(car.get_slide_collision(0).get_collider().get_path())
        print("[WorldTest] car start_z=%.2f end=%s speed=%.2f velocity=%s floor=%s collisions=%d collider=%s" % [start_z, str(car.global_position), float(car.get("speed")), str(car.velocity), str(car.is_on_floor()), car.get_slide_collision_count(), car_collision])
        _check(travelled > 55.0 and float(car.get("speed")) > 8.0,
            "قيادة المركبة على الطريق الشمالي من المدينة لمسافة %.1f م" % travelled)

        car.set("speed", 0.0)
        car.velocity = Vector3.ZERO
        car.global_position = Vector3(5, 0.55, -310)
        car.rotation.y = 0.0
        for frame in range(60):
            await physics_frame
        var ice_speed := float(car.get("speed"))
        car.set("speed", 0.0)
        car.velocity = Vector3.ZERO
        car.global_position = Vector3(0, 0.55, -170)
        car.rotation.y = 0.0
        for frame in range(60):
            await physics_frame
        var dry_speed := float(car.get("speed"))
        _check(ice_speed < dry_speed * 0.82,
            "انخفاض تسارع السيارة فعلياً على الجليد (ثلج %.1f مقابل جاف %.1f)" % [ice_speed, dry_speed])
        car.set("drive_enabled", false)
    else:
        _fail("مركبة الاختبار TestCar غير موجودة")

    var player := game.get_node_or_null("LocalPlayer") as CharacterBody3D
    if player != null:
        player.set_physics_process(false)
        expansion.set_process(true)
        player.global_position = Vector3(438, 0, -42)
        await create_timer(0.55).timeout
        var auto_airport: Dictionary = expansion.call("get_streaming_summary")
        _check("airport" in auto_airport.get("loaded", []) and not ("downtown" in auto_airport.get("loaded", [])),
            "التحميل التلقائي عند انتقال اللاعب دون استدعاء أداة الاختبار")
        player.global_position = Vector3.ZERO
        await create_timer(0.55).timeout
        var auto_return: Dictionary = expansion.call("get_streaming_summary")
        _check("downtown" in auto_return.get("loaded", []),
            "إعادة تحميل وسط المدينة تلقائيًا بعد العودة")
        expansion.set_process(false)
    else:
        _fail("تعذر الوصول إلى اللاعب لاختبار البث التلقائي")

    _finish()


func _nearest_road_metrics(position: Vector3, routes: Array) -> Dictionary:
    var point := Vector2(position.x, position.z)
    var closest_distance := INF
    var closest_tangent := Vector3.ZERO
    var closest_width := 0.0
    for segment in routes:
        var from_point: Vector3 = segment["from"]
        var to_point: Vector3 = segment["to"]
        var a := Vector2(from_point.x, from_point.z)
        var b := Vector2(to_point.x, to_point.z)
        var delta := b - a
        if delta.length_squared() < 0.0001:
            continue
        var t := clampf((point - a).dot(delta) / delta.length_squared(), 0.0, 1.0)
        var distance := point.distance_to(a.lerp(b, t))
        if distance < closest_distance:
            closest_distance = distance
            closest_tangent = Vector3(delta.x, 0.0, delta.y).normalized()
            closest_width = float(segment.get("width", 0.0))
    return {"distance": closest_distance, "tangent": closest_tangent, "width": closest_width}


func _check(condition: bool, description: String) -> void:
    _checks += 1
    if condition:
        print("PASS: ", description)
    else:
        _fail(description)


func _fail(description: String) -> void:
    _failures.append(description)
    push_error("FAIL: " + description)


func _finish() -> void:
    if _failures.is_empty():
        print("WORLD_EXPANSION_TESTS_PASSED checks=%d" % _checks)
        quit(0)
    else:
        printerr("WORLD_EXPANSION_TESTS_FAILED checks=%d failures=%d" % [_checks, _failures.size()])
        quit(1)
