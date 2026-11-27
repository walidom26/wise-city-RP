extends CanvasLayer
## Reachable V39 service terminal. State, billing and settlement remain server-authoritative.
var game: Node
var panel: PanelContainer
var message: Label
var content: VBoxContainer
var action_container: VBoxContainer
var active_ride_id := 0
var active_order_id := 0
var taxi_started := false

func configure(main_node: Node) -> void:
    game = main_node
    layer = 18
    _build()
    ApiClient.request_finished.connect(_on_api_result)

func _build() -> void:
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(root)
    var toggle := Button.new()
    toggle.text = "الخدمات | ميكانيكي · تاكسي"
    toggle.position = Vector2(24, 190)
    toggle.custom_minimum_size = Vector2(235, 46)
    root.add_child(toggle)
    panel = PanelContainer.new()
    panel.position = Vector2(24, 244)
    panel.custom_minimum_size = Vector2(430, 510)
    panel.visible = false
    root.add_child(panel)
    toggle.pressed.connect(func(): panel.visible = not panel.visible)
    var box := VBoxContainer.new()
    box.add_theme_constant_override("separation", 8)
    panel.add_child(box)
    var title := Label.new(); title.text = "مركز خدمات المدينة"; title.add_theme_font_size_override("font_size", 22); box.add_child(title)
    message = Label.new(); message.text = "الخدمات مرتبطة بالخادم والاقتصاد"; message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; box.add_child(message)
    var scroll := ScrollContainer.new(); scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL; box.add_child(scroll)
    action_container = VBoxContainer.new(); action_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL; scroll.add_child(action_container)
    content = VBoxContainer.new(); content.size_flags_horizontal = Control.SIZE_EXPAND_FILL; scroll.add_child(content)
    _button("الميكانيكي: إصلاح هيكل المركبة النشطة", _create_repair.bind("body"))
    _button("الميكانيكي: إصلاح المحرك", _create_repair.bind("engine"))
    _button("الميكانيكي: استبدال الإطارات", _create_repair.bind("tires"))
    _button("الميكانيكي: طلب سحب عند موقعي", _create_tow)
    _button("الميكانيكي: عرض/تحديث الطلبات", _mechanic_list)
    _button("الميكانيكي: سجل الفواتير والإصلاحات", func(): ApiClient.v39_mechanic_history())
    _button("التاكسي: طلب رحلة (وجهة أمامك)", _create_ride)
    _button("التاكسي: تسجيل كسائق نشط", func(): ApiClient.v39_taxi_register())
    _button("التاكسي: إيقاف استقبال الطلبات", func(): ApiClient.v39_taxi_offline())
    _button("التاكسي: عرض/تحديث الرحلات", _taxi_list)
    _button("التاكسي: سجل الرحلات", func(): ApiClient.v39_taxi_history())
    _button("التاكسي: ملف السائق والتقييم", func(): ApiClient.v39_taxi_driver_profile())
    _button("التاكسي: بدء العداد للرحلة المقبولة", _start_ride)
    _button("التاكسي: تحديث العداد بموقعي الحالي", _meter)
    _button("التاكسي: إنهاء الرحلة وتسوية الأجرة", _complete_ride)
    _button("التاكسي: تقييم الرحلة المحددة 5/5", _rate_active)

func _button(label: String, action: Callable) -> void:
    var b := Button.new(); b.text = label; b.custom_minimum_size.y = 42; b.pressed.connect(action); action_container.add_child(b)

func _pos() -> Vector2:
    if is_instance_valid(game) and game.get("player") is Node3D:
        var p: Vector3 = game.get("player").global_position
        return Vector2(p.x, p.z)
    return Vector2.ZERO

func _vehicle_id() -> int:
    return int(game.get("active_server_vehicle_id")) if is_instance_valid(game) else 0
func _create_repair(repair_type: String) -> void:
    var p := _pos()
    var vehicle_id := _vehicle_id()
    if vehicle_id <= 0:
        _say("أخرج مركبتك المملوكة والمسجلة قبل طلب الإصلاح")
        return
    ApiClient.v39_mechanic_create_order(p.x,p.y,vehicle_id,"repair",repair_type)
