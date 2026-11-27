extends SceneTree

const USER_MATERIAL_FITTER = preload("res://scripts/user_material_fitter.gd")

var _failures: Array[String] = []
var _checks := 0


func _initialize() -> void:
    call_deferred("_run")


func _run() -> void:
    var manifest_text := FileAccess.get_file_as_string("res://data/user_materials_v48.json")
    var manifest: Variant = JSON.parse_string(manifest_text)
    _check(manifest is Dictionary, "قراءة فهرس مواد v48")
    if not manifest is Dictionary:
        _finish()
        return
    var assets: Array = manifest.get("assets", [])
    _check(assets.size() == 27, "وجود 27 مادة في الفهرس")
    for item in assets:
        if not item is Dictionary:
            _fail("عنصر فهرس غير صالح")
            continue
        var path := "res://" + str(item.get("path", ""))
        var fitted: Node3D = USER_MATERIAL_FITTER.create_fitted(path, Vector3.ZERO, Vector3(10,10,10))
        if not is_instance_valid(fitted):
            _fail("تعذرت معايرة " + str(item.get("id", path)))
            continue
        var bounds: Vector3 = fitted.get_meta("fitted_bounds", Vector3.ZERO)
        _check(bounds.x > 0.001 and bounds.y > 0.001 and bounds.z > 0.001,
            "أبعاد موجبة بعد المعايرة: " + str(item.get("id", path)))
        _check(bounds.x <= 10.05 and bounds.y <= 10.05 and bounds.z <= 10.05,
            "عدم تجاوز غلاف 10م: " + str(item.get("id", path)))
        fitted.free()
        await process_frame

    var packed := load("res://scenes/main.tscn") as PackedScene
    if packed == null:
        _fail("تعذر تحميل المشهد الرئيسي")
        _finish()
        return
    var game := packed.instantiate()
    root.add_child(game)
    await process_frame
    await process_frame
    var player := game.get_node_or_null("LocalPlayer") as CharacterBody3D
    if player != null:
        player.set_physics_process(false)

    game.call("_enter_interior", "شقة واحة ريزيدنس", "Apartment", Vector3(234,0,122))
    await process_frame
    var apartment := game.get_node_or_null("GeneratedInterior")
    var apartment_room := apartment.get_node_or_null("UserMaterial_apartment_room") if apartment else null
    _check(apartment_room != null, "تحميل غرفة الشقة المفروشة عند الدخول")
    game.call("_toggle_vehicle")
    await process_frame
    _check(not bool(game.get("interior_active")), "الخروج من الشقة بزر التفاعل")
    _check(player != null and player.global_position.distance_to(Vector3(234,0.3,118)) < 0.2,
        "ظهور اللاعب خارج مبنى الشقة بعد الخروج")

    game.call("_enter_interior", "مستشفى وايز سيتي العام", "Hospital", Vector3(14,0,-31))
    await process_frame
    var hospital := game.get_node_or_null("GeneratedInterior")
    var expected_rooms := [
        "UserMaterial_reception_desk", "UserMaterial_curved_reception_desk",
        "UserMaterial_waiting_chairs", "UserMaterial_corridor_straight",
        "UserMaterial_corridor_tee", "UserMaterial_corridor_end_doors",
        "UserMaterial_ward", "UserMaterial_operating_theatre", "UserMaterial_meeting_room"
    ]
    var missing_rooms: Array[String] = []
    for room_name in expected_rooms:
        if hospital == null or hospital.get_node_or_null(room_name) == null:
            missing_rooms.append(room_name)
    _check(missing_rooms.is_empty(), "تحميل تسعة نماذج المستشفى الداخلية (المفقود %d)" % missing_rooms.size())
    var hospital_points: Array = game.get("hospital_points")
    var required_actions := ["elevator", "ward", "surgery", "admin"]
    var actions_present := true
    for action in required_actions:
        var found := false
        for point in hospital_points:
            if str(point.get("action", "")) == action and int(point.get("floor", 0)) == 1:
                found = true
                break
        actions_present = actions_present and found
    _check(actions_present, "وجود نقاط خدمة للطابق العلوي")
    game.call("_use_hospital_elevator")
    _check(int(game.get("hospital_floor")) == 1, "تشغيل المصعد إلى الطابق العلوي")
    game.call("_exit_interior")
    await process_frame
    _check(not bool(game.get("interior_active")), "الخروج من المستشفى")
    _check(player != null and player.global_position.distance_to(Vector3(14,0.3,-35)) < 0.2,
        "ظهور اللاعب خارج مبنى المستشفى بعد الخروج")

    game.queue_free()
    _finish()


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
        print("USER_MATERIAL_INTEGRATION_PASSED checks=%d" % _checks)
        quit(0)
    else:
        printerr("USER_MATERIAL_INTEGRATION_FAILED checks=%d failures=%d" % [_checks, _failures.size()])
        quit(1)