func _create_tow() -> void:
    var p := _pos(); ApiClient.v39_mechanic_create_order(p.x,p.y,_vehicle_id(),"tow")
func _create_ride() -> void:
    var p := _pos(); var forward := Vector2(0,-1)
    if is_instance_valid(game.get("player")): forward = Vector2(game.get("player").global_basis.z.x,game.get("player").global_basis.z.z).normalized()
    ApiClient.v39_taxi_create_ride(p.x,p.y,p.x+forward.x*600,p.y+forward.y*600)
func _mechanic_list() -> void: ApiClient.v39_mechanic_orders()
func _taxi_list() -> void: ApiClient.v39_taxi_rides()
func _start_ride() -> void:
    if active_ride_id<=0: _say("اختر رحلة من القائمة أولاً"); return
    var p=_pos(); ApiClient.v39_taxi_start(active_ride_id,p.x,p.y)
func _meter() -> void:
    if active_ride_id<=0: _say("لا توجد رحلة مختارة"); return
    var p=_pos(); ApiClient.v39_taxi_meter(active_ride_id,p.x,p.y)
func _complete_ride() -> void:
    if active_ride_id<=0: _say("لا توجد رحلة مختارة"); return
    var p=_pos(); ApiClient.v39_taxi_complete(active_ride_id,p.x,p.y)
func _rate_active() -> void:
    if active_ride_id<=0: _say("اختر رحلة مكتملة من السجل أولاً"); return
    ApiClient.v39_taxi_rate(active_ride_id,5)

func _say(text: String) -> void:
    message.text=text
func _clear_list() -> void:
    for child in content.get_children(): child.queue_free()
func _on_api_result(operation: String, success: bool, payload: Dictionary) -> void:
    if not operation.begins_with("v39_"): return
    if not success:
        _say("تعذّر تنفيذ العملية: "+str(payload.get("detail",payload.get("message","تحقق من الاتصال والصلاحيات"))))
        return
    _say("تم تنفيذ العملية وحفظها في الخادم")
    match operation:
        "v39_mechanic_list", "v39_mechanic_history":
            _clear_list()
            for row in payload.get("orders",[]):
                var oid=int(row.get("id",0)); var kind="سحب" if row.get("kind")=="tow" else "إصلاح"
                var b=Button.new(); b.text="طلب #%d · %s · %s" % [oid,kind,str(row.get("status",""))]
                b.pressed.connect(func():
                    active_order_id = oid
                    if str(row.get("status")) == "open":
                        ApiClient.v39_mechanic_accept(oid)
                    else:
                        var position := _pos()
                        ApiClient.v39_mechanic_complete(oid,position.x,position.y)
                )
                content.add_child(b)
        "v39_taxi_list", "v39_taxi_history":
            _clear_list()
            for row in payload.get("rides",[]):
                var rid=int(row.get("id",0)); var status=str(row.get("status","")); var b=Button.new()
                b.text="رحلة #%d · %s · أجرة %s" % [rid,status,str(row.get("fare",0))]
                b.pressed.connect(func():
                    active_ride_id = rid
                    _say("تم تحديد الرحلة #%d" % rid)
                    if status == "open":
                        ApiClient.v39_taxi_accept(rid)
                )
                content.add_child(b)
        "v39_taxi_driver_profile": _say("ملف السائق: %s · الرحلات: %s · التقييم: %s" % ["مسجل" if payload.get("registered",false) else "غير مسجل",str(payload.get("rides",0)),str(payload.get("rating","لا يوجد"))])
        "v39_taxi_meter": _say("المسافة: %.1f م · الأجرة الحالية: %s" % [float(payload.get("distance",0)),str(payload.get("fare",0))])
        "v39_taxi_start": taxi_started=true
        "v39_taxi_complete":
            taxi_started=false
            if active_ride_id>0: ApiClient.v39_taxi_rate(active_ride_id,5)
